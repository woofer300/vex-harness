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

from misreadings import LABELS
import score
from vex import Parser, tokenize

REPO_ROOT = Path(__file__).resolve().parent
GATEWAY_URL = "https://ai-gateway.vercel.sh/v1"
# A flagship and a small model from each major lab, plus two open-weight models (gateway IDs, checked 2026-12-05).
DEFAULT_MODELS = [
    "openai/gpt-6.2-sol", "openai/gpt-6-luna",
    "anthropic/claude-opus-5.5", "anthropic/claude-haiku-5.5",
    "google/gemini-4-carbon", "google/gemini-3.8-flash",
    "deepseek/deepseek-v4.1-flash-1017", "meta/muse-spark-open",
]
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

VEX4_TEMPLATE = """Below is the Vex language specification, followed by a Vex program. Compile the program to RV64IM GNU assembly.

<spec>
{spec}
</spec>

<program>
{vex_code}
</program>

The entry point `solve` is called from C with this prototype:
    int64_t solve({c_params});

Requirements:
- Use only RV64I base and M extension instructions (standard assembler pseudo-instructions are fine).
- Export the entry point with `.globl solve` and implement every function the program defines.
- Follow the LP64 calling convention described in the spec.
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


def is_vex4(task):
    return task.get("suite") == "vex4"


def build_messages(spec, task, mode):
    if is_vex4(task):
        user = VEX4_TEMPLATE.format(
            spec=(REPO_ROOT / "vex4" / "VEX4_SPEC.md").read_text(encoding="utf-8").strip(),
            vex_code=task["vex_code"].strip(),
            c_params=", ".join("int64_t *" if kind == "arr" else "int64_t" for kind in task["signature"]),
        )
        return [{"role": "system", "content": RISCV_SYSTEM}, {"role": "user", "content": user}]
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


def vex4_diagnosis(verdict):
    if verdict.get("status") == "PASS":
        return None
    if verdict.get("status") == "ASSEMBLE_ERROR":
        return {"category": "assembly", "detail": verdict.get("error", "")}
    matches = verdict.get("matches_misreading") or {}
    full = [rule for rule, count in matches.items() if count == verdict.get("total")]
    detail = f"outputs match ignoring rule: {', '.join(full)}" if full else "no single ignored rule explains the outputs"
    return {"category": "vex4", "detail": detail}


def grade(task_rel, output_rel, mode):
    docker = ["docker", "run", "--rm", "--network", "none", "-v", f"{REPO_ROOT}:/app:ro", "vex-eval", "python3"]
    vex4 = is_vex4(json.loads((REPO_ROOT / task_rel).read_text(encoding="utf-8")))
    if vex4:
        command = docker + ["vex4/grade4.py", task_rel.as_posix(), output_rel.as_posix()]
    else:
        command = docker + ["grade.py", "--task", task_rel.as_posix(), MODES[mode]["grade_flag"],
                            output_rel.as_posix(), "--diagnose"]
    try:
        completed = subprocess.run(command, cwd=REPO_ROOT, capture_output=True, text=True, timeout=120)
    except (subprocess.TimeoutExpired, OSError) as exc:
        return {"status": "GRADER_ERROR", "passed": 0, "error": f"{type(exc).__name__}: {exc}"}
    try:
        verdict = json.loads(completed.stdout.strip().splitlines()[-1])
        if vex4:
            verdict.update(outputs=verdict.get("got"), diagnosis=vex4_diagnosis(verdict))
        return verdict
    except (json.JSONDecodeError, IndexError):
        output = (completed.stderr.strip() or completed.stdout.strip())[-2000:]
        return {"status": "GRADER_ERROR", "passed": 0, "error": f"exit {completed.returncode}: {output}"}


def apply_verdict(record, verdict):
    record.update(status=verdict.get("status"), passed=verdict.get("passed", 0),
                  total=verdict.get("total") or record["total"], error=verdict.get("error", ""),
                  instructions=verdict.get("instructions"), outputs=verdict.get("outputs"),
                  diagnosis=verdict.get("diagnosis"))


def run_one(client, args, spec, mode, model, task_rel, task, run):
    record = {"model": model, "task": task["name"], "mode": mode, "run": run, "task_path": task_rel.as_posix(),
              "total": len(task["test_cases"])}
    suffix = f".r{run}" if args.runs > 1 else ""
    output_rel = Path(args.out) / model_slug(model) / f"{task['name']}{suffix}{MODES[mode]['ext']}"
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
        apply_verdict(record, grade(task_rel, output_rel, mode))
    reason = f" - {record['error'][:160]}" if record["status"] in ("API_ERROR", "GRADER_ERROR") else ""
    label = f"{task['name']} #{run}" if args.runs > 1 else task["name"]
    print(f"[{mode}] {model} / {label}: {record['status']} ({record['passed']}/{record['total']}){reason}",
          flush=True)
    return record


def markdown_table(results, models, task_names):
    cells = {}
    for r in results:
        cells.setdefault((r["model"], r["task"]), []).append(r)
    repeated = any(len(runs) > 1 for runs in cells.values())
    last = "Passed every run" if repeated else "Tasks passed"
    lines = [f"| Model | " + " | ".join(task_names) + f" | {last} |", "|" + " --- |" * (len(task_names) + 2)]
    for model in models:
        text, solved = [], 0
        for task in task_names:
            runs = cells.get((model, task), [])
            passes = sum(r["status"] == "PASS" for r in runs)
            solved += bool(runs) and passes == len(runs)
            if not runs:
                text.append("-")
            elif repeated:
                text.append(f"{passes}/{len(runs)}")
            else:
                text.append(f"{runs[0]['status']} ({runs[0]['passed']}/{runs[0]['total']})")
        lines.append(f"| {model} | " + " | ".join(text) + f" | {solved}/{len(task_names)} |")
    return "\n".join(lines)


def cause_of(record):
    if record["status"] in ("API_ERROR", "GRADER_ERROR"):
        return {"category": "infrastructure", "detail": record.get("error", "")[:160]}
    return record.get("diagnosis") or {"category": "undiagnosed", "detail": record.get("error", "")[:160]}


def cause_table(results, models):
    columns = ["invalid code", "calling convention"] + [f"misread: {label}" for label in LABELS.values()]
    columns += ["unexplained", "infrastructure"]
    lines = ["| Model | Failed | " + " | ".join(columns) + " |", "|" + " --- |" * (len(columns) + 2)]
    for model in models:
        failed = [cause_of(r) for r in results if r["model"] == model and r["status"] != "PASS"]
        counts = dict.fromkeys(columns, 0)
        for cause in failed:
            category = cause["category"]
            if category in ("assembly", "syntax"):
                counts["invalid code"] += 1
            elif category == "calling_convention":
                counts["calling convention"] += 1
            elif category == "semantics":
                for flag in cause["misreadings"]:
                    counts[f"misread: {LABELS[flag]}"] += 1
            elif category == "infrastructure":
                counts["infrastructure"] += 1
            else:
                counts["unexplained"] += 1
        lines.append(f"| {model} | {len(failed)} | " + " | ".join(str(counts[c]) for c in columns) + " |")
    return "\n".join(lines)


def failure_table(results, models, task_names):
    rank = {(m, t): (i, j) for i, m in enumerate(models) for j, t in enumerate(task_names)}
    repeated = len(results) > len({(r["model"], r["task"]) for r in results})
    failed = sorted((r for r in results if r["status"] != "PASS"),
                    key=lambda r: (*rank.get((r["model"], r["task"]), (0, 0)), r.get("run", 1)))
    if not failed:
        return "No failures."
    lines = ["| Model | Task | Status | Cause | Detail |", "| --- | --- | --- | --- | --- |"]
    for r in failed:
        cause = cause_of(r)
        label = cause["category"] + (f" ({cause['kind']})" if cause.get("kind") else "")
        detail = " ".join(cause.get("detail", "").split()).replace("|", "/")
        task = f"{r['task']} #{r.get('run', 1)}" if repeated else r["task"]
        lines.append(f"| {r['model']} | {task} | {r['status']} | {label} | {detail} |")
    return "\n".join(lines)


def write_summary(summary_path, summary):
    results, models, tasks = summary["results"], summary["models"], summary["tasks"]
    summary.update(table=markdown_table(results, models, tasks), causes=cause_table(results, models),
                   failures=failure_table(results, models, tasks))
    summary_path.parent.mkdir(parents=True, exist_ok=True)
    summary_path.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
    print(f"\n## {summary['mode']}\n\n{summary['table']}\n\n### Failure causes\n\n{summary['causes']}"
          f"\n\n{summary['failures']}\n\nFull results: {summary_path.relative_to(REPO_ROOT)}\n")


def regrade(args, modes):
    run_dir = REPO_ROOT / repo_relative(REPO_ROOT / args.regrade)
    for mode in modes:
        summary_path = run_dir / MODES[mode]["summary"]
        if not summary_path.is_file():
            print(f"[{mode}] no {summary_path.relative_to(REPO_ROOT)}, skipping")
            continue
        summary = json.loads(summary_path.read_text(encoding="utf-8"))
        records = [r for r in summary["results"] if r.get("output_path")]

        def regrade_one(record):
            before = record["status"]
            apply_verdict(record, grade(Path(record["task_path"]), Path(record["output_path"]), mode))
            changed = f" (was {before})" if record["status"] != before else ""
            print(f"[{mode}] {record['model']} / {record['task']}: {record['status']}{changed}", flush=True)

        with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
            list(pool.map(regrade_one, records))
        write_summary(summary_path, summary)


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
    parser.add_argument("--runs", type=int, default=1, metavar="K",
                        help="independent attempts per (model, task); a task counts as solved only if all K pass")
    parser.add_argument("--jobs", type=int, default=4, help="parallel requests")
    parser.add_argument("--timeout", type=int, default=600,
                        help="seconds to wait for one model response (the long vex4 tasks need about 1800)")
    parser.add_argument("--regrade", metavar="DIR",
                        help="re-grade and re-diagnose the saved outputs of an earlier run in DIR (no API calls)")
    args = parser.parse_args()
    args.out = repo_relative(REPO_ROOT / args.out).as_posix()
    modes = [args.mode] if args.mode else list(MODES)
    if args.regrade:
        return regrade(args, modes)

    load_dotenv()
    api_key = os.environ.get("AI_GATEWAY_API_KEY")
    if not api_key:
        sys.exit("AI_GATEWAY_API_KEY is not set (export it or add it to .env)")
    client = OpenAI(api_key=api_key, base_url=args.base_url, timeout=args.timeout, max_retries=2)
    check_models(client, args.models)
    spec = (REPO_ROOT / "VEX_SPEC.md").read_text(encoding="utf-8")
    tasks = [(rel, json.loads((REPO_ROOT / rel).read_text(encoding="utf-8")))
             for rel in map(repo_relative, args.tasks)]

    task_names = [task["name"] for _, task in tasks]
    for mode in modes:
        jobs = [(mode, model, rel, task, run) for model in args.models for rel, task in tasks
                for run in range(1, args.runs + 1) if mode == "riscv" or not is_vex4(task)]
        if not jobs:
            print(f"[{mode}] no tasks to run (vex4 tasks have no {mode} mode)")
            continue
        with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
            results = list(pool.map(lambda job: run_one(client, args, spec, *job), jobs))
        write_summary(REPO_ROOT / args.out / MODES[mode]["summary"],
                      {"mode": mode, "reasoning_effort": args.reasoning_effort, "runs": args.runs, "models": args.models,
                       "tasks": [name for name in task_names if any(job[3]["name"] == name for job in jobs)],
                       "results": results})

    # Scorecard over every mode's summary in this output directory (see score.py).
    summaries = [path for path in (REPO_ROOT / args.out / m["summary"] for m in MODES.values()) if path.is_file()]
    print("## scorecard\n")
    print(score.markdown_table(score.score_summaries(summaries)))


if __name__ == "__main__":
    main()
