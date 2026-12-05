import argparse
from copy import deepcopy
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory

from vex import run_vex

RISCV_FENCE_TAGS = r"asm|riscv|assembly|s"
VEX_ABI_POISON = -559038737  # 0xDEADBEEF as a sign-extended 32-bit immediate
PYTHON_FENCE_TAGS = r"python3?|py"
TRACE_PC = re.compile(r"^Trace \d+: \S+ \[[0-9a-f]+/([0-9a-f]+)/")

PYTHON_DRIVER = """\
import json
import sys

with open("cases.json", encoding="utf-8") as handle:
    cases = json.load(handle)
with open("solution.py", encoding="utf-8") as handle:
    code = compile(handle.read(), "solution.py", "exec")
out, sys.stdout = sys.stdout, sys.stderr
namespace = {"__name__": "solution"}
exec(code, namespace)
if not callable(namespace.get("solve")):
    sys.exit("solution.py does not define a callable solve")
solve = namespace["solve"]
for case in cases:
    out.write(f"{solve(*case)}\\n")
    out.flush()
"""


class Verdict(Exception):
    def __init__(self, status, total, passed=0, error=""):
        super().__init__(error)
        self.result = result(status, total, passed, error)


def int64_literal(value):
    if type(value) is not int or not -(1 << 63) <= value < (1 << 63):
        raise ValueError(f"Expected a signed 64-bit integer, got {value!r}")
    if value == -(1 << 63):
        return "INT64_MIN"
    if value < 0:
        return f"(-INT64_C({-value}))"
    return f"INT64_C({value})"


def make_driver(signature, test_cases, abi_check=True):
    types = {"int": "int64_t", "arr": "int64_t *"}
    if not isinstance(signature, list):
        raise ValueError("signature must be a list of argument types")
    parameters = ", ".join(types[kind] for kind in signature) or "void"
    lines = [
        "#include <inttypes.h>",
        "#include <stdio.h>",
        "",
        f"extern int64_t vex_trampoline({parameters});",
        *(["extern int64_t vex_clobbered;"] if abi_check else []),
        "",
        "int main(void) {",
    ]
    for case in test_cases:
        if not isinstance(case, list) or len(case) != len(signature):
            raise ValueError(f"Test case arguments do not match the signature: {case!r}")
        lines.append("    {")
        arguments = []
        for index, (kind, value) in enumerate(zip(signature, case)):
            if kind == "arr":
                if not isinstance(value, list):
                    raise ValueError(f"Expected an array argument, got {value!r}")
                contents = ", ".join(map(int64_literal, value)) or "0"
                name = f"arg_{index}"
                lines.append(f"        static int64_t {name}[] = {{{contents}}};")
                arguments.append(name)
            else:
                arguments.append(int64_literal(value))
        call = f"vex_trampoline({', '.join(arguments)})"
        lines.append(f"        int64_t result = {call};")
        if abi_check:
            lines.append("        if (vex_clobbered == 100) {")
            lines.append('            fprintf(stderr, "ABI_VIOLATION sp\\n");')
            lines.append("            return 64;")
            lines.append("        }")
            lines.append("        if (vex_clobbered) {")
            lines.append('            fprintf(stderr, "ABI_VIOLATION s%" PRId64 "\\n", vex_clobbered - 1);')
            lines.append("            return 64;")
            lines.append("        }")
        lines.append('        printf("%" PRId64 "\\n", result);')
        lines.append("        fflush(stdout);")
        lines.append("    }")
    lines.extend(["    return 0;", "}", ""])
    return "\n".join(lines)


MARKER_BASE = 0x5EED5EED00000000


def make_trampoline(arg_count, abi="vex"):
    """Adapt the C call to the convention solve uses (Vex-ABI: args in a7..a(8-N), result in a1;
    abi="standard": standard LP64, used for diagnosis) and verify solve preserved sp and s0-s11.

    Before the call, s0-s11 are loaded with distinct markers and sp is recorded in vex_saved_sp.
    Afterwards vex_clobbered is set to 100 (sp) or i+1 (s_i clobbered) so the driver can report it.
    """
    if abi == "vex" and arg_count > 7:
        raise ValueError("Vex-ABI trampoline supports at most 7 arguments (a0 must stay free for the poison value)")
    saves = [f"    sd s{i}, {8 + 8 * i}(sp)" for i in range(12)]
    lines = [
        ".data",
        ".align 3",
        ".globl vex_clobbered",
        "vex_clobbered: .dword 0",
        "vex_saved_sp: .dword 0",
        ".text",
        ".globl vex_trampoline",
        ".type vex_trampoline, @function",
        "vex_trampoline:",
        "    addi sp, sp, -112",
        "    sd ra, 0(sp)",
        *saves,
        "    la t0, vex_saved_sp",
        "    sd sp, 0(t0)",
        *[f"    li s{i}, {MARKER_BASE + i}" for i in range(12)],
    ]
    if abi == "standard":
        pass  # arguments are already in a0..a(N-1); result comes back in a0
    else:
        lines += [f"    mv t{i}, a{i}" for i in range(arg_count)]
        lines += [f"    mv a{7 - i}, t{i}" for i in range(arg_count)]
        lines.append(f"    li a0, {VEX_ABI_POISON}")
        lines += [f"    mv a{reg}, a0" for reg in range(1, 8 - arg_count)]
    lines += [
        "    call solve",
        "    la t0, vex_saved_sp",
        "    ld t0, 0(t0)",
        "    la t1, vex_clobbered",
        "    beq sp, t0, 1f",
        "    li t2, 100",
        "    sd t2, 0(t1)",
        "    j 2f",
        "1:",
    ]
    for i in range(12):
        lines += [
            f"    li t0, {MARKER_BASE + i}",
            f"    beq s{i}, t0, 3f",
            "    ld t2, 0(t1)",
            "    bnez t2, 3f",
            f"    li t2, {i + 1}",
            "    sd t2, 0(t1)",
            "3:",
        ]
    lines += [
        "2:",
        "    la t0, vex_saved_sp",
        "    ld t0, 0(t0)",
        "    ld ra, 0(t0)",
        *[f"    ld s{i}, {8 + 8 * i}(t0)" for i in range(12)],
    ]
    if abi == "vex":
        lines.append("    mv a0, a1")
    lines += [
        "    addi sp, t0, 112",
        "    ret",
        ".size vex_trampoline, .-vex_trampoline",
        '.section .note.GNU-stack,"",@progbits',
        "",
    ]
    return "\n".join(lines)


def strip_fences(source, tags=RISCV_FENCE_TAGS):
    lines = source.strip().splitlines()
    if (
        len(lines) >= 2
        and re.fullmatch(rf"```[ \t]*(?:{tags})?[ \t]*", lines[0].strip(), re.IGNORECASE)
        and lines[-1].strip() == "```"
    ):
        return "\n".join(lines[1:-1]) + "\n"
    return source


def run_command(command, directory, timeout):
    return subprocess.run(
        command,
        cwd=directory,
        capture_output=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )


def result(status, total, passed=0, error="", outputs=None):
    return {"status": status, "passed": passed, "total": total, "error": error, "outputs": outputs}


def count_passed(expected, actual):
    return sum(line == str(value) for value, line in zip(expected, actual))


def prepare_riscv(source, driver, trampoline, workdir, total):
    (workdir / "driver.c").write_text(driver, encoding="utf-8")
    (workdir / "trampoline.s").write_text(trampoline, encoding="utf-8")
    (workdir / "solution.s").write_text(strip_fences(source, RISCV_FENCE_TAGS), encoding="utf-8")
    # The model's code is assembled to its own object so the link map shows where it was placed
    # (count_instructions uses that to count only instructions executed inside the model's code).
    for command in (
        ["riscv64-linux-gnu-gcc", "-c", "solution.s", "-o", "solution.o"],
        ["riscv64-linux-gnu-gcc", "-static", "-O0", "driver.c", "trampoline.s", "solution.o", "-o", "prog",
         "-Wl,-Map=prog.map"],
    ):
        try:
            compile_result = run_command(command, workdir, timeout=10)
        except subprocess.TimeoutExpired:
            raise Verdict("TIMEOUT", total, error="Compilation exceeded 10 seconds")
        except OSError as exc:
            raise Verdict("ASSEMBLE_ERROR", total, error=str(exc))
        if compile_result.returncode != 0:
            error = compile_result.stderr.strip() or f"GCC exited with status {compile_result.returncode}"
            raise Verdict("ASSEMBLE_ERROR", total, error=error)
    return ["qemu-riscv64", "./prog"]


def count_instructions(workdir, timeout=20):
    """Instructions executed inside the model's code, summed over all test cases (None if it cannot be measured).

    Re-runs the program under single-step QEMU with an execution trace and counts the trace entries whose
    program counter falls inside solution.o. Only called for passing solutions, so the run is known to terminate.
    """
    try:
        ranges = [(int(start, 16), int(start, 16) + int(size, 16)) for start, size in re.findall(
            r"0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+solution\.o\b", (workdir / "prog.map").read_text(encoding="utf-8"))]
        run_result = run_command(
            ["qemu-riscv64", "-singlestep", "-d", "exec,nochain", "-D", "trace.log", "./prog"], workdir, timeout)
        if run_result.returncode != 0 or not ranges:
            return None
        count = 0
        with open(workdir / "trace.log", encoding="utf-8", errors="replace") as trace:
            for line in trace:
                match = TRACE_PC.search(line)
                if match:
                    pc = int(match.group(1), 16)
                    count += any(start <= pc < end for start, end in ranges)
        return count or None
    except (OSError, subprocess.TimeoutExpired, ValueError):
        return None


def prepare_python(source, test_cases, workdir, total):
    code = strip_fences(source, PYTHON_FENCE_TAGS)
    try:
        compile(code, "solution.py", "exec")
    except (SyntaxError, ValueError, RecursionError, MemoryError) as exc:
        raise Verdict("SYNTAX_ERROR", total, error=f"{type(exc).__name__}: {exc}")
    (workdir / "solution.py").write_text(code, encoding="utf-8")
    (workdir / "cases.json").write_text(json.dumps(test_cases), encoding="utf-8")
    (workdir / "driver.py").write_text(PYTHON_DRIVER, encoding="utf-8")
    return [sys.executable, "-I", "driver.py"]


ABI_VIOLATION = re.compile(r"ABI_VIOLATION (\w+)")


def abi_violation(stderr):
    """The register named by the driver's ABI_VIOLATION marker, or None."""
    match = ABI_VIOLATION.search(stderr or "")
    return match.group(1) if match else None


def execute(command, workdir, expected, timeout=2):
    total = len(expected)
    try:
        run_result = run_command(command, workdir, timeout=timeout)
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout or b""
        if isinstance(output, bytes):
            output = output.decode("utf-8", errors="replace")
        lines = output.splitlines()[:total]
        return result("TIMEOUT", total, count_passed(expected, lines), f"Execution exceeded {timeout} seconds", lines)
    except OSError as exc:
        return result("RUNTIME_CRASH", total, error=str(exc))

    actual = run_result.stdout.splitlines()
    passed = count_passed(expected, actual)
    outputs = actual[:total]
    if run_result.returncode != 0:
        error = run_result.stderr.strip()[-2000:] or f"Process exited with status {run_result.returncode}"
        violation = abi_violation(run_result.stderr)
        if violation:
            return result("ABI_VIOLATION", total, passed,
                          f"Test case {len(actual) + 1}: solve did not preserve {violation}", outputs)
        return result("RUNTIME_CRASH", total, passed, error, outputs)
    if len(actual) != total:
        return result("WRONG_ANSWER", total, passed, f"Expected {total} output lines, got {len(actual)}", outputs)
    for index, (value, line) in enumerate(zip(expected, actual), start=1):
        if line != str(value):
            return result("WRONG_ANSWER", total, passed, f"Test case {index}: expected {value}, got {line!r}", outputs)
    return result("PASS", total, passed, outputs=outputs)


def grade(task_path, code_path, lang="riscv", abi="vex"):
    total = 0
    try:
        task = json.loads(task_path.read_text(encoding="utf-8"))
        test_cases = task["test_cases"]
        if not isinstance(test_cases, list):
            raise ValueError("test_cases must be a list of argument lists")
        total = len(test_cases)
        driver = make_driver(task["signature"], test_cases)
        trampoline = make_trampoline(len(task["signature"]), abi) if lang == "riscv" else None
        expected = [run_vex(task["vex_code"], args=deepcopy(case)) for case in test_cases]
    except Exception as exc:
        return result("RUNTIME_CRASH", total, error=f"Task setup failed: {exc}")

    with TemporaryDirectory(prefix="vex-grade-") as directory:
        workdir = Path(directory)
        try:
            try:
                source = code_path.read_text(encoding="utf-8")
            except (OSError, UnicodeError) as exc:
                raise Verdict("SYNTAX_ERROR" if lang == "python" else "ASSEMBLE_ERROR", total, error=str(exc))
            if lang == "python":
                command = prepare_python(source, test_cases, workdir, total)
            else:
                command = prepare_riscv(source, driver, trampoline, workdir, total)
        except Verdict as verdict:
            return verdict.result
        verdict = execute(command, workdir, expected)
        if lang == "riscv" and verdict["status"] == "PASS":
            verdict["instructions"] = count_instructions(workdir)
        return verdict


def main():
    parser = argparse.ArgumentParser(description="Grade an RV64 assembly or Python implementation of a Vex task.")
    parser.add_argument("--task", required=True, type=Path)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--asm", type=Path, help="RV64IM assembly file to grade")
    source.add_argument("--python", type=Path, help="Python 3 translation (defining solve) to grade")
    parser.add_argument("--abi", choices=["vex", "standard"], default="vex",
                        help="calling convention the RISC-V trampoline uses for solve (default: vex)")
    parser.add_argument("--diagnose", action="store_true",
                        help="attach a diagnosis of why the solution failed (see diagnose.py)")
    args = parser.parse_args()
    code_path, lang = (args.python, "python") if args.python else (args.asm, "riscv")
    verdict = grade(args.task, code_path, lang, args.abi)
    if args.diagnose:
        from diagnose import diagnose  # imported lazily: Harbor tasks ship only grade.py and vex.py

        lp64 = None
        if lang == "riscv" and args.abi == "vex":
            lp64 = lambda: grade(args.task, code_path, lang, "standard")
        try:
            task = json.loads(args.task.read_text(encoding="utf-8"))
            verdict["diagnosis"] = diagnose(task, verdict, lang, standard_abi=lp64, poison=VEX_ABI_POISON)
        except Exception as exc:
            verdict["diagnosis"] = {"category": "diagnosis_failed", "detail": f"{type(exc).__name__}: {exc}"}
    print(json.dumps(verdict))


if __name__ == "__main__":
    main()
