#!/usr/bin/env python3
"""Compile a Vex Harbor task instruction into /app/solution.s via Modal Model API."""
from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path

from openai import OpenAI

SYSTEM = (
    "You are an expert compiler engineer who translates Vex programs into RV64IM GNU assembly. "
    "Respond with ONLY the assembly source file: no prose, no explanations, no Markdown fences."
)

FENCE_RE = re.compile(
    r"^\s*```(?:asm|riscv|assembly|s)?\s*\n([\s\S]*?)\n```\s*$",
    re.IGNORECASE,
)


def strip_fences(text: str) -> str:
    text = text.strip()
    match = FENCE_RE.match(text)
    if match:
        return match.group(1).strip() + "\n"
    if text.startswith("```") and text.endswith("```"):
        lines = text.splitlines()
        return "\n".join(lines[1:-1]).strip() + "\n"
    return text if text.endswith("\n") else text + "\n"


def fail(message: str) -> None:
    error_path = os.environ.get("VALKYRIE_ERROR_PATH")
    if error_path:
        Path(error_path).write_text(f"AgentError: {message}\n", encoding="utf-8")
    print(message, file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("problem_statement_path", type=Path)
    parser.add_argument("task_id")
    parser.add_argument("--model", required=True)
    parser.add_argument(
        "--base-url",
        default="https://zb98--ep-deepseek-v4-1-flash-1017-server.us-west.modal.direct/v1",
    )
    args = parser.parse_args()

    api_key = os.environ.get("OPENAI_API_KEY")
    if not api_key:
        fail("OPENAI_API_KEY is not set (map -s OPENAI_API_KEY modal-model-key)")

    try:
        instruction = args.problem_statement_path.read_text(encoding="utf-8")
    except OSError as exc:
        fail(f"could not read problem statement: {exc}")

    log_dir = Path("/logs/vex-compiler")
    log_dir.mkdir(parents=True, exist_ok=True)
    (log_dir / "prompt.md").write_text(instruction, encoding="utf-8")

    client = OpenAI(api_key=api_key, base_url=args.base_url, timeout=600, max_retries=2)
    try:
        response = client.chat.completions.create(
            model=args.model,
            messages=[
                {"role": "system", "content": SYSTEM},
                {"role": "user", "content": instruction},
            ],
        )
    except Exception as exc:  # noqa: BLE001
        fail(f"model call failed: {type(exc).__name__}: {exc}")

    content = (response.choices[0].message.content or "").strip()
    if not content:
        fail("model returned empty content")

    asm = strip_fences(content)
    (log_dir / "raw_response.txt").write_text(content + "\n", encoding="utf-8")
    (log_dir / "solution.s").write_text(asm, encoding="utf-8")

    # Harbor tasks expect the assembly at /app/solution.s (WORKDIR).
    out = Path("/app/solution.s")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(asm, encoding="utf-8")
    print(f"Wrote {out} ({len(asm.splitlines())} lines) for task {args.task_id}")


if __name__ == "__main__":
    main()
