"""Explain why a graded Vex solution failed.

Categories, checked in this order:
- pass
- assembly / syntax: the code never ran (with the assembler error kind, or the Python SyntaxError).
- calling_convention (RISC-V only): an output is the trampoline's 0xDEADBEEF poison (result not
  written to a1), every output was correct but the program crashed afterwards (clobbered a
  callee-saved register or the stack), or the solution passes more cases when re-run under the
  standard LP64 convention.
- semantics: re-evaluating the Vex program under a combination of standard-C misreadings
  (C precedence, truncating division, non-zero-is-true, 0-indexing) reproduces at least half of the
  failing cases. A crash or timeout counts as reproduced only when the misreading fails the same
  way (e.g. Python IndexError <-> out-of-bounds index, timeout <-> endless loop or recursion).
- unexplained: no misreading reproduces enough failing cases (a codegen or logic bug).
"""
from copy import deepcopy
from itertools import combinations
import re

from misreadings import FLAGS, LABELS, outcome, run_variant
from vex import run_vex

# check_tasks.py keeps every real case under 5,000 steps, so a misreading still running at 10x that is
# treated as nonterminating (the default 200,000 made replays of loop-heavy tasks take over 30 s).
VARIANT_STEP_LIMIT = 50_000

ASSEMBLER_ERROR_KINDS = [
    ("invalid_instruction", r"unrecognized opcode|illegal operands?|unknown register|invalid register"),
    ("undefined_symbol", r"undefined reference"),
    ("duplicate_symbol", r"multiple definition|already defined"),
]
ENDLESS = ("Nontermination", "RecursionError")


def first_error(text):
    lines = [line.strip() for line in (text or "").splitlines() if line.strip()]
    for line in lines:
        if re.search(r"error|undefined reference|multiple definition", line, re.IGNORECASE):
            return line
    return lines[0] if lines else ""


def flag_sets(signature):
    flags = [flag for flag in FLAGS if flag != "zero_index" or "arr" in signature]
    return [combo for size in range(1, len(flags) + 1) for combo in combinations(flags, size)]


def failing_cases(expected, verdict):
    outputs = verdict.get("outputs") or []
    failing = [i for i, line in enumerate(outputs) if line != str(expected[i])]
    if verdict["status"] in ("RUNTIME_CRASH", "TIMEOUT") and len(outputs) < len(expected):
        failing.append(len(outputs))
    return failing


def crash_reproduced(lang, verdict, predicted):
    if not isinstance(predicted, str):
        return False
    kind = predicted.removeprefix("ERR:")
    if verdict["status"] == "TIMEOUT":
        return kind in ENDLESS
    if lang == "python":
        return kind in verdict["error"] or (kind in ENDLESS and "RecursionError" in verdict["error"])
    return kind in ENDLESS


def attribute(task, verdict, lang):
    """Return (best misreading combo, reproduced case indexes, failing case indexes)."""
    cases = task["test_cases"]
    expected = [run_vex(task["vex_code"], args=deepcopy(case)) for case in cases]
    outputs = verdict.get("outputs") or []
    failing = failing_cases(expected, verdict)
    best, best_hits = (), []
    for combo in flag_sets(task["signature"]):
        flags = dict.fromkeys(combo, True)
        hits = []
        for i in failing:
            predicted = outcome(lambda: run_variant(task["vex_code"], deepcopy(cases[i]), step_limit=VARIANT_STEP_LIMIT,
                                                    **flags))
            if i < len(outputs) and outputs[i] == str(predicted):
                hits.append(i)
            elif i == len(outputs) and crash_reproduced(lang, verdict, predicted):
                hits.append(i)
        if len(hits) > len(best_hits):
            best, best_hits = combo, hits
    return best, best_hits, failing


def numbered(indexes):
    return [i + 1 for i in indexes]


def explain(combo, hits, failing):
    return f"{' + '.join(LABELS[flag] for flag in combo)} reproduces {len(hits)}/{len(failing)} failing cases"


def diagnose(task, verdict, lang, standard_abi=None, poison=None):
    status = verdict["status"]
    if status == "PASS":
        return {"category": "pass", "detail": ""}
    if status == "ASSEMBLE_ERROR":
        line = first_error(verdict["error"])
        kind = next((k for k, pattern in ASSEMBLER_ERROR_KINDS if re.search(pattern, line, re.IGNORECASE)), "other")
        return {"category": "assembly", "kind": kind, "detail": line}
    if status == "SYNTAX_ERROR":
        return {"category": "syntax", "detail": first_error(verdict["error"])}
    if status == "ABI_VIOLATION":
        return {"category": "calling_convention", "kind": "callee_saved",
                "detail": verdict["error"]}

    kind = {"RUNTIME_CRASH": "crash", "TIMEOUT": "timeout"}.get(status, "wrong_answer")
    outputs = verdict.get("outputs") or []
    if lang == "riscv":
        if poison is not None and str(poison) in outputs:
            return {"category": "calling_convention", "kind": "poison_returned",
                    "detail": "output is the 0xDEADBEEF poison: result not written to a1 "
                              "(or an argument read from a non-argument register)"}
        if status == "RUNTIME_CRASH" and len(outputs) == verdict["total"] and verdict["passed"] == verdict["total"]:
            return {"category": "calling_convention", "kind": "crash_after_return",
                    "detail": "every output was correct, then the program crashed "
                              "(clobbered a callee-saved register or the stack)"}
        if standard_abi is not None:
            lp64 = standard_abi()
            if lp64["passed"] > verdict["passed"]:
                diagnosis = {"category": "calling_convention", "kind": "standard_lp64",
                             "detail": f"used the standard LP64 convention instead of Vex-ABI "
                                       f"(passes {lp64['passed']}/{lp64['total']} under LP64)"}
                if lp64["status"] != "PASS":
                    combo, hits, failing = attribute(task, lp64, lang)
                    if combo and 2 * len(hits) >= len(failing):
                        diagnosis["misreadings"] = list(combo)
                        diagnosis["detail"] += f"; under LP64, {explain(combo, hits, failing)}"
                return diagnosis

    combo, hits, failing = attribute(task, verdict, lang)
    if combo and 2 * len(hits) >= len(failing):
        return {"category": "semantics", "kind": kind, "misreadings": list(combo),
                "reproduced_cases": numbered(hits), "failing_cases": numbered(failing),
                "detail": explain(combo, hits, failing)}
    diagnosis = {"category": "unexplained", "kind": kind, "failing_cases": numbered(failing),
                 "detail": f"no misreading reproduces most of the {len(failing)} failing case(s)"}
    if combo:
        diagnosis["closest_misreadings"] = list(combo)
        diagnosis["detail"] += f" (closest: {explain(combo, hits, failing)})"
    return diagnosis
