#!/usr/bin/env python3
"""Generate a Valkyrie-compliant Harbor dataset from tasks/*.json.

Uses the installed valkyrie SDK helpers when available so task.toml / tests/Dockerfile
match `valk dataset check`. Falls back to a hand-written layout with the same rules.
"""
from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT))

from vex import Parser, tokenize  # noqa: E402

TASKS_DIR = REPO_ROOT / "tasks"
OUT_DIR = REPO_ROOT / "harbor"
SPEC_PATH = REPO_ROOT / "VEX_SPEC.md"
GRADE_PATH = REPO_ROOT / "grade.py"
VEX_PATH = REPO_ROOT / "vex.py"
VEX4_DIR = REPO_ROOT / "vex4"

# Public base image; digest filled at build time via `docker image inspect`.
BASE_IMAGE_NAME = "python:3.12-slim-bookworm"
ORG = "vex-bench"

C_TYPES = {
    "int": "int64_t",
    "arr": "int64_t *, pointer to the array's first element arr[1]",
}

DIFFICULTY_TAG = {
    "easy": "easy",
    "med": "medium",
    "hard": "hard",
}

AGENT_DOCKERFILE = """\
FROM python:3.12-slim-bookworm
WORKDIR /app
RUN apt-get update \\
    && apt-get install -y --no-install-recommends ca-certificates \\
    && rm -rf /var/lib/apt/lists/*
"""

# Installed into the separate verifier image (tests/Dockerfile) after the pinned FROM.
VERIFIER_SETUP = """\
RUN apt-get update \\
    && apt-get install -y --no-install-recommends \\
        gcc-riscv64-linux-gnu libc6-dev-riscv64-cross qemu-user-static \\
    && ln -sf /usr/bin/qemu-riscv64-static /usr/local/bin/qemu-riscv64 \\
    && rm -rf /var/lib/apt/lists/*
"""

VERIFY_PY = r'''#!/usr/bin/env python3
"""Grade /app/solution.s and write Valkyrie/Harbor verifier outputs."""
from __future__ import annotations

import json
import sys
from pathlib import Path

# grade.py / vex.py are copied beside this script in /tests
sys.path.insert(0, "/tests")

from grade import grade  # noqa: E402

try:
    from valkyrie.sdk.harbor_dataset import Score, TaskEvaluation, write_grader_output
except Exception:  # pragma: no cover - verifier image may lack the SDK
    Score = TaskEvaluation = write_grader_output = None  # type: ignore


CANDIDATES = [
    Path("/app/solution.s"),
    Path("/app/solve.s"),
    Path("/workspace/solution.s"),
    Path.cwd() / "solution.s",
    Path.cwd() / "solve.s",
]


def find_solution() -> Path | None:
    for path in CANDIDATES:
        if path.is_file():
            return path
    matches = sorted(Path("/app").glob("*.s")) + sorted(Path("/app").glob("*/*.s"))
    return matches[0] if matches else None


def emit(status: str, reward: float, *, passed: float = 0.0, total: float = 0.0, meta: dict | None = None,
         instructions: int | None = None) -> None:
    # `instructions` is only measured for passing solutions (see grade.count_instructions); it is a
    # side measurement and never changes the reward.
    scores = {
        "reward": {"value": float(reward)},
        "passed_fraction": {"value": float(reward)},
        "instructions": {"value": None if instructions is None else float(instructions)},
    }
    evaluation = {
        "status": status,
        "scores": scores,
        "metadata": {
            "passed": passed,
            "total": total,
            **(meta or {}),
        },
    }
    rewards = {"reward": float(reward), "passed_fraction": float(reward)}
    if instructions is not None:
        rewards["instructions"] = float(instructions)
    out = Path("/logs/verifier")
    out.mkdir(parents=True, exist_ok=True)
    if write_grader_output is not None:
        write_grader_output(
            TaskEvaluation(
                status=status,
                scores={k: Score(value=v["value"]) for k, v in scores.items()},
                metadata=evaluation["metadata"],
            ),
            rewards,
            out,
        )
    else:
        (out / "details.json").write_text(json.dumps(evaluation) + "\n", encoding="utf-8")
        (out / "reward.json").write_text(json.dumps(rewards) + "\n", encoding="utf-8")


def main() -> int:
    solution = find_solution()
    if solution is None:
        emit("error", 0.0, meta={"error": "missing /app/solution.s"})
        print("No assembly solution found", file=sys.stderr)
        return 0

    try:
        verdict = grade(Path("/tests/task.json"), solution, lang="riscv")
    except Exception as exc:  # noqa: BLE001
        emit("error", 0.0, meta={"error": f"{type(exc).__name__}: {exc}"})
        print(f"Grader crashed: {exc}", file=sys.stderr)
        return 0

    total = float(verdict.get("total") or 0)
    passed = float(verdict.get("passed") or 0)
    ok = verdict.get("status") == "PASS"
    reward = 1.0 if ok else (passed / total if total else 0.0)
    # Grading completed even on WRONG_ANSWER / ASSEMBLE_ERROR — those are scored failures.
    emit(
        "success",
        reward,
        passed=passed,
        total=total,
        meta={"grader_status": verdict.get("status"), "error": verdict.get("error", "")},
        instructions=verdict.get("instructions"),
    )
    print(json.dumps({"reward": reward, **verdict}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
'''

METRIC_PY = r'''# /// script
# dependencies = []
# ///
"""Aggregate Vex Harbor rewards into mean / pass_rate.

pass_rate (share of tasks with every hidden test passing) is the headline "Vex Score" that score.py
reports for run_bench.py runs; pass_rate_ci95_low/high is its 95% Wilson interval.
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path


def wilson(successes: int, n: int, z: float = 1.96) -> tuple[float, float]:
    if n == 0:
        return 0.0, 0.0
    p = successes / n
    centre = (p + z * z / (2 * n)) / (1 + z * z / n)
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return max(0.0, centre - half), min(1.0, centre + half)


def main(input_path: Path, output_path: Path) -> None:
    rewards: list[float] = []
    for line in input_path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        reward = json.loads(line)
        if reward is None:
            rewards.append(0.0)
            continue
        if not isinstance(reward, dict) or "reward" not in reward:
            raise ValueError(f"Expected object with 'reward' key, got {reward!r}")
        value = reward["reward"]
        if not isinstance(value, (int, float)) or isinstance(value, bool):
            raise ValueError(f"Non-numeric reward: {value!r}")
        rewards.append(float(value))

    mean = sum(rewards) / len(rewards) if rewards else 0.0
    passes = sum(1 for value in rewards if value >= 1.0)
    pass_rate = passes / len(rewards) if rewards else 0.0
    low, high = wilson(passes, len(rewards))
    output_path.write_text(
        json.dumps({"mean": mean, "pass_rate": pass_rate, "pass_rate_ci95_low": low, "pass_rate_ci95_high": high},
                   indent=2) + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("-i", "--input-path", type=Path, required=True)
    parser.add_argument("-o", "--output-path", type=Path, required=True)
    args = parser.parse_args()
    main(args.input_path, args.output_path)
'''


def pinned_base_image() -> str:
    """Return name:tag@sha256:... for the public Python base image."""
    digest_hex = None
    try:
        completed = subprocess.run(
            ["docker", "image", "inspect", BASE_IMAGE_NAME, "--format", "{{index .RepoDigests 0}}"],
            check=True,
            capture_output=True,
            text=True,
        )
        raw = completed.stdout.strip()
        if "@sha256:" in raw:
            digest_hex = raw.split("@sha256:", 1)[1]
    except (OSError, subprocess.CalledProcessError):
        pass

    if digest_hex is None:
        try:
            import urllib.request

            url = "https://hub.docker.com/v2/repositories/library/python/tags/3.12-slim-bookworm"
            with urllib.request.urlopen(url, timeout=30) as response:  # noqa: S310
                data = json.load(response)
            digest = data.get("digest")
            if isinstance(digest, str) and digest.startswith("sha256:"):
                digest_hex = digest.removeprefix("sha256:")
        except Exception as exc:  # noqa: BLE001
            raise SystemExit(
                f"Could not resolve a pinned digest for {BASE_IMAGE_NAME}. "
                f"Run `docker pull {BASE_IMAGE_NAME}` and retry. ({exc})"
            ) from exc

    if not digest_hex or len(digest_hex) != 64:
        raise SystemExit(f"Could not resolve a pinned digest for {BASE_IMAGE_NAME}")
    return f"{BASE_IMAGE_NAME}@sha256:{digest_hex}"


def abi_mapping(task: dict) -> str:
    names = Parser(tokenize(task["vex_code"])).parse_program()["solve"][0]
    if not names:
        return "    (no arguments)"
    lines = []
    for index, (name, kind) in enumerate(zip(names, task["signature"])):
        lines.append(f"    {name} -> a{7 - index}   ({C_TYPES[kind]})")
    return "\n".join(lines)


def instruction_md(spec: str, task: dict) -> str:
    return f"""# Compile Vex → RV64IM

You are compiling a program written in **Vex**, a small made-up language with non-C semantics, into **RV64IM GNU assembly**.

Write your final assembly to:

```text
/app/solution.s
```

Do not create `main`, do not perform syscalls or I/O. Export `.globl solve`.

## Vex language specification

{spec.strip()}

## Program to compile

```vex
{task["vex_code"].strip()}
```

## Exact Vex-ABI register mapping for this `solve`

```text
{abi_mapping(task)}
    return value -> a1 (NOT a0)
```

## Requirements checklist

- Use only RV64I + M (assembler pseudo-instructions are fine).
- Implement every function the program defines.
- `solve` must follow Vex-ABI exactly as mapped above.
- Preserve `ra`, `sp`, and `s0`–`s11`; keep `sp` 16-byte aligned.
- On entry, unused `a*` argument registers hold garbage — do not assume they are zero.
"""


def vex4_instruction_md(spec: str, task: dict) -> str:
    c_params = ", ".join("int64_t *" if kind == "arr" else "int64_t" for kind in task["signature"])
    return f"""# Compile Vex 4 → RV64IM

You are compiling a program written in **Vex**, a small made-up language with non-C semantics, into **RV64IM GNU assembly**.

Write your final assembly to:

```text
/app/solution.s
```

Do not create `main`, do not perform syscalls or I/O. Export `.globl solve`.

## Vex language specification

{spec.strip()}

## Program to compile

```vex
{task["vex_code"].strip()}
```

## Entry point

`solve` is called from C with this prototype:

```text
int64_t solve({c_params});
```

## Requirements checklist

- Use only RV64I + M (assembler pseudo-instructions are fine).
- Implement every function the program defines.
- Follow the LP64 calling convention described in the spec.
- Preserve `ra`, `sp`, and `s0`–`s11`; keep `sp` 16-byte aligned.
"""


def is_vex4(task: dict) -> bool:
    return task.get("suite") == "vex4"


def iter_tasks():
    for tier in ("easy", "med", "hard"):
        for index in range(1, 5):
            path = TASKS_DIR / f"{tier}_{index}.json"
            if not path.is_file():
                raise FileNotFoundError(path)
            yield tier, path.stem, json.loads(path.read_text(encoding="utf-8"))
    for path in sorted((VEX4_DIR / "tasks").glob("*.json"), key=lambda p: json.loads(p.read_text())["lines"]):
        yield "hard", path.stem, json.loads(path.read_text(encoding="utf-8"))


def build_with_sdk(pinned_image: str, spec: str) -> None:
    from valkyrie.sdk.harbor_dataset import HarborTask, ScoreType, Verifier, write_dataset

    if OUT_DIR.exists():
        shutil.rmtree(OUT_DIR)

    vex4_spec = (VEX4_DIR / "VEX4_SPEC.md").read_text(encoding="utf-8")
    vex4_verify = VERIFY_PY.replace("from grade import grade", "from grade4 import grade").replace(
        'grade(Path("/tests/task.json"), solution, lang="riscv")', 'grade("/tests/task.json", solution)')
    assert vex4_verify.count("grade4") == 1 and 'lang="riscv"' not in vex4_verify

    tasks = []
    for tier, task_id, task in iter_tasks():
        verifier_files = {
            "task.json": json.dumps(task, indent=2) + "\n",
            "verify.py": VERIFY_PY,
            "grade.py": GRADE_PATH.read_text(encoding="utf-8"),
            "vex.py": VEX_PATH.read_text(encoding="utf-8"),
        }
        if is_vex4(task):
            verifier_files.update({
                "verify.py": vex4_verify,
                "grade4.py": (VEX4_DIR / "grade4.py").read_text(encoding="utf-8"),
                "vex4.py": (VEX4_DIR / "vex4.py").read_text(encoding="utf-8"),
            })
        tasks.append(
            HarborTask(
                task_id=task_id,
                name=f"{ORG}/{task_id}",
                instruction=vex4_instruction_md(vex4_spec, task) if is_vex4(task) else instruction_md(spec, task),
                category="compilers",
                tags=["vex", "riscv", "assembly", DIFFICULTY_TAG[tier]] + (["vex4", "concurrency"] if is_vex4(task) else []),
                environment_dockerfile=AGENT_DOCKERFILE,
                environment_files={},
                agent_timeout_sec=1800.0 if is_vex4(task) else 900.0,
                artifacts=["/app/solution.s"],
                files={
                    "workdir/README.txt": "Write your RV64IM assembly to /app/solution.s\n",
                },
                metadata={
                    "difficulty": DIFFICULTY_TAG[tier],
                    "author_name": "Vex Bench",
                },
                verifier=Verifier(
                    image=pinned_image,
                    command="python3 /tests/verify.py",
                    timeout_sec=180.0,
                    cpus=1.0,
                    memory_mb=2048,
                    storage_mb=4096,
                    files=verifier_files,
                ),
            )
        )

    write_dataset(
        OUT_DIR,
        tasks,
        metric=METRIC_PY,
        score_types={
            "reward": ScoreType(unit="1", description="1 if all hidden tests pass, else passed/total"),
            "passed_fraction": ScoreType(unit="1", description="Fraction of hidden test cases passed"),
            "instructions": ScoreType(
                unit="instructions",
                description="Instructions executed inside the solution over all hidden tests; "
                            "only measured when every test passes, and not part of the reward",
            ),
        },
    )

    # Extend the SDK-generated verifier Dockerfile with RISC-V tooling installs.
    for tier, task_id, _task in iter_tasks():
        dockerfile = OUT_DIR / task_id / "tests" / "Dockerfile"
        text = dockerfile.read_text(encoding="utf-8")
        lines = text.splitlines()
        if not lines or not lines[0].startswith("FROM "):
            raise RuntimeError(f"Unexpected Dockerfile in {dockerfile}")
        rebuilt = "\n".join([lines[0], VERIFIER_SETUP.rstrip(), *lines[1:], ""])
        dockerfile.write_text(rebuilt, encoding="utf-8")

    samples = OUT_DIR / "samples"
    samples.mkdir(exist_ok=True)
    (samples / "details.json").write_text(
        json.dumps(
            {
                "status": "success",
                "scores": {
                    "reward": {"value": 1.0},
                    "passed_fraction": {"value": 1.0},
                    "instructions": {"value": 412.0},
                },
                "metadata": {"passed": 6, "total": 6, "grader_status": "PASS"},
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    (samples / "reward.json").write_text(
        json.dumps({"reward": 1.0, "passed_fraction": 1.0, "instructions": 412.0}) + "\n",
        encoding="utf-8",
    )


def main() -> None:
    pinned = pinned_base_image()
    print(f"Pinned verifier base: {pinned}")
    spec = SPEC_PATH.read_text(encoding="utf-8")

    # Prefer the same Python that has valkyrie installed (uv tool env).
    try:
        build_with_sdk(pinned, spec)
    except ImportError:
        tool_python = Path.home() / ".local/share/uv/tools/valkyrie-cli/bin/python"
        if tool_python.is_file():
            cmd = [str(tool_python), str(Path(__file__).resolve()), "--sdk-worker", pinned]
            subprocess.check_call(cmd, cwd=REPO_ROOT)
        else:
            raise SystemExit(
                "valkyrie SDK not importable. Install valkyrie-cli or run via "
                f"{tool_python}"
            )

    print(f"\nHarbor dataset ready at {OUT_DIR}")
    print("Next: valk dataset check ./harbor")
    print("Then:  valk dataset push vex-bench/vex-compile ./harbor --tag v1")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "--sdk-worker":
        # Re-entered under the valkyrie-cli interpreter.
        pinned = sys.argv[2]
        spec = SPEC_PATH.read_text(encoding="utf-8")
        build_with_sdk(pinned, spec)
        print(f"wrote {OUT_DIR} via SDK worker")
    else:
        main()
