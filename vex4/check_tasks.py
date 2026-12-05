"""Check every Vex 4 task: it regenerates from its seed, the stored answers match the reference
interpreter, and switching off any single rule changes at least three of the six answers."""
import json
from pathlib import Path
import sys

from gen import NEED, evaluate, source

failed = False
for path in sorted((Path(__file__).resolve().parent / "tasks").glob("*.json")):
    task = json.loads(path.read_text(encoding="utf-8"))
    problems = []
    if source(task["seed"], task["target"], task["var_div"]) != task["vex_code"]:
        problems.append("does not regenerate from its seed")
    found = evaluate(task["vex_code"], task["seed"])
    if not found:
        problems.append("rejected by the reference interpreter")
    else:
        tests, expected, differs = found
        if tests != task["test_cases"] or expected != task["expected"]:
            problems.append("stored test cases or answers differ from the reference interpreter")
        problems += [f"rule {rule} changes only {differs[rule]} answers" for rule in NEED if differs[rule] < 3]
    failed = failed or bool(problems)
    print(f"{task['name']}: {task['lines']} lines, {task['vex_code'].count('par {')} par blocks -",
          "; ".join(problems) or "ok")
print("FAILED" if failed else "ALL CHECKS PASSED")
sys.exit(failed)
