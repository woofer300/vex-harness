"""Score Vex benchmark runs.

Reads one or more summary files written by run_bench.py and prints a per-model scorecard.
Several summaries of the same mode are treated as repeated samples of each task.

  Vex Score      % of RISC-V attempts that pass every test case (the headline), with a 95% Wilson interval
  easy/med/hard  the same, per difficulty tier
  Cases          % of individual test cases passed (partial credit, shown for context only)
  Comprehension  % of Python-translation attempts that pass (did the model understand the spec?)
  Codegen        % of RISC-V attempts that pass on tasks the model solved in Python
                 (given it understood the program, could it write the assembly?)
  Latency        median seconds per RISC-V request (how fast the model answers)
  Tokens         mean output tokens per RISC-V request, reasoning included (how much work it spends)
  Run cost       instructions the model's passing assembly executes (counted by grade.py under QEMU), relative
                 to the fewest any scored model needed for the same task, averaged over tasks
                 (1.00 = always the fastest). Passing solutions only; not part of the Vex Score.

API_ERROR and GRADER_ERROR records are infrastructure failures: they are left out of every
denominator and counted in the Excluded column.
"""
import argparse
from collections import Counter, defaultdict
import json
import math
from pathlib import Path
import statistics

TIERS = ("easy", "med", "hard")
INFRA = {"API_ERROR", "GRADER_ERROR"}
DEFAULT_SUMMARIES = ["bench_outputs/summary.json", "bench_outputs/summary_python.json"]


def load_records(paths):
    records = []
    for path in paths:
        summary = json.loads(Path(path).read_text(encoding="utf-8"))
        for record in summary["results"]:
            records.append({**record, "mode": record.get("mode") or summary.get("mode", "riscv")})
    return records


def fewest_instructions(records):
    """Per task, the fewest instructions any passing RISC-V solution executed."""
    best = {}
    for record in records:
        if record["mode"] == "riscv" and record["status"] == "PASS" and record.get("instructions"):
            best[record["task"]] = min(best.get(record["task"], math.inf), record["instructions"])
    return best


def wilson(successes, n, z=1.96):
    if n == 0:
        return None
    p = successes / n
    centre = (p + z * z / (2 * n)) / (1 + z * z / n)
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return max(0.0, centre - half), min(1.0, centre + half)


def rate(records):
    return sum(r["status"] == "PASS" for r in records) / len(records) if records else None


def score_model(records, best=None):
    graded = [r for r in records if r["status"] not in INFRA]
    riscv = [r for r in graded if r["mode"] == "riscv"]
    python = [r for r in graded if r["mode"] == "python"]
    by_task = defaultdict(lambda: {"riscv": [], "python": []})
    for record in graded:
        by_task[record["task"]][record["mode"]].append(record)

    # Codegen given comprehension: RISC-V pass rate, weighted by how often the task was solved in Python.
    paired = [(rate(t["riscv"]), rate(t["python"])) for t in by_task.values() if t["riscv"] and t["python"]]
    weight = sum(py for _, py in paired)
    passes = sum(r["status"] == "PASS" for r in riscv)
    cases_total = sum(r["total"] for r in riscv)
    latencies = [r["latency_s"] for r in riscv if r.get("latency_s") is not None]
    tokens = [r["usage"]["completion_tokens"] for r in riscv if (r.get("usage") or {}).get("completion_tokens")]
    ratios = [r["instructions"] / best[r["task"]] for r in riscv
              if r["status"] == "PASS" and r.get("instructions") and best]
    return {
        "latency_s": statistics.median(latencies) if latencies else None,
        "output_tokens": statistics.mean(tokens) if tokens else None,
        "run_cost_vs_best": statistics.mean(ratios) if ratios else None,
        "score": rate(riscv),
        "ci95": wilson(passes, len(riscv)),
        "attempts": len(riscv),
        "tiers": {tier: rate([r for r in riscv if r["task"].startswith(tier + "_")]) for tier in TIERS},
        "cases": sum(r["passed"] for r in riscv) / cases_total if cases_total else None,
        "comprehension": rate(python),
        "codegen": sum(rv * py for rv, py in paired) / weight if weight else None,
        "failures": dict(Counter(r["status"] for r in riscv if r["status"] != "PASS").most_common()),
        "excluded": len(records) - len(graded),
    }


def pct(value):
    return "-" if value is None else f"{100 * value:.0f}"


def num(value, spec):
    return "-" if value is None else format(value, spec)


def markdown_table(scores):
    header = ["Model", "Vex Score (95% CI)", *TIERS, "Cases", "Comprehension", "Codegen",
              "Latency (s)", "Tokens", "Run cost", "RISC-V failures", "Excluded"]
    lines = ["| " + " | ".join(header) + " |", "|" + " --- |" * len(header)]
    for model, s in sorted(scores.items(), key=lambda item: -(item[1]["score"] or 0)):
        interval = f" ({pct(s['ci95'][0])}-{pct(s['ci95'][1])})" if s["ci95"] else ""
        failures = ", ".join(f"{status} {count}" for status, count in s["failures"].items()) or "-"
        lines.append("| " + " | ".join([
            model, f"**{pct(s['score'])}**{interval}", *(pct(s["tiers"][tier]) for tier in TIERS),
            pct(s["cases"]), pct(s["comprehension"]), pct(s["codegen"]),
            num(s["latency_s"], ".0f"), num(s["output_tokens"], ".0f"), num(s["run_cost_vs_best"], ".2f"),
            failures, str(s["excluded"]),
        ]) + " |")
    return "\n".join(lines)


def score_summaries(paths):
    records = load_records(paths)
    best = fewest_instructions(records)
    by_model = defaultdict(list)
    for record in records:
        by_model[record["model"]].append(record)
    return {model: score_model(records, best) for model, records in by_model.items()}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("summaries", nargs="*", help=f"summary files (default: {' '.join(DEFAULT_SUMMARIES)})")
    parser.add_argument("--json", type=Path, help="also write the scores to this JSON file")
    args = parser.parse_args()
    paths = args.summaries or [p for p in DEFAULT_SUMMARIES if Path(p).is_file()]
    if not paths:
        parser.error("no summary files found; run run_bench.py first or pass summary paths")

    scores = score_summaries(paths)
    print(markdown_table(scores))
    if args.json:
        args.json.write_text(json.dumps(scores, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
