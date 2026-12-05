import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


REPO_ROOT = Path(__file__).resolve().parent


def grade_source(source, flag="--asm", suffix=".s"):
    with TemporaryDirectory() as directory:
        path = Path(directory) / f"model_output{suffix}"
        path.write_text(source, encoding="utf-8")
        completed = subprocess.run(
            [
                sys.executable,
                str(REPO_ROOT / "grade.py"),
                "--task", str(REPO_ROOT / "tasks" / "smoke.json"),
                flag, str(path),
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
        self.assertEqual(result, {"status": "PASS", "passed": 3, "total": 3, "error": ""})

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


if __name__ == "__main__":
    unittest.main()
