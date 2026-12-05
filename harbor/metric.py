# /// script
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
