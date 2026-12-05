import argparse
from copy import deepcopy
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from vex import run_vex


def int64_literal(value):
    if type(value) is not int or not -(1 << 63) <= value < (1 << 63):
        raise ValueError(f"Expected a signed 64-bit integer, got {value!r}")
    if value == -(1 << 63):
        return "INT64_MIN"
    if value < 0:
        return f"(-INT64_C({-value}))"
    return f"INT64_C({value})"


def make_driver(signature, test_cases):
    types = {"int": "int64_t", "arr": "int64_t *"}
    if not isinstance(signature, list):
        raise ValueError("signature must be a list of argument types")
    parameters = ", ".join(types[kind] for kind in signature) or "void"
    lines = [
        "#include <inttypes.h>",
        "#include <stdio.h>",
        "",
        f"extern int64_t solve({parameters});",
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
        call = f"solve({', '.join(arguments)})"
        lines.append(f'        printf("%" PRId64 "\\n", {call});')
        lines.append("        fflush(stdout);")
        lines.append("    }")
    lines.extend(["    return 0;", "}", ""])
    return "\n".join(lines)


def strip_fences(source):
    lines = source.strip().splitlines()
    if (
        len(lines) >= 2
        and re.fullmatch(r"```[ \t]*(?:asm|riscv)?[ \t]*", lines[0], re.IGNORECASE)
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


def result(status, total, passed=0, error=""):
    return {"status": status, "passed": passed, "total": total, "error": error}


def count_passed(expected, actual):
    return sum(line == str(value) for value, line in zip(expected, actual))


def grade(task_path, asm_path):
    total = 0
    try:
        task = json.loads(task_path.read_text(encoding="utf-8"))
        test_cases = task["test_cases"]
        if not isinstance(test_cases, list):
            raise ValueError("test_cases must be a list of argument lists")
        total = len(test_cases)
        driver = make_driver(task["signature"], test_cases)
        expected = [run_vex(task["vex_code"], args=deepcopy(case)) for case in test_cases]
    except Exception as exc:
        return result("RUNTIME_CRASH", total, error=f"Task setup failed: {exc}")

    with TemporaryDirectory(prefix="vex-grade-") as directory:
        workdir = Path(directory)
        try:
            source = asm_path.read_text(encoding="utf-8")
            (workdir / "driver.c").write_text(driver, encoding="utf-8")
            (workdir / "clean_model.s").write_text(strip_fences(source), encoding="utf-8")
            compile_result = run_command(
                ["riscv64-linux-gnu-gcc", "-static", "-O0", "driver.c", "clean_model.s", "-o", "prog"],
                workdir,
                timeout=10,
            )
        except subprocess.TimeoutExpired:
            return result("TIMEOUT", total, error="Compilation exceeded 10 seconds")
        except (OSError, UnicodeError) as exc:
            return result("ASSEMBLE_ERROR", total, error=str(exc))
        if compile_result.returncode != 0:
            error = compile_result.stderr.strip() or f"GCC exited with status {compile_result.returncode}"
            return result("ASSEMBLE_ERROR", total, error=error)

        try:
            run_result = run_command(["qemu-riscv64", "./prog"], workdir, timeout=2)
        except subprocess.TimeoutExpired as exc:
            output = (exc.stdout or b"").decode("utf-8", errors="replace")
            passed = count_passed(expected, output.splitlines())
            return result("TIMEOUT", total, passed, "Execution exceeded 2 seconds")
        except OSError as exc:
            return result("RUNTIME_CRASH", total, error=str(exc))

    actual = run_result.stdout.splitlines()
    passed = count_passed(expected, actual)
    if run_result.returncode != 0:
        error = run_result.stderr.strip() or f"QEMU exited with status {run_result.returncode}"
        return result("RUNTIME_CRASH", total, passed, error)
    if len(actual) != total:
        return result("WRONG_ANSWER", total, passed, f"Expected {total} output lines, got {len(actual)}")
    for index, (value, line) in enumerate(zip(expected, actual), start=1):
        if line != str(value):
            return result("WRONG_ANSWER", total, passed, f"Test case {index}: expected {value}, got {line!r}")
    return result("PASS", total, passed)


def main():
    parser = argparse.ArgumentParser(description="Grade an RV64 assembly implementation of a Vex task.")
    parser.add_argument("--task", required=True, type=Path)
    parser.add_argument("--asm", required=True, type=Path)
    args = parser.parse_args()
    print(json.dumps(grade(args.task, args.asm)))


if __name__ == "__main__":
    main()
