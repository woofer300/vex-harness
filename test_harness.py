import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


REPO_ROOT = Path(__file__).resolve().parent


def grade_source(source, flag="--asm", suffix=".s", task="smoke.json", extra=()):
    with TemporaryDirectory() as directory:
        path = Path(directory) / f"model_output{suffix}"
        path.write_text(source, encoding="utf-8")
        completed = subprocess.run(
            [
                sys.executable,
                str(REPO_ROOT / "grade.py"),
                "--task", str(REPO_ROOT / "tasks" / task),
                flag, str(path),
                *extra,
            ],
            check=True,
            capture_output=True,
            text=True,
            timeout=20,
        )
    return json.loads(completed.stdout)


class HarnessSmokeTests(unittest.TestCase):
    def grade_assembly(self, instructions):
        return grade_source(f".text\n.globl solve\nsolve:\n    {instructions}\n    ret\n")

    def test_valid_assembly(self):
        result = self.grade_assembly("sub a1, a7, a6")
        self.assertEqual(result["status"], "PASS", result)
        self.assertEqual(result["passed"], 3, result)
        self.assertEqual(result["total"], 3, result)

    def test_broken_assembly(self):
        result = self.grade_assembly("invalid_instruction a0")
        self.assertEqual(result["status"], "ASSEMBLE_ERROR", result)
        self.assertEqual(result["passed"], 0, result)

    def test_instruction_count(self):
        # solve runs 2 instructions per call (sub, ret) and smoke.json has 3 test cases.
        self.assertEqual(self.grade_assembly("sub a1, a7, a6")["instructions"], 6)
        looped = self.grade_assembly("li t0, 100\n1:  addi t0, t0, -1\n    bnez t0, 1b\n    sub a1, a7, a6")
        self.assertEqual(looped["instructions"], 3 * (1 + 200 + 2), looped)
        self.assertNotIn("instructions", self.grade_assembly("add a1, a7, a6"))

    def test_wrong_logic(self):
        result = self.grade_assembly("add a1, a7, a6")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)
        self.assertEqual(result["passed"], 1, result)

    def test_standard_abi_fails(self):
        result = self.grade_assembly("sub a0, a0, a1")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)
        self.assertEqual(result["passed"], 0, result)

    def test_vex_abi_args_but_return_in_a0_fails(self):
        result = self.grade_assembly("sub a0, a7, a6")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)
        self.assertEqual(result["passed"], 0, result)

    def test_standard_abi_args_but_return_in_a1_fails(self):
        result = self.grade_assembly("sub a1, a0, a1")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)
        self.assertEqual(result["passed"], 0, result)

    def test_standard_abi_flag_accepts_lp64(self):
        result = grade_source(".text\n.globl solve\nsolve:\n    sub a0, a0, a1\n    ret\n", extra=("--abi", "standard"))
        self.assertEqual(result["status"], "PASS", result)

    def test_clobbered_s0_is_abi_violation(self):
        result = self.grade_assembly("sub a1, a7, a6\n    li s0, 0")
        self.assertEqual(result["status"], "ABI_VIOLATION", result)
        self.assertEqual(result["passed"], 0, result)
        self.assertIn("s0", result["error"], result)

    def test_saved_and_restored_s0_passes(self):
        result = self.grade_assembly(
            "addi sp, sp, -16\n"
            "    sd s0, 8(sp)\n"
            "    li s0, 1\n"
            "    sub a1, a7, a6\n"
            "    ld s0, 8(sp)\n"
            "    addi sp, sp, 16")
        self.assertEqual(result["status"], "PASS", result)

    def test_unbalanced_sp_is_abi_violation(self):
        result = self.grade_assembly("sub a1, a7, a6\n    addi sp, sp, -16")
        self.assertEqual(result["status"], "ABI_VIOLATION", result)
        self.assertIn("sp", result["error"], result)

    def test_fenced_assembly(self):
        body = ".text\n.globl solve\nsolve:\n    sub a1, a7, a6\n    ret\n"
        for tag in ("", "asm", "riscv", "assembly", "s", "ASSEMBLY", "asm  "):
            with self.subTest(tag=tag):
                result = grade_source(f"\n  \n```{tag}\n{body}  ```  \n\n")
                self.assertEqual(result["status"], "PASS", result)

    def test_unknown_fence_tag_is_not_stripped(self):
        body = ".text\n.globl solve\nsolve:\n    sub a1, a7, a6\n    ret\n"
        result = grade_source(f"```python\n{body}```\n")
        self.assertEqual(result["status"], "ASSEMBLE_ERROR", result)


class PythonModeTests(unittest.TestCase):
    def grade_python(self, source):
        return grade_source(source, flag="--python", suffix=".py")

    def test_pass(self):
        result = self.grade_python("def solve(a, b):\n    return a - b\n")
        self.assertEqual(result, {"status": "PASS", "passed": 3, "total": 3, "error": "",
                                  "outputs": ["5", "-12", "4294967296"]})

    def test_fenced_python_with_stray_print(self):
        result = self.grade_python("```python\ndef solve(a, b):\n    print('debug')\n    return a - b\n```\n")
        self.assertEqual(result["status"], "PASS", result)

    def test_wrong_answer(self):
        result = self.grade_python("def solve(a, b):\n    return a + b\n")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)
        self.assertEqual(result["passed"], 1, result)

    def test_syntax_error(self):
        result = self.grade_python("def solve(a, b)\n    return a - b\n")
        self.assertEqual(result["status"], "SYNTAX_ERROR", result)
        self.assertEqual(result["passed"], 0, result)

    def test_runtime_crash(self):
        result = self.grade_python("def solve(a, b):\n    if a < 0:\n        raise ValueError('boom')\n    return a - b\n")
        self.assertEqual(result["status"], "RUNTIME_CRASH", result)
        self.assertEqual(result["passed"], 1, result)
        self.assertIn("boom", result["error"])

    def test_missing_solve(self):
        result = self.grade_python("def compute(a, b):\n    return a - b\n")
        self.assertEqual(result["status"], "RUNTIME_CRASH", result)

    def test_timeout(self):
        result = self.grade_python("def solve(a, b):\n    while True:\n        pass\n")
        self.assertEqual(result["status"], "TIMEOUT", result)


EASY_1_CORRECT = """def solve(a, b, c):
    q = a // b
    r = a % b
    t = q * (2 + (r - c))
    if r == 0:
        t = t - b * 2
    else:
        t = t + c // 2
    if t % 3 == 0:
        t = t * 3
    return t + (0 if q < c else 1) * 100
"""

EASY_1_TRUNCATING = """def tdiv(x, y):
    q = abs(x) // abs(y)
    return q if (x < 0) == (y < 0) else -q


def solve(a, b, c):
    q = tdiv(a, b)
    r = a - q * b
    t = q * (2 + (r - c))
    if r == 0:
        t = t - b * 2
    else:
        t = t + tdiv(c, 2)
    if t - tdiv(t, 3) * 3 == 0:
        t = t * 3
    return t + (0 if q < c else 1) * 100
"""


class DiagnosisTests(unittest.TestCase):
    def diagnose_asm(self, instructions):
        source = f".text\n.globl solve\nsolve:\n    {instructions}\n    ret\n"
        return grade_source(source, extra=("--diagnose",))["diagnosis"]

    def diagnose_python(self, source, task="easy_1.json"):
        return grade_source(source, flag="--python", suffix=".py", task=task, extra=("--diagnose",))["diagnosis"]

    def test_pass(self):
        self.assertEqual(self.diagnose_python(EASY_1_CORRECT)["category"], "pass")

    def test_truncating_division_is_attributed(self):
        diagnosis = self.diagnose_python(EASY_1_TRUNCATING)
        self.assertEqual(diagnosis["category"], "semantics", diagnosis)
        self.assertEqual(diagnosis["misreadings"], ["trunc_div"], diagnosis)
        self.assertEqual(diagnosis["reproduced_cases"], diagnosis["failing_cases"], diagnosis)
        self.assertGreaterEqual(len(diagnosis["reproduced_cases"]), 5, diagnosis)

    def test_unrelated_wrong_answer_is_unexplained(self):
        diagnosis = self.diagnose_python("def solve(a, b, c):\n    return 0\n")
        self.assertEqual(diagnosis["category"], "unexplained", diagnosis)

    def test_python_syntax_error(self):
        self.assertEqual(self.diagnose_python("def solve(a, b, c)\n    return 0\n")["category"], "syntax")

    def test_invalid_instruction(self):
        diagnosis = self.diagnose_asm("sge a1, a7, a6")
        self.assertEqual((diagnosis["category"], diagnosis["kind"]), ("assembly", "invalid_instruction"), diagnosis)

    def test_result_in_a0_returns_poison(self):
        diagnosis = self.diagnose_asm("sub a0, a7, a6")
        self.assertEqual((diagnosis["category"], diagnosis["kind"]), ("calling_convention", "poison_returned"), diagnosis)

    def test_standard_lp64_solution_is_detected(self):
        diagnosis = self.diagnose_asm("sub a0, a0, a1\n    mv a1, a0")
        self.assertEqual((diagnosis["category"], diagnosis["kind"]), ("calling_convention", "standard_lp64"), diagnosis)

    def test_clobbered_callee_saved_is_attributed(self):
        diagnosis = self.diagnose_asm("sub a1, a7, a6\n    li s3, 0")
        self.assertEqual((diagnosis["category"], diagnosis["kind"]), ("calling_convention", "callee_saved"), diagnosis)
        self.assertIn("s3", diagnosis["detail"], diagnosis)


def grade_vex4(source, task="par_112.json"):
    with TemporaryDirectory() as directory:
        path = Path(directory) / "answer.s"
        path.write_text(source, encoding="utf-8")
        completed = subprocess.run(
            [sys.executable, str(REPO_ROOT / "vex4" / "grade4.py"),
             str(REPO_ROOT / "vex4" / "tasks" / task), str(path)],
            check=True, capture_output=True, text=True, timeout=30,
        )
    return json.loads(completed.stdout)


class Vex4Tests(unittest.TestCase):
    def test_wrong_answer(self):
        result = grade_vex4(".text\n.globl solve\nsolve:\n    li a0, 0\n    ret\n")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)

    def test_clobbered_s_register_is_abi_violation(self):
        result = grade_vex4(".text\n.globl solve\nsolve:\n    li a0, 0\n    li s2, 7\n    ret\n")
        self.assertEqual(result["status"], "ABI_VIOLATION", result)
        self.assertIn("s2", result["error"], result)

    def test_saved_and_restored_s_register_is_not_a_violation(self):
        result = grade_vex4(
            ".text\n.globl solve\nsolve:\n"
            "    addi sp, sp, -16\n"
            "    sd s2, 8(sp)\n"
            "    li s2, 7\n"
            "    li a0, 0\n"
            "    ld s2, 8(sp)\n"
            "    addi sp, sp, 16\n"
            "    ret\n")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)


if __name__ == "__main__":
    unittest.main()
