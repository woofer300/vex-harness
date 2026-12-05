#!/usr/bin/env python3
"""Mechanical reference compiler: emit a correct RV64IM .s and Python 3 .py for each task.

The generated assembly proves every task is solvable end-to-end under Vex-ABI
(VEX_SPEC.md section 3): solve's k-th argument arrives in a(8-k), the result is
returned in a1, and unused a-registers hold garbage on entry. Each task's `solve`
gets a small entry stub that stages the Vex-ABI registers into a plain LP64
internal convention (a0..a6) and calls `vf_solve`; every other Vex function is
emitted as `vf_<name>` using the same internal convention.

  python3 scripts/reference_solutions.py [tasks...] [--out DIR] [--grade]

With no positional arguments, all suite tasks (score.suite_task_paths()) are
compiled. --grade runs grade.py in the vex-eval image for both modes in
parallel, prints a table, and exits non-zero unless every row is PASS.
"""
from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import sys
import time

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT))

import score  # noqa: E402
from vex import Parser, tokenize  # noqa: E402

# ------------------------- RV64IM codegen -------------------------


class FunctionCompiler:
    """Emit one Vex function as `vf_<name>` with LP64 args and a0 return.

    All locals live in fixed frame slots; expression temporaries are spilled to a
    temp region at the bottom of the frame, so nothing live crosses a call in a
    scratch register. Only a0/t0-t6 are used for evaluation, so no callee-saved
    registers need saving; ra is always saved (uniform frame).
    """

    TEMP_BYTES = 512  # 64 temp slots, far above any real expression depth

    def __init__(self, name, params, body):
        self.name = name
        self.body = body
        self.lines = []
        self.label_counter = 0
        self.td = 0        # current temp depth
        self.td_max = 0
        # Collect all variable slots: params first, then let/assigned names.
        self.slots = {}
        for p in params:
            self.slots[p] = self.new_slot()
        self.collect_vars(body)
        nvars = len(self.slots)
        self.var_base = self.TEMP_BYTES
        self.frame = ((self.TEMP_BYTES + nvars * 8 + 8) + 15) // 16 * 16
        self.params = params

    def new_slot(self):
        return len(self.slots) * 8  # relative to var_base

    def collect_vars(self, stmts):
        for s in stmts:
            tag = s[0]
            if tag in ("let", "assign"):
                if s[1] not in self.slots:
                    self.slots[s[1]] = self.new_slot()
            elif tag == "if":
                self.collect_vars(s[2])
                self.collect_vars(s[3])
            elif tag == "while":
                self.collect_vars(s[2])

    # -- emission helpers ---------------------------------------------------
    def emit(self, line):
        self.lines.append(line)

    def label(self):
        self.label_counter += 1
        return f".L{self.name}_{self.label_counter}"

    def temp_push(self):
        off = self.td * 8
        self.td += 1
        self.td_max = max(self.td_max, self.td)
        return off

    def temp_pop(self):
        self.td -= 1
        return self.td * 8

    def slot_off(self, name):
        return self.var_base + self.slots[name]

    # -- expression emission: result left in a0 ------------------------------
    def expr(self, e):
        tag = e[0]
        if tag == "num":
            self.emit(f"    li   a0, {e[1]}")
        elif tag == "var":
            self.emit(f"    ld   a0, {self.slot_off(e[1])}(sp)")
        elif tag == "neg":
            self.expr(e[1])
            self.emit("    neg  a0, a0")
        elif tag == "arr_get":
            self.expr(e[2])
            self.emit(f"    ld   t1, {self.slot_off(e[1])}(sp)")
            self.emit("    slli t2, a0, 3")
            self.emit("    addi t2, t2, -8")
            self.emit("    add  t2, t1, t2")
            self.emit("    ld   a0, 0(t2)")
        elif tag == "call":
            args = e[2]
            if len(args) > 7:
                raise ValueError("internal calls support at most 7 args")
            offs = []
            for a in args:
                self.expr(a)
                off = self.temp_push()
                self.emit(f"    sd   a0, {off}(sp)")
                offs.append(off)
            for i, off in enumerate(offs):
                self.emit(f"    ld   a{i}, {off}(sp)")
                self.temp_pop()
            self.emit(f"    call vf_{e[1]}")
        elif tag == "binop":
            _, op, l, r = e
            self.expr(l)
            off = self.temp_push()
            self.emit(f"    sd   a0, {off}(sp)")
            self.expr(r)
            self.emit("    mv   t2, a0")
            self.emit(f"    ld   t1, {self.temp_pop()}(sp)")
            self.binop(op)
        else:
            raise ValueError(f"bad expr {e}")

    def binop(self, op):
        # operands: t1 = left, t2 = right -> a0
        if op == "+":
            self.emit("    add  a0, t1, t2")
        elif op == "-":
            self.emit("    sub  a0, t1, t2")
        elif op == "*":
            self.emit("    mul  a0, t1, t2")
        elif op in ("/", "%"):
            self.emit("    div  t3, t1, t2")
            self.emit("    rem  t4, t1, t2")
            lab = self.label()
            self.emit(f"    beqz t4, {lab}")
            self.emit("    xor  t5, t1, t2")
            self.emit(f"    bgez t5, {lab}")
            if op == "/":
                self.emit("    addi t3, t3, -1")   # floor division fixup
                self.emit(f"{lab}:")
                self.emit("    mv   a0, t3")
            else:
                self.emit("    add  t4, t4, t2")   # floor modulo fixup
                self.emit(f"{lab}:")
                self.emit("    mv   a0, t4")
        elif op == "==":
            self.emit("    sub  a0, t1, t2")
            self.emit("    snez a0, a0")
        elif op == "!=":
            self.emit("    sub  a0, t1, t2")
            self.emit("    seqz a0, a0")
        elif op == "<":
            self.emit("    slt  a0, t1, t2")
            self.emit("    xori a0, a0, 1")
        elif op == "<=":
            self.emit("    slt  a0, t2, t1")       # 1 iff right < left
        elif op == ">":
            self.emit("    slt  a0, t2, t1")
            self.emit("    xori a0, a0, 1")
        elif op == ">=":
            self.emit("    slt  a0, t1, t2")       # 1 iff left < right
        else:
            raise ValueError(f"bad op {op}")

    # -- statement emission ---------------------------------------------------
    def stmt(self, s):
        tag = s[0]
        if tag in ("let", "assign"):
            self.expr(s[2])
            self.emit(f"    sd   a0, {self.slot_off(s[1])}(sp)")
        elif tag == "arr_set":
            self.expr(s[2])                        # index first (interp order)
            off = self.temp_push()
            self.emit(f"    sd   a0, {off}(sp)")
            self.expr(s[3])
            self.emit("    mv   t2, a0")           # value
            self.emit(f"    ld   t1, {self.temp_pop()}(sp)")  # index
            self.emit(f"    ld   t3, {self.slot_off(s[1])}(sp)")
            self.emit("    slli t1, t1, 3")
            self.emit("    addi t1, t1, -8")
            self.emit("    add  t1, t3, t1")
            self.emit("    sd   t2, 0(t1)")
        elif tag == "if":
            lelse, lend = self.label(), self.label()
            self.expr(s[1])
            self.emit(f"    bnez a0, {lelse}")     # body runs when cond == 0
            for st in s[2]:
                self.stmt(st)
            self.emit(f"    j    {lend}")
            self.emit(f"{lelse}:")
            for st in s[3]:
                self.stmt(st)
            self.emit(f"{lend}:")
        elif tag == "while":
            ltop, lend = self.label(), self.label()
            self.emit(f"{ltop}:")
            self.expr(s[1])
            self.emit(f"    bnez a0, {lend}")
            for st in s[2]:
                self.stmt(st)
            self.emit(f"    j    {ltop}")
            self.emit(f"{lend}:")
        elif tag == "return":
            self.expr(s[1])
            self.emit(f"    j    .L{self.name}_ret")
        else:
            raise ValueError(f"bad stmt {s}")

    def compile(self):
        out = [f"vf_{self.name}:", f"    addi sp, sp, -{self.frame}",
               f"    sd   ra, {self.frame - 8}(sp)"]
        for i in range(len(self.params)):
            out.append(f"    sd   a{i}, {self.slot_off(self.params[i])}(sp)")
        for s in self.body:
            self.stmt(s)
        if self.td_max * 8 > self.TEMP_BYTES:
            raise ValueError(f"{self.name}: temp region overflow ({self.td_max} slots)")
        self.emit("    li   a0, 0")                # fall-off-the-end returns 0
        self.emit(f".L{self.name}_ret:")
        self.emit(f"    ld   ra, {self.frame - 8}(sp)")
        self.emit(f"    addi sp, sp, {self.frame}")
        self.emit("    ret")
        out += self.lines
        out.append("")
        return out


def compile_asm(funcs, task_name):
    lines = [f"# Reference solution for {task_name} (generated by scripts/reference_solutions.py)",
             ".text", ""]
    for name, (params, body) in funcs.items():
        lines += FunctionCompiler(name, params, body).compile()
    n = len(funcs["solve"][0])
    if n > 7:
        raise ValueError("solve has more than 7 params")
    # Vex-ABI entry: stage a7..a1 into t0..t6, then a0..a6 = t0..t6.
    # Staging avoids the a1->a6 self-clobber when solve has 7 params.
    lines += [
        "# Vex-ABI entry: k-th arg in a(8-k), result in a1",
        "    .globl solve",
        "solve:",
        "    addi sp, sp, -16",
        "    sd   ra, 8(sp)",
    ]
    for i in range(n):
        lines.append(f"    mv   t{i}, a{7 - i}")
    for i in range(n):
        lines.append(f"    mv   a{i}, t{i}")
    lines += [
        "    call vf_solve",
        "    mv   a1, a0",
        "    ld   ra, 8(sp)",
        "    addi sp, sp, 16",
        "    ret",
        "",
        '.section .note.GNU-stack,"",@progbits',
        "",
    ]
    return "\n".join(lines)


# ------------------------- Python codegen -------------------------

PY_PREAMBLE = """\
def _vex_w(x):
    x &= 0xFFFFFFFFFFFFFFFF
    return x - 0x10000000000000000 if x >= 0x8000000000000000 else x
"""


def py_expr(e):
    tag = e[0]
    if tag == "num":
        return f"_vex_w({e[1]})"
    if tag == "var":
        return e[1]
    if tag == "neg":
        return f"_vex_w(-{py_expr(e[1])})"
    if tag == "arr_get":
        return f"{e[1]}[_vex_w({py_expr(e[2])})-1]"
    if tag == "call":
        return f"{e[1]}({', '.join(py_expr(a) for a in e[2])})"
    if tag == "binop":
        _, op, l, r = e
        L, R = py_expr(l), py_expr(r)
        if op in ("+", "-", "*"):
            return f"_vex_w({L} {op} {R})"
        if op == "/":
            return f"_vex_w({L} // {R})"
        if op == "%":
            return f"_vex_w({L} % {R})"
        return f"(0 if {L} {op} {R} else 1)"
    raise ValueError(e)


def py_stmt(s, ind):
    p = "    " * ind
    tag = s[0]
    if tag in ("let", "assign"):
        return [f"{p}{s[1]} = {py_expr(s[2])}"]
    if tag == "arr_set":
        return [f"{p}{s[1]}[_vex_w({py_expr(s[2])})-1] = {py_expr(s[3])}"]
    if tag == "if":
        lines = [f"{p}if {py_expr(s[1])} == 0:"]
        lines += sum((py_stmt(x, ind + 1) for x in s[2]), []) or [f"{p}    pass"]
        if s[3]:
            lines.append(f"{p}else:")
            lines += sum((py_stmt(x, ind + 1) for x in s[3]), [])
        return lines
    if tag == "while":
        lines = [f"{p}while {py_expr(s[1])} == 0:"]
        lines += sum((py_stmt(x, ind + 1) for x in s[2]), []) or [f"{p}    pass"]
        return lines
    if tag == "return":
        return [f"{p}return {py_expr(s[1])}"]
    raise ValueError(s)


def compile_py(funcs):
    out = [PY_PREAMBLE, ""]
    for name, (params, body) in funcs.items():
        out.append(f"def {name}({', '.join(params)}):")
        for s in body:
            out += py_stmt(s, 1)
        out += ["    return 0", ""]
    return "\n".join(out)


# ------------------------- driver -------------------------


def grade_one(task_name, kind, file_path, image):
    started = time.monotonic()
    cmd = ["docker", "run", "--rm", "--network", "none",
           "-v", f"{REPO_ROOT}:/app:ro", image,
           "python3", "grade.py", "--task", f"tasks/{task_name}.json",
           f"--{kind}", str(file_path)]
    try:
        proc = subprocess.run(cmd, cwd=REPO_ROOT, capture_output=True, text=True, timeout=180)
        wall = time.monotonic() - started
        try:
            verdict = json.loads(proc.stdout.strip().splitlines()[-1])
        except (json.JSONDecodeError, IndexError):
            verdict = {"status": "GRADER_ERROR", "error": (proc.stderr or proc.stdout)[-500:]}
    except (subprocess.TimeoutExpired, OSError) as exc:
        verdict = {"status": "GRADER_ERROR", "error": str(exc)}
        wall = time.monotonic() - started
    return verdict, wall


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tasks", nargs="*",
                        help="task names or JSON paths (default: the whole suite)")
    parser.add_argument("--out", default="bench_outputs/reference",
                        help="output dir for generated files (relative to repo root)")
    parser.add_argument("--grade", action="store_true", help="grade every generated file in docker")
    parser.add_argument("--image", default="vex-eval")
    parser.add_argument("--jobs", type=int, default=8)
    args = parser.parse_args()

    if args.tasks:
        names = [Path(t).stem for t in args.tasks]
        task_paths = [REPO_ROOT / "tasks" / f"{n}.json" for n in names]
    else:
        task_paths = score.suite_task_paths()
        names = [p.stem for p in task_paths]

    out_dir = REPO_ROOT / args.out
    asm_dir = out_dir / "asm"
    py_dir = out_dir / "py"
    asm_dir.mkdir(parents=True, exist_ok=True)
    py_dir.mkdir(parents=True, exist_ok=True)

    for name, path in zip(names, task_paths):
        task = json.loads(path.read_text(encoding="utf-8"))
        funcs = Parser(tokenize(task["vex_code"])).parse_program()
        (asm_dir / f"{name}.s").write_text(compile_asm(funcs, name), encoding="utf-8")
        (py_dir / f"{name}.py").write_text(compile_py(funcs), encoding="utf-8")
    try:
        shown = out_dir.relative_to(REPO_ROOT)
    except ValueError:
        shown = out_dir
    print(f"Wrote {len(names)} tasks to {shown}/{{asm,py}}")

    if not args.grade:
        return

    jobs = []
    for name in names:
        jobs.append((name, "asm", Path(args.out) / "asm" / f"{name}.s"))
        jobs.append((name, "python", Path(args.out) / "py" / f"{name}.py"))

    results = {}
    with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
        futures = [pool.submit(grade_one, n, k, f, args.image) for n, k, f in jobs]
        for (name, kind, _), fut in zip(jobs, futures):
            results[(name, kind)] = fut.result()

    width = max(len(n) for n in names)
    print(f"{'task':<{width}}  {'asm':<28} {'insn':>8} {'s':>6}  {'python':<22} {'s':>6}")
    ok = True
    for name in names:
        va, wa = results[(name, "asm")]
        vp, wp = results[(name, "python")]
        ins = va.get("instructions")
        ins = str(ins) if ins is not None else "-"
        a_txt = f"{va['status']} {va.get('passed', 0)}/{va.get('total', 0)}"
        p_txt = f"{vp['status']} {vp.get('passed', 0)}/{vp.get('total', 0)}"
        print(f"{name:<{width}}  {a_txt:<28} {ins:>8} {wa:>6.2f}  {p_txt:<22} {wp:>6.2f}")
        if va["status"] != "PASS" or vp["status"] != "PASS":
            ok = False
            for v, k in ((va, "asm"), (vp, "python")):
                if v["status"] != "PASS":
                    print(f"  FAIL {name} {k}: {v.get('error', '')[:200]}", file=sys.stderr)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
