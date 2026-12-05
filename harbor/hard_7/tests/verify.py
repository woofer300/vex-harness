#!/usr/bin/env python3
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
