"""Calibration checker for Vex tasks.

For each task: runs every test case through vex.run_vex (syntax, 1-indexed bounds,
termination, distinct outputs), then re-evaluates the same source under "standard C"
misreadings and counts how many test cases each misreading gets wrong.
"""
import argparse
from copy import deepcopy
import json
from pathlib import Path
import signal
import sys

from misreadings import Nontermination, outcome, run_variant
from vex import run_vex

MIN_DIFFERING = 5
CASE_RANGE = (6, 8)
SUITE = [f"tasks/{tier}_{i}.json" for tier in ("easy", "med", "hard") for i in range(1, 5)]


def run_vex_guarded(src, args, seconds=5):
    def on_alarm(signum, frame):
        raise Nontermination(f"run_vex exceeded {seconds}s")

    old = signal.signal(signal.SIGALRM, on_alarm)
    signal.alarm(seconds)
    try:
        return run_vex(src, args=args)
    finally:
        signal.alarm(0)
        signal.signal(signal.SIGALRM, old)


def check_task(path):
    task = json.loads(path.read_text(encoding="utf-8"))
    src, sig, cases = task["vex_code"], task["signature"], task["test_cases"]
    problems = []
    assert set(task) == {"name", "vex_code", "signature", "test_cases"}, f"bad keys {set(task)}"
    if task["name"] != path.stem:
        problems.append(f"name {task['name']!r} does not match file name")
    if not CASE_RANGE[0] <= len(cases) <= CASE_RANGE[1]:
        problems.append(f"{len(cases)} test cases (want {CASE_RANGE[0]}-{CASE_RANGE[1]})")

    expected = []
    for i, case in enumerate(cases, 1):
        assert len(case) == len(sig), f"case {i} arity mismatch"
        try:
            expected.append(run_vex_guarded(src, deepcopy(case)))
        except Exception as exc:
            problems.append(f"case {i}: run_vex raised {type(exc).__name__}: {exc}")
            expected.append(None)
    for i, (case, exp) in enumerate(zip(cases, expected), 1):
        if exp is None:
            continue
        try:
            if run_variant(src, deepcopy(case), no_wrap=True) != exp:
                problems.append(f"case {i}: checker evaluator disagrees with run_vex")
        except OverflowError as exc:
            problems.append(f"case {i}: {exc} (Python/RISC-V results would diverge)")
    if len(set(expected)) != len(cases):
        problems.append(f"outputs not pairwise distinct: {expected}")

    modes = {"c_prec": {"c_prec": True}, "trunc_div": {"trunc_div": True}, "c_bool": {"c_bool": True}}
    if "arr" in sig:
        modes["zero_index"] = {"zero_index": True}
    modes["full_c"] = {k: True for m in modes.values() for k in m}

    print(f"## {task['name']} ({path})")
    print(f"expected: {expected}")
    for mode, flags in modes.items():
        got = [outcome(lambda c=c: run_variant(src, deepcopy(c), **flags)) for c in cases]
        diff = sum(g != e for g, e in zip(got, expected))
        mark = "ok " if diff >= MIN_DIFFERING else "LOW"
        print(f"  [{mark}] {mode:<10} differs {diff}/{len(cases)}: {got}")
        if diff < MIN_DIFFERING:
            problems.append(f"mode {mode} differs on only {diff}/{len(cases)}")
    for p in problems:
        print(f"  PROBLEM: {p}")
    print()
    return not problems


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tasks", nargs="*", type=Path,
                        default=[Path(p) for p in SUITE])
    ok = all([check_task(p) for p in parser.parse_args().tasks])
    print("ALL CHECKS PASSED" if ok else "CHECKS FAILED")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
