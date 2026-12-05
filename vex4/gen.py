"""Random Vex 4 program generator with a target line count, plus task building and rule checks.

  python3 gen.py NAME SEED TARGET_LINES [--no-var-div]

Candidates are rejected until all six test cases run cleanly and switching off any single rule
changes the answer on at least three of them. --no-var-div drops `/` and `%` with non-constant
divisors, which is needed past roughly 200 lines (otherwise nearly every candidate divides by zero).
"""
import argparse
import copy
import json
from pathlib import Path
import random

from vex4 import Reject, run


class Gen:
    def __init__(self, seed, target, helpers, par_loops=False, var_div=True):
        self.par_loops = par_loops
        self.var_div = var_div
        self.in_par = False
        self.r = random.Random(seed)
        self.target = target
        self.n_helpers = helpers
        self.L = []
        self.nloop = 0
        self.rvars = ["n", "k"]
        self.mut = ["k"]
        self.helpers = []

    def emit(self, ind, text):
        self.L.append("    " * ind + text)

    def plus(self, ed):
        return "-" if ed % 2 else "+"

    def minus(self, ed):
        return "+" if ed % 2 else "-"

    def op(self):
        if not self.var_div:
            return self.r.choices(["+", "-", "*", "<", ">", "==", "<=", "!="], [5, 5, 2, 1, 1, 1, 0.5, 0.5])[0]
        return self.r.choices(
            ["+", "-", "*", "/", "%", "<", ">", "==", "<=", "!="],
            [5, 5, 2, 1, 1, 1, 1, 1, 0.5, 0.5],
        )[0]

    def read_idx(self, ed, iv):
        c = [str(self.r.randint(1, 4)), "n"]
        if iv:
            c += [iv, iv, f"{iv} {self.plus(ed)} 1", f"n {self.minus(ed)} {iv}"]
        return self.r.choice(c)

    def write_idx(self, ed, iv):
        c = [str(self.r.randint(0, 3))]
        if iv:
            c += [iv, iv, f"n {self.minus(ed)} {iv}"]
        return self.r.choice(c)

    def atom(self, vars_, ed, iv, depth, arr):
        x = self.r.random()
        if x < 0.42:
            return self.r.choice(vars_)
        if x < 0.60:
            return str(self.r.randint(1, 9))
        if x < 0.76 and arr:
            return f"arr[{self.read_idx(ed, iv)}]"
        if x < 0.94 and depth < 2:
            return "(" + self.expr(vars_, ed, iv, depth + 1, arr) + ")"
        if self.helpers and depth < 1 and arr:
            h = self.r.choice(self.helpers)
            second = self.r.choice(vars_ + [str(self.r.randint(1, 9))])
            return f"{h}({self.r.choice(vars_)}, {second})"
        return self.r.choice(vars_)

    def expr(self, vars_, ed, iv, depth=0, arr=True, nops=None):
        n = nops or self.r.choice([1, 2, 2, 3] if depth == 0 else [1, 1, 2, 2])
        out = self.atom(vars_, ed, iv, depth, arr)
        for _ in range(n):
            out += f" {self.op()} " + self.atom(vars_, ed, iv, depth, arr)
        return out

    def simple(self, ind, ed, iv):
        if self.r.random() < 0.3:
            self.emit(ind, f"arr[{self.write_idx(ed, iv)}] = {self.expr(self.rvars, ed, iv)};")
            return
        v = self.r.choice(self.mut)
        y = self.r.random()
        mod = self.r.choice([7, 11, 13, 17, 23])
        if y < 0.15:
            self.emit(ind, f"{v} = {v} % {mod};")
        elif y < 0.40:
            self.emit(ind, f"{v} = ({self.expr(self.rvars, ed, iv, 1)}) % {mod};")
        else:
            self.emit(ind, f"{v} = {self.expr(self.rvars, ed, iv)};")

    def body_stmt(self, ind, ed, iv, nest, allow_loop=False):
        x = self.r.random()
        if self.in_par:
            if nest > 0 and x < 0.3:
                self.ifelse(ind, ed, iv, 0)
            else:
                self.simple(ind, ed, iv)
            return
        if allow_loop and x < 0.15:
            self.loop(ind, ed, 1)
        elif nest > 0 and x < 0.38:
            self.ifelse(ind, ed, iv, nest - 1, allow_loop)
        elif nest > 0 and x < 0.52:
            self.par(ind, ed, iv)
        else:
            self.simple(ind, ed, iv)

    def ifelse(self, ind, ed, iv, nest, allow_loop=False):
        self.emit(ind, f"if ({self.expr(self.rvars, ed, iv, 0, True, self.r.choice([1, 2]))}) {{")
        for _ in range(self.r.randint(1, 2)):
            self.body_stmt(ind + 1, ed, iv, nest, allow_loop)
        self.emit(ind, "} else {")
        for _ in range(self.r.randint(1, 3)):
            self.body_stmt(ind + 1, ed + 1, iv, nest, allow_loop)
        self.emit(ind, "}")

    def par(self, ind, ed, iv):
        self.emit(ind, "par {")
        self.in_par = True
        nb = self.r.choice([2, 3, 3])
        for k in range(nb):
            if self.par_loops and self.r.random() < 0.5:
                self.simple(ind + 1, ed, iv)
            if self.par_loops:
                self.loop(ind + 1, ed, 1)
            for _ in range(self.r.randint(1, 2) if self.par_loops else self.r.randint(2, 3)):
                if self.r.random() < 0.2:
                    self.ifelse(ind + 1, ed, iv, 0)
                else:
                    self.simple(ind + 1, ed, iv)
            if k < nb - 1:
                self.emit(ind, "} {")
        self.in_par = False
        self.emit(ind, "}")

    def loop(self, ind, ed, depth):
        self.nloop += 1
        iv = f"i{self.nloop}"
        self.emit(ind, f"let {iv} = 1;")
        self.emit(ind, f"while (n {self.minus(ed)} {iv}) {{")
        self.rvars.append(iv)
        for _ in range(self.r.randint(1, 2) if self.in_par else self.r.randint(2, 4)):
            if depth < 1 and self.target >= 80 and self.r.random() < 0.15:
                self.loop(ind + 1, ed, depth + 1)
            else:
                self.body_stmt(ind + 1, ed, iv, 2)
        self.emit(ind + 1, f"{iv} = {iv} {self.plus(ed)} 1;")
        self.emit(ind, "}")
        self.rvars.remove(iv)

    def helper(self, name):
        self.emit(0, f"fn {name}(x, y) {{")
        self.emit(1, f"let t = {self.expr(['x', 'y'], 0, None, 0, False)};")
        self.emit(1, f"if ({self.expr(['x', 'y', 't'], 0, None, 0, False, 1)}) {{")
        self.emit(2, f"t = {self.expr(['x', 'y', 't'], 0, None, 0, False)};")
        self.emit(1, "} else {")
        self.emit(2, f"t = {self.expr(['x', 'y', 't'], 1, None, 0, False)};")
        self.emit(1, "}")
        self.emit(1, f"return {self.expr(['t', 'x', 'y'], 0, None, 0, False, self.r.choice([1, 2]))};")
        self.emit(0, "}")
        self.emit(0, "")

    def program(self):
        for h in range(self.n_helpers):
            name = f"h{h + 1}"
            self.helper(name)
        self.helpers = [f"h{h + 1}" for h in range(self.n_helpers)]
        self.emit(0, "fn solve(arr, n, k) {")
        for v in "abcd"[: 3 if self.target < 40 else 4]:
            self.emit(1, f"let {v} = {self.expr(self.rvars, 0, None)};")
            self.rvars.append(v)
            self.mut.append(v)
        while len(self.L) < self.target - 8:
            x = self.r.random()
            if x < 0.35:
                self.loop(1, 0, 0)
            elif x < 0.65:
                self.ifelse(1, 0, None, 2, True)
            elif x < 0.80:
                self.par(1, 0, None)
            else:
                self.simple(1, 0, None)
        self.emit(1, "let s = 0;")
        self.emit(1, "let q = 1;")
        self.emit(1, "while ((n + 1) - q) {")
        self.emit(2, "s = (s * 3) + arr[q];")
        self.emit(2, "q = q + 1;")
        self.emit(1, "}")
        self.emit(1, f"return s + {self.expr([v for v in self.mut], 0, None, 0, False, self.r.choice([1, 2]))};")
        self.emit(0, "}")
        return "\n".join(self.L) + "\n"


def make_tests(rng, count):
    tests = []
    for _ in range(count):
        n = rng.randint(4, 6)
        tests.append([[rng.randint(-9, 9) for _ in range(n)], n, rng.randint(-9, 9)])
    return tests


NEED = ["dir_flip", "write0", "while_nz", "else_swap", "par_else", "op5", "split", "slices"]
HELPERS = 2


def source(seed, target, var_div):
    return Gen(seed, target, HELPERS, True, var_div).program()


def evaluate(src, seed):
    """Return (tests, expected, rule_differs), or None if the program is rejected."""
    rng = random.Random(seed ^ 0x5EED)
    tests, expected = [], []
    for case in make_tests(rng, 30):
        try:
            expected.append(run(src, copy.deepcopy(case)))
        except Reject:
            return None
        tests.append(case)
        if len(tests) == 6:
            break
    if len(set(expected)) < 5:
        return None
    differs = {}
    for rule in NEED:
        count = 0
        for case, want in zip(tests, expected):
            try:
                count += run(src, copy.deepcopy(case), {rule: False}) != want
            except Reject:
                count += 1
        differs[rule] = count
    return tests, expected, differs


def build_task(name, seed0, target, var_div=True, tries=40000):
    for attempt in range(tries):
        seed = seed0 * 100003 + attempt
        src = source(seed, target, var_div)
        found = evaluate(src, seed)
        if found and all(found[2][rule] >= 3 for rule in NEED):
            tests, expected, differs = found
            return {"name": name, "vex_code": src, "signature": ["arr", "int", "int"], "test_cases": tests,
                    "expected": expected, "rule_differs": differs, "lines": src.count("\n"),
                    "seed": seed, "target": target, "var_div": var_div}
    raise RuntimeError(f"no task found for {name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("name")
    parser.add_argument("seed", type=int)
    parser.add_argument("target", type=int)
    parser.add_argument("--no-var-div", action="store_true")
    args = parser.parse_args()
    task = build_task(args.name, args.seed, args.target, not args.no_var_div)
    out = Path(__file__).resolve().parent / "tasks" / f"{args.name}.json"
    out.write_text(json.dumps(task, indent=1) + "\n", encoding="utf-8")
    print(args.name, "lines", task["lines"], "differs", task["rule_differs"])
