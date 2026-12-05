# /// script
# dependencies = []
# ///
"""Aggregate Vex Harbor rewards into mean / pass_rate."""
from __future__ import annotations

import argparse
import json
from pathlib import Path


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
    pass_rate = sum(1 for value in rewards if value >= 1.0) / len(rewards) if rewards else 0.0
    output_path.write_text(
        json.dumps({"mean": mean, "pass_rate": pass_rate}, indent=2) + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("-i", "--input-path", type=Path, required=True)
    parser.add_argument("-o", "--output-path", type=Path, required=True)
    args = parser.parse_args()
    main(args.input_path, args.output_path)
