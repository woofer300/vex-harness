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

from vex import Parser, i64, run_vex, tokenize

MIN_DIFFERING = 5
CASE_RANGE = (6, 8)
SUITE = [f"tasks/{tier}_{i}.json" for tier in ("easy", "med", "hard") for i in range(1, 5)]
STEP_LIMIT = 200_000
DEPTH_LIMIT = 200

C_LEVELS = [{"==", "!="}, {"<", "<=", ">", ">="}, {"+", "-"}, {"*", "/", "%"}]


class CParser(Parser):
    """Same AST as vex.Parser, but C precedence with left associativity."""

    def parse_expr(self, level=0):
        if level == len(C_LEVELS):
            return self.parse_unary()
        left = self.parse_expr(level + 1)
        while self.peek()[0] == "OP" and self.peek()[1] in C_LEVELS[level]:
            op = self.eat("OP")
            left = ("binop", op, left, self.parse_expr(level + 1))
        return left


class Nontermination(Exception):
    pass


def trunc_divmod(l, r):
    q = abs(l) // abs(r)
    if (l < 0) != (r < 0):
        q = -q
    return q, l - q * r


def run_variant(src, args, zero_index=False, trunc_div=False, c_bool=False, c_prec=False, no_wrap=False):
    funcs = (CParser if c_prec else Parser)(tokenize(src)).parse_program()
    steps = [0]
    true_val, false_val = (1, 0) if c_bool else (0, 1)

    def wrap(v):
        if no_wrap and v != i64(v):
            raise OverflowError(f"int64 overflow: {v}")
        return i64(v)

    def truthy(v):
        return v != 0 if c_bool else v == 0

    def index(arr, idx):
        pos = idx if zero_index else idx - 1
        if pos < 0 or pos >= len(arr):
            raise IndexError(f"bounds error: index {idx} for len {len(arr)}")
        return pos

    def ev(node, env):
        tag = node[0]
        if tag == "num":
            return i64(node[1])
        if tag == "var":
            return env[node[1]]
        if tag == "neg":
            return wrap(-ev(node[1], env))
        if tag == "arr_get":
            arr = env[node[1]]
            return i64(arr[index(arr, ev(node[2], env))])
        if tag == "call":
            return call(node[1], [ev(a, env) for a in node[2]], depth=env["__depth"] + 1)
        _, op, ln, rn = node
        l, r = ev(ln, env), ev(rn, env)
        if op in "+-*":
            return wrap({"+": l + r, "-": l - r, "*": l * r}[op])
        if op in "/%":
            if r == 0:
                raise ZeroDivisionError("division by zero")
            q, m = trunc_divmod(l, r) if trunc_div else (l // r, l % r)
            return wrap(q if op == "/" else m)
        cmp = {"==": l == r, "!=": l != r, "<": l < r, "<=": l <= r, ">": l > r, ">=": l >= r}[op]
        return true_val if cmp else false_val

    def tick():
        steps[0] += 1
        if steps[0] > STEP_LIMIT:
            raise Nontermination(f"exceeded {STEP_LIMIT} steps")

    def block(stmts, env):
        for s in stmts:
            tick()
            tag = s[0]
            if tag in ("let", "assign"):
                env[s[1]] = ev(s[2], env)
            elif tag == "arr_set":
                arr = env[s[1]]
                pos = index(arr, ev(s[2], env))
                arr[pos] = ev(s[3], env)
            elif tag == "if":
                block(s[2] if truthy(ev(s[1], env)) else s[3], env)
            elif tag == "while":
                while truthy(ev(s[1], env)):
                    tick()
                    block(s[2], env)
            elif tag == "return":
                raise Ret(ev(s[1], env))

    class Ret(Exception):
        def __init__(self, val):
            self.val = val

    def call(name, call_args, depth=0):
        if depth > DEPTH_LIMIT:
            raise Nontermination(f"recursion depth > {DEPTH_LIMIT}")
        params, body = funcs[name]
        env = dict(zip(params, call_args))
        env["__depth"] = depth
        try:
            block(body, env)
        except Ret as r:
            return r.val
        return 0

    return call("solve", list(args))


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


def outcome(fn):
    try:
        return fn()
    except (IndexError, ZeroDivisionError, Nontermination, RecursionError, KeyError) as exc:
        return f"ERR:{type(exc).__name__}"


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
