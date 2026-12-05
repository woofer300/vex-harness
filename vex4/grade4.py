"""Grade a Vex 4 answer with the real cross-compiler and emulator.

  python3 vex4/grade4.py vex4/tasks/par_112.json answer.s

Reuses the C driver from ../grade.py and calls `solve` with the standard LP64 convention.
On failure it also reports how many outputs match each single-rule misreading.
"""
import copy
import json
from pathlib import Path
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from grade import make_driver, strip_fences  # noqa: E402

from vex4 import RULES, Reject, run  # noqa: E402


def grade(task_path, asm_path):
    task = json.loads(Path(task_path).read_text(encoding="utf-8"))
    total = len(task["test_cases"])
    expected = task["expected"]
    if not Path(asm_path).exists():
        return {"status": "MISSING", "passed": 0, "total": total}
    with tempfile.TemporaryDirectory() as workdir:
        workdir = Path(workdir)
        driver = make_driver(task["signature"], task["test_cases"]).replace("vex_trampoline", "solve")
        (workdir / "driver.c").write_text(driver)
        (workdir / "m.s").write_text(strip_fences(Path(asm_path).read_text(encoding="utf-8")))
        build = subprocess.run(["riscv64-linux-gnu-gcc", "-static", "-O0", "driver.c", "m.s", "-o", "prog"],
                               cwd=workdir, capture_output=True, text=True, timeout=30)
        if build.returncode != 0:
            return {"status": "ASSEMBLE_ERROR", "passed": 0, "total": total, "error": build.stderr.strip()[:300]}
        try:
            ran = subprocess.run(["qemu-riscv64", "./prog"], cwd=workdir, capture_output=True, text=True, timeout=5)
        except subprocess.TimeoutExpired:
            return {"status": "TIMEOUT", "passed": 0, "total": total}
    got = ran.stdout.split()
    passed = sum(str(want) == have for want, have in zip(expected, got))
    out = {"status": "PASS" if passed == total and ran.returncode == 0 else "WRONG_ANSWER",
           "passed": passed, "total": total}
    if ran.returncode != 0:
        out["status"] = "RUNTIME_CRASH"
    if out["status"] != "PASS":
        out["got"] = got
        out["expected"] = expected
        match = {}
        for rule in RULES:
            values = []
            for case in task["test_cases"]:
                try:
                    values.append(str(run(task["vex_code"], copy.deepcopy(case), {rule: False})))
                except Reject:
                    values.append("REJECT")
            match[rule] = sum(value == have for value, have in zip(values, got))
        out["matches_misreading"] = match
    return out


if __name__ == "__main__":
    print(json.dumps(grade(sys.argv[1], sys.argv[2])))
