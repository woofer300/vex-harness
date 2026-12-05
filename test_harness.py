import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


REPO_ROOT = Path(__file__).resolve().parent


class HarnessSmokeTests(unittest.TestCase):
    def grade_assembly(self, instructions):
        with TemporaryDirectory() as directory:
            asm_path = Path(directory) / "model_output.s"
            asm_path.write_text(
                f".text\n.globl solve\nsolve:\n    {instructions}\n    ret\n",
                encoding="utf-8",
            )
            completed = subprocess.run(
                [
                    sys.executable,
                    str(REPO_ROOT / "grade.py"),
                    "--task", str(REPO_ROOT / "tasks" / "smoke.json"),
                    "--asm", str(asm_path),
                ],
                check=True,
                capture_output=True,
                text=True,
                timeout=20,
            )
        return json.loads(completed.stdout)

    def test_valid_assembly(self):
        result = self.grade_assembly("sub a0, a0, a1")
        self.assertEqual(result["status"], "PASS", result)
        self.assertEqual(result["passed"], 3, result)
        self.assertEqual(result["total"], 3, result)

    def test_broken_assembly(self):
        result = self.grade_assembly("invalid_instruction a0")
        self.assertEqual(result["status"], "ASSEMBLE_ERROR", result)
        self.assertEqual(result["passed"], 0, result)

    def test_wrong_logic(self):
        result = self.grade_assembly("add a0, a0, a1")
        self.assertEqual(result["status"], "WRONG_ANSWER", result)
        self.assertEqual(result["passed"], 1, result)


if __name__ == "__main__":
    unittest.main()
