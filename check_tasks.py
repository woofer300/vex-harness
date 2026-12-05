"""Calibration checker for Vex tasks (default: the whole suite, tasks/<tier>_<number>.json).

For each task it checks that the test cases:
- run under vex.run_vex (syntax, 1-indexed bounds, termination) with well-typed int64 arguments, never
  overflow int64 (Python and RISC-V results would diverge), and stay within per-case step and recursion
  budgets that keep grading and diagnosis fast;
- have mostly distinct outputs;
- catch each "standard C" misreading of the four Vex rules (misreadings.py) on enough cases, and catch
  32-bit arithmetic (RISC-V code using lw/addw/mulw/divw instead of the 64-bit instructions);
- cover the program: every statement runs, every `if` goes both ways, every `while` loops at least twice;
- kill every single-token mutant of the program (an operator swap, or a constant off by one) that some valid
  random input from task_inputs.py tells apart from the original. Mutants that no input in that pool
  distinguishes are reported as likely equivalent.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
from copy import deepcopy
import json
import math
import os
from pathlib import Path
import signal
import sys

from misreadings import Nontermination, Trace, outcome, parse, run_variant
from score import suite_task_paths
from task_inputs import Draw, sample
from vex import run_vex, tokenize

CASE_RANGE = (20, 32)
MIN_DIFFERING = 5  # each misreading must change the result of at least this many cases...
MIN_DIFFERING_FRACTION = 1 / 3  # ...and at least this fraction of them
MIN_INT32_DIFFERING = 3
MIN_DISTINCT_FRACTION = 0.8
STEP_BUDGET = 5_000  # statements executed per case
TOTAL_STEP_BUDGET = 100_000  # summed over a task's cases (grade.py and diagnose.py re-run the interpreter)
DEPTH_BUDGET = 70  # Vex call depth: grade.py's run_vex recurses in Python under the default recursion limit
POOL_SIZE = 400
VARIANT_STEP_LIMIT = 50_000
INT64 = (-(1 << 63), (1 << 63) - 1)
MUTATIONS = {"+": ["-", "*"], "-": ["+"], "*": ["+", "/"], "/": ["*", "%"], "%": ["/"],
             "<": ["<=", ">"], "<=": ["<", ">="], ">": [">=", "<"], ">=": [">", "<="], "==": ["!="], "!=": ["=="]}


class BudgetError(Exception):
    pass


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


def reference(src, case):
    """The real Vex result for a case and a Trace of what ran; raises if the case is not a valid test."""
    trace = Trace()
    try:
        value = run_variant(src, deepcopy(case), no_wrap=True, trace=trace, step_limit=STEP_BUDGET)
    except Nontermination as exc:
        raise BudgetError(f"over budget: {exc}") from exc
    if trace.depth > DEPTH_BUDGET:
        raise BudgetError(f"recursion depth {trace.depth} > {DEPTH_BUDGET}")
    return value, trace


def argument_problem(signature, case):
    if not isinstance(case, list) or len(case) != len(signature):
        return "arity does not match the signature"
    for kind, value in zip(signature, case):
        if kind == "arr" and not isinstance(value, list):
            return f"expected an array, got {value!r}"
        if any(type(v) is not int or not INT64[0] <= v <= INT64[1] for v in (value if kind == "arr" else [value])):
            return f"argument {value!r} is not made of signed 64-bit integers"
    return None


def min_differing(count):
    return max(MIN_DIFFERING, math.ceil(count * MIN_DIFFERING_FRACTION))


def modes_for(signature):
    modes = {"c_prec": {"c_prec": True}, "trunc_div": {"trunc_div": True}, "c_bool": {"c_bool": True}}
    if "arr" in signature:
        modes["zero_index"] = {"zero_index": True}
    modes["full_c"] = {k: True for m in modes.values() for k in m}
    return modes


def variant(src, case, **flags):
    return outcome(lambda: run_variant(src, deepcopy(case), step_limit=VARIANT_STEP_LIMIT, **flags))


def differing_modes(src, case, expected, modes):
    """Names of the misreading modes, plus "int32", whose result for this case differs from the real one."""
    names = {name for name, flags in modes.items() if variant(src, case, **flags) != expected}
    return names | ({"int32"} if variant(src, case, int32=True) != expected else set())


def show(e):
    """Vex source for an expression (binary operators group right-to-left, so only left operands need parens)."""
    tag = e[0]
    if tag == "num":
        return str(e[1])
    if tag == "var":
        return e[1]
    if tag == "neg":
        return f"-({show(e[1])})" if e[1][0] == "binop" else f"-{show(e[1])}"
    if tag == "arr_get":
        return f"{e[1]}[{show(e[2])}]"
    if tag == "call":
        return f"{e[1]}({', '.join(map(show, e[2]))})"
    _, op, left, right = e
    return f"{f'({show(left)})' if left[0] == 'binop' else show(left)} {op} {show(right)}"


def show_stmt(s):
    tag = s[0]
    if tag == "let":
        return f"let {s[1]} = {show(s[2])};"
    if tag == "assign":
        return f"{s[1]} = {show(s[2])};"
    if tag == "arr_set":
        return f"{s[1]}[{show(s[2])}] = {show(s[3])};"
    if tag == "return":
        return f"return {show(s[1])};"
    return f"{tag} ({show(s[1])}) {{...}}"


def statements(src):
    """(function name, statement) for every statement of the program, in source order."""
    found = []

    def walk(body, name):
        for s in body:
            found.append((name, s))
            if s[0] == "if":
                walk(s[2], name)
                walk(s[3], name)
            elif s[0] == "while":
                walk(s[2], name)

    for name, (_, body) in parse(src, False).items():  # the same cached parse run_variant traces
        walk(body, name)
    return found


def required_items(src):
    """Coverage the cases must reach, each mapped to the problem reported when it is missing."""
    items = {}
    for name, s in statements(src):
        items[("stmt", id(s))] = f"{name}: `{show_stmt(s)}` never runs"
        if s[0] == "if":
            items[("if", id(s), True)] = f"{name}: `if ({show(s[1])})` is never true"
            items[("if", id(s), False)] = f"{name}: `if ({show(s[1])})` is never false"
        elif s[0] == "while":
            items[("loop", id(s))] = f"{name}: `while ({show(s[1])})` never runs its body twice in one case"
    return items


def covered_items(trace):
    items = {("stmt", key) for key in trace.stmts}
    items |= {("if", key, taken) for key, taken in trace.branches}
    return items | {("loop", key) for key, trips in trace.loops.items() if trips >= 2}


def mutants(src):
    """Single-token mutants as (label, source): operator swaps and integer constants +/- 1 that still parse."""
    tokens = [value for kind, value in tokenize(src) if kind != "EOF"]
    kinds = [kind for kind, _ in tokenize(src) if kind != "EOF"]
    found = []
    for i, (kind, value) in enumerate(zip(kinds, tokens)):
        if kind == "OP":
            replacements = MUTATIONS.get(value, [])
        elif kind == "NUM":
            replacements = [str(int(value) + 1)] + ([str(int(value) - 1)] if int(value) > 0 else [])
        else:
            continue
        for replacement in replacements:
            text = " ".join(tokens[:i] + [replacement] + tokens[i + 1:])
            try:
                parse(text)
            except SyntaxError:
                continue
            context = " ".join(tokens[max(0, i - 5):i] + [f"[{value}->{replacement}]"] + tokens[i + 1:i + 5])
            found.append((context, text))
    return found


def distinguishes(text, cases, results):
    return any(variant(text, case) != result for case, result in zip(cases, results))


def input_pool(name, src, size=POOL_SIZE, tag="gate"):
    """`size` valid random inputs for the task and their results; deterministic for a given (name, tag)."""
    rng = Draw(f"{name}:{tag}")
    cases, results = [], []
    for _ in range(size * 50):
        if len(cases) == size:
            break
        case = sample(name, rng)
        try:
            value, _ = reference(src, case)
        except (BudgetError, OverflowError, IndexError, ZeroDivisionError, RecursionError):
            continue
        cases.append(case)
        results.append(value)
    return cases, results


def check_task(path):
    parse.cache_clear()
    path = Path(path)
    task = json.loads(path.read_text(encoding="utf-8"))
    if set(task) != {"name", "vex_code", "signature", "test_cases"}:
        return False, f"## {path}\n  PROBLEM: bad keys {sorted(task)}\n"
    src, sig, cases = task["vex_code"], task["signature"], task["test_cases"]
    lines, problems = [f"## {task['name']} ({path})"], []
    if task["name"] != path.stem:
        problems.append(f"name {task['name']!r} does not match file name")
    if not CASE_RANGE[0] <= len(cases) <= CASE_RANGE[1]:
        problems.append(f"{len(cases)} test cases (want {CASE_RANGE[0]}-{CASE_RANGE[1]})")

    expected, traces, invalid = [], [], []
    for i, case in enumerate(cases, 1):
        problem = argument_problem(sig, case)
        if problem:
            invalid.append(f"case {i}: {problem}")
            continue
        try:
            value, trace = reference(src, case)
            if run_vex_guarded(src, deepcopy(case)) != value:
                invalid.append(f"case {i}: checker evaluator disagrees with run_vex")
        except OverflowError as exc:
            invalid.append(f"case {i}: {exc} (Python/RISC-V results would diverge)")
            continue
        except Exception as exc:
            invalid.append(f"case {i}: {type(exc).__name__}: {exc}")
            continue
        expected.append(value)
        traces.append(trace)
    if invalid or not cases:
        problems += invalid or ["no test cases"]
        return False, "\n".join(lines + [f"  PROBLEM: {p}" for p in problems]) + "\n"

    count = len(cases)
    total_steps = sum(t.steps for t in traces)
    lines.append(f"expected: {expected}")
    lines.append(f"steps: max {max(t.steps for t in traces)}/case, total {total_steps}; "
                 f"max call depth {max(t.depth for t in traces)}")
    if total_steps > TOTAL_STEP_BUDGET:
        problems.append(f"cases run {total_steps} steps in total (budget {TOTAL_STEP_BUDGET})")
    distinct = len(set(expected))
    lines.append(f"distinct outputs: {distinct}/{count}")
    if distinct < math.ceil(MIN_DISTINCT_FRACTION * count):
        problems.append(f"only {distinct}/{count} distinct outputs")

    modes = modes_for(sig)
    diffs = [differing_modes(src, case, value, modes) for case, value in zip(cases, expected)]
    for mode, need in [(m, min_differing(count)) for m in modes] + [("int32", MIN_INT32_DIFFERING)]:
        hits = sum(mode in d for d in diffs)
        lines.append(f"  [{'ok ' if hits >= need else 'LOW'}] {mode:<10} differs {hits}/{count} (need {need})")
        if hits < need:
            problems.append(f"mode {mode} differs on only {hits}/{count} (need {need})")

    items = required_items(src)
    reached = set().union(*(covered_items(t) for t in traces))
    missing = [text for item, text in items.items() if item not in reached]
    lines.append(f"coverage: {len(items) - len(missing)}/{len(items)} items")
    problems += [f"coverage: {text}" for text in missing]

    pool = None
    killed, equivalent, missed = 0, 0, []
    found = mutants(src)
    for label, text in found:
        if distinguishes(text, cases, expected):
            killed += 1
            continue
        pool = pool or input_pool(task["name"], src)
        if distinguishes(text, *pool):
            missed.append(label)
        else:
            equivalent += 1
    lines.append(f"mutants: {killed}/{len(found)} killed, {equivalent} likely equivalent, {len(missed)} missed")
    problems += [f"mutant survives but random inputs kill it: {label}" for label in missed]

    lines += [f"  PROBLEM: {p}" for p in problems]
    return not problems, "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("tasks", nargs="*", type=Path, default=suite_task_paths())
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 1)
    args = parser.parse_args()
    with ProcessPoolExecutor(max_workers=max(1, args.jobs)) as pool:
        results = list(pool.map(check_task, args.tasks))
    for _, report in results:
        print(report)
    ok = all(passed for passed, _ in results)
    print("ALL CHECKS PASSED" if ok else "CHECKS FAILED")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
