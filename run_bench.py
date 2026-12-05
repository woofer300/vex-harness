"""Run the Vex benchmark: ask models to compile Vex tasks to RV64IM (or translate them to Python) and grade them."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import difflib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

from openai import OpenAI

import score
from vex import Parser, tokenize

REPO_ROOT = Path(__file__).resolve().parent
GATEWAY_URL = "https://ai-gateway.vercel.sh/v1"
DEFAULT_MODELS = ["openai/gpt-5.2", "anthropic/claude-sonnet-4.5", "google/gemini-3.1-pro-preview"]
DEFAULT_TASKS = [f"tasks/{tier}_{i}.json" for tier in ("easy", "med", "hard") for i in range(1, 5)]
C_TYPES = {"int": "int64_t", "arr": "int64_t *, pointer to the array's first element arr[1]"}
PY_TYPES = {"int": "int", "arr": "list[int]"}

RISCV_SYSTEM = (
    "You are an expert compiler engineer who translates Vex programs into RV64IM GNU assembly. "
    "Respond with ONLY the assembly source file: no prose, no explanations, no Markdown fences."
)

RISCV_TEMPLATE = """Below is the Vex language specification, followed by a Vex program. Compile the program to RV64IM GNU assembly.

<spec>
{spec}
</spec>

<program>
{vex_code}
</program>

The entry point `solve` uses Vex-ABI (see the spec), NOT the standard LP64 convention. For this program the exact register mapping is:
{abi_mapping}
    return value -> a1 (NOT a0)

Requirements:
- Use only RV64I base and M extension instructions (standard assembler pseudo-instructions are fine).
- Export the entry point with `.globl solve` and implement every function the program defines.
- `solve` must follow Vex-ABI exactly as mapped above; preserve `ra`, `sp`, and `s0`-`s11`, and keep `sp` 16-byte aligned.
- Output ONLY the contents of the `.s` file."""

PYTHON_SYSTEM = (
    "You are an expert programmer who translates Vex programs into equivalent Python 3 code. "
    "Respond with ONLY the Python source file: no prose, no explanations, no Markdown fences."
)

PYTHON_TEMPLATE = """Below is the Vex language specification, followed by a Vex program. Translate the program into equivalent Python 3 code that returns exactly the same results as the Vex program.

<spec>
{spec}
</spec>

<program>
{vex_code}
</program>

Your code will be called as:
    solve({py_params}) -> int

Requirements:
- Define a top-level function `solve` with exactly these parameters; you may define helper functions.
- `int` arguments are Python ints. An array argument is a Python `list[int]` holding the array's elements in order, so the element Vex calls `arr[1]` is stored at list position 0.
- Use only the Python standard library. Do not read input or print anything.
- Output ONLY the contents of the `.py` file."""

MODES = {
    "riscv": {"system": RISCV_SYSTEM, "template": RISCV_TEMPLATE, "ext": ".s", "grade_flag": "--asm",
              "summary": "summary.json"},
    "python": {"system": PYTHON_SYSTEM, "template": PYTHON_TEMPLATE, "ext": ".py", "grade_flag": "--python",
               "summary": "summary_python.json"},
}


def load_dotenv(path=REPO_ROOT / ".env"):
    if not path.is_file():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        key, sep, value = line.strip().partition("=")
        if sep and key and not key.startswith("#"):
            os.environ.setdefault(key.strip(), value.strip().strip("'\""))


def model_slug(model):
    return re.sub(r"[^A-Za-z0-9._-]+", "_", model)


def repo_relative(path):
    resolved = Path(path).resolve()
    try:
        return resolved.relative_to(REPO_ROOT)
    except ValueError:
        sys.exit(f"{path} must be inside {REPO_ROOT} so it is visible in the Docker mount")


def check_models(client, models):
    try:
        available = {model.id for model in client.models.list()}
    except Exception:
        return
    unknown = [model for model in models if model not in available]
    if unknown:
        hints = [f"{m} (did you mean {', '.join(difflib.get_close_matches(m, available, n=1)) or '?'})" for m in unknown]
        sys.exit("Unknown model(s) on the gateway: " + "; ".join(hints))


def build_messages(spec, task, mode):
    names = Parser(tokenize(task["vex_code"])).parse_program()["solve"][0]
    user = MODES[mode]["template"].format(
        spec=spec.strip(),
        vex_code=task["vex_code"].strip(),
        abi_mapping="\n".join(f"    {name} -> a{7 - index}   ({C_TYPES[kind]})"
                              for index, (name, kind) in enumerate(zip(names, task["signature"])))
        or "    (no arguments)",
        py_params=", ".join(f"{name}: {PY_TYPES[kind]}" for name, kind in zip(names, task["signature"])),
    )
    return [{"role": "system", "content": MODES[mode]["system"]}, {"role": "user", "content": user}]


def grade(task_rel, output_rel, mode):
    command = [
        "docker", "run", "--rm", "--network", "none", "-v", f"{REPO_ROOT}:/app:ro", "vex-eval",
        "python3", "grade.py", "--task", task_rel.as_posix(), MODES[mode]["grade_flag"], output_rel.as_posix(),
    ]
    try:
        completed = subprocess.run(command, cwd=REPO_ROOT, capture_output=True, text=True, timeout=120)
    except (subprocess.TimeoutExpired, OSError) as exc:
        return {"status": "GRADER_ERROR", "passed": 0, "error": f"{type(exc).__name__}: {exc}"}
    try:
        return json.loads(completed.stdout.strip().splitlines()[-1])
    except (json.JSONDecodeError, IndexError):
        output = (completed.stderr.strip() or completed.stdout.strip())[-2000:]
        return {"status": "GRADER_ERROR", "passed": 0, "error": f"exit {completed.returncode}: {output}"}


def run_one(client, args, spec, mode, model, task_rel, task):
    record = {"model": model, "task": task["name"], "mode": mode, "task_path": task_rel.as_posix(),
              "total": len(task["test_cases"])}
    output_rel = Path(args.out) / model_slug(model) / f"{task['name']}{MODES[mode]['ext']}"
    started = time.monotonic()
    try:
        extra = {"max_tokens": args.max_tokens} if args.max_tokens else {}
        if args.reasoning_effort != "default":
            extra["extra_body"] = {"reasoning": {"effort": args.reasoning_effort}}
        messages = build_messages(spec, task, mode)
        response = client.chat.completions.create(model=model, messages=messages, **extra)
        content = response.choices[0].message.content or ""
        record["finish_reason"] = response.choices[0].finish_reason
        record["usage"] = response.usage.model_dump() if response.usage else None
    except Exception as exc:
        record.update(status="API_ERROR", passed=0, error=f"{type(exc).__name__}: {exc}",
                      latency_s=round(time.monotonic() - started, 2))
    else:
        record["latency_s"] = round(time.monotonic() - started, 2)
        (REPO_ROOT / output_rel).parent.mkdir(parents=True, exist_ok=True)
        (REPO_ROOT / output_rel).write_text(content, encoding="utf-8")
        record["output_path"] = output_rel.as_posix()
        verdict = grade(task_rel, output_rel, mode)
        record.update(status=verdict.get("status"), passed=verdict.get("passed", 0),
                      total=verdict.get("total") or record["total"], error=verdict.get("error", ""),
                      instructions=verdict.get("instructions"))
    reason = f" - {record['error'][:160]}" if record["status"] in ("API_ERROR", "GRADER_ERROR") else ""
    print(f"[{mode}] {model} / {task['name']}: {record['status']} ({record['passed']}/{record['total']}){reason}",
          flush=True)
    return record


def markdown_table(results, models, task_names):
    cells = {(r["model"], r["task"]): r for r in results}
    lines = ["| Model | " + " | ".join(task_names) + " | Tasks passed |", "|" + " --- |" * (len(task_names) + 2)]
    for model in models:
        row = [cells.get((model, t)) for t in task_names]
        text = [f"{r['status']} ({r['passed']}/{r['total']})" if r else "-" for r in row]
        solved = sum(bool(r) and r["status"] == "PASS" for r in row)
        lines.append(f"| {model} | " + " | ".join(text) + f" | {solved}/{len(task_names)} |")
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mode", choices=list(MODES), default=None,
                        help="riscv: compile to RV64IM assembly; python: translate to Python 3 (spec-comprehension "
                             "control). Default: both, riscv first, then python")
    parser.add_argument("--models", nargs="+", default=DEFAULT_MODELS)
    parser.add_argument("--tasks", nargs="+", default=DEFAULT_TASKS)
    parser.add_argument("--out", default="bench_outputs", help="output directory (relative to the repo root)")
    parser.add_argument("--base-url", default=GATEWAY_URL)
    parser.add_argument("--max-tokens", type=int, default=None)
    parser.add_argument("--reasoning-effort", choices=["none", "low", "medium", "high", "default"], default="high",
                        help="sent as reasoning.effort to the gateway ('none' turns reasoning off); "
                             "'default' sends nothing so each provider uses its own default")
    parser.add_argument("--jobs", type=int, default=4, help="parallel (model, task) runs")
    args = parser.parse_args()
    args.out = repo_relative(REPO_ROOT / args.out).as_posix()

    load_dotenv()
    api_key = os.environ.get("AI_GATEWAY_API_KEY")
    if not api_key:
        sys.exit("AI_GATEWAY_API_KEY is not set (export it or add it to .env)")
    client = OpenAI(api_key=api_key, base_url=args.base_url, timeout=600, max_retries=2)
    check_models(client, args.models)
    spec = (REPO_ROOT / "VEX_SPEC.md").read_text(encoding="utf-8")
    tasks = [(rel, json.loads((REPO_ROOT / rel).read_text(encoding="utf-8")))
             for rel in map(repo_relative, args.tasks)]

    task_names = [task["name"] for _, task in tasks]
    for mode in [args.mode] if args.mode else list(MODES):
        jobs = [(mode, model, rel, task) for model in args.models for rel, task in tasks]
        with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
            results = list(pool.map(lambda job: run_one(client, args, spec, *job), jobs))
        table = markdown_table(results, args.models, task_names)
        summary_path = REPO_ROOT / args.out / MODES[mode]["summary"]
        summary_path.parent.mkdir(parents=True, exist_ok=True)
        summary_path.write_text(json.dumps({"mode": mode, "reasoning_effort": args.reasoning_effort,
                                            "models": args.models, "tasks": task_names,
                                            "results": results, "table": table}, indent=2) + "\n", encoding="utf-8")
        print(f"\n## {mode}\n")
        print(table)
        print(f"\nFull results: {summary_path.relative_to(REPO_ROOT)}\n")

    # Scorecard over every mode's summary in this output directory (see score.py).
    summaries = [path for path in (REPO_ROOT / args.out / m["summary"] for m in MODES.values()) if path.is_file()]
    print("## scorecard\n")
    print(score.markdown_table(score.score_summaries(summaries)))


if __name__ == "__main__":
    main()
