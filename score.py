"""Score Vex benchmark runs.

Reads one or more summary files written by run_bench.py and prints a per-model scorecard.
Several summaries of the same mode are treated as repeated samples of each task.

  med / hard     % of RISC-V attempts that pass every test case, on the med_* and hard_* tasks
  vex4 (concurrency)  the same, on the four concurrency tasks (vex4/tasks/par_*: long programs with `par` blocks)
  Vex Score      the headline: the plain average of those three tier percentages, so each tier counts for a
                 third however many tasks it has, with a 95% interval. Marked * while a tier has no results.
                 easy_* tasks were removed from the suite; any leftover easy results are ignored everywhere.
  Cases          % of individual test cases passed (partial credit, shown for context only)
  Comprehension  % of Python-translation attempts that pass (did the model understand the spec?)
  Codegen        % of RISC-V attempts that pass on tasks the model solved in Python
                 (given it understood the program, could it write the assembly?)
  Latency        median seconds per RISC-V request (how fast the model answers)
  Tokens         mean output tokens per RISC-V request, reasoning included (how much work it spends)
  Run cost       instructions the model's passing assembly executes (counted by grade.py under QEMU), relative
                 to the fewest any scored model needed for the same task, averaged over tasks
                 (1.00 = always the fastest). Passing solutions only; not part of the Vex Score.

An attempt with no answer counts as a FAIL, whatever the reason: API_ERROR (run_bench.py got no response)
and TASK_ERROR (the Valkyrie task errored, e.g. a rate limit or timeout). Only GRADER_ERROR, where an answer
exists but our own grader broke, is left out of every denominator and counted in the Excluded column.

Valkyrie runs of the Harbor dataset can be scored too: pass files saved by `valk run results RUN_ID`.
Those rows are labelled "<model> [harbor]" and are never pooled with run_bench.py rows: both are one
completion per task, but the prompt layout, endpoint and reasoning setting differ. The model name is read
from the file; override it with FILE=NAME. Several result files with the same name pool as samples.
"""
import argparse
from collections import Counter, defaultdict
import json
import math
from pathlib import Path
import statistics

TIERS = ("med", "hard", "vex4")  # the scored tiers; each weighs one third of the Vex Score
SUITE_TIERS = ("med", "hard")  # tiers in tasks/ that run by default
TIER_LABELS = {"vex4": "vex4 (concurrency)"}  # column titles; other tiers are shown under their own name
INFRA = {"GRADER_ERROR"}  # excluded from scoring; API_ERROR and TASK_ERROR (no answer produced) count as fails
DEFAULT_SUMMARIES = ["bench_outputs/summary.json", "bench_outputs/summary_python.json"]


def tier_of(task_name):
    """Scorecard tier for a task name: vex4 programs (par_*) form their own tier."""
    return "vex4" if task_name.startswith("par_") else task_name.split("_")[0]


def suite_task_paths(tasks_dir=Path(__file__).resolve().parent / "tasks"):
    """The benchmark's task files (<tier>_<number>.json), ordered by tier and then number."""
    paths = [path for tier in SUITE_TIERS for path in Path(tasks_dir).glob(f"{tier}_*.json")
             if path.stem.split("_", 1)[1].isdigit()]
    return sorted(paths, key=lambda path: (SUITE_TIERS.index(tier_of(path.stem)), int(path.stem.split("_")[1])))


def find(node, wanted):
    """First value in nested JSON for which wanted(key, value) is true, searching breadth-first."""
    queue = [node]
    while queue:
        current = queue.pop(0)
        children = current.items() if isinstance(current, dict) else enumerate(current) if isinstance(current, list) else ()
        for key, value in children:
            if wanted(key, value):
                return value
            queue.append(value)
    return None


def valkyrie_records(results, label):
    """Records from a `valk run results` file. Each task's entry holds the details.json our verifier wrote."""
    model = label or find(results.get("benchmark_arguments"), lambda k, v: k == "model" and isinstance(v, str) and v)
    model = f"{model or 'unknown model'} [harbor]"
    records = []
    for task_id, entry in (results.get("evaluation_results") or {}).items():
        details = entry if isinstance(entry.get("scores"), dict) else find(
            entry, lambda k, v: isinstance(v, dict) and isinstance(v.get("scores"), dict)) or {}
        scores, meta = details.get("scores") or {}, details.get("metadata") or {}
        reward = (scores.get("reward") or {}).get("value")
        if details.get("status") == "error" or reward is None:
            # The verifier reports a missing solution file as an error; that one is the agent's failure.
            status = "NO_SOLUTION" if "missing" in str(meta.get("error", "")) else "GRADER_ERROR"
        else:
            status = meta.get("grader_status") or ("PASS" if reward >= 1 else "FAIL")
        records.append({"model": model, "task": task_id.rsplit("/", 1)[-1], "mode": "riscv", "status": status,
                        "passed": int(meta.get("passed") or 0), "total": int(meta.get("total") or 0),
                        "instructions": (scores.get("instructions") or {}).get("value"),
                        "latency_s": (entry.get("task_breakdown") or {}).get("agent_run_duration")})
    scored = {record["task"] for record in records}
    for task_id in results.get("task_errors") or {}:
        if task_id.rsplit("/", 1)[-1] not in scored:
            records.append({"model": model, "task": task_id.rsplit("/", 1)[-1], "mode": "riscv",
                            "status": "TASK_ERROR", "passed": 0, "total": 0})
    return records


def load_records(paths):
    records = []
    for path in paths:
        path, _, label = str(path).partition("=")
        summary = json.loads(Path(path).read_text(encoding="utf-8"))
        if "evaluation_results" in summary:
            records.extend(valkyrie_records(summary, label))
            continue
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


def tier_average(tier_records):
    """Vex Score: the unweighted mean of the tiers' pass rates, over the tiers that have graded attempts.

    The 95% interval combines each tier's Wilson interval by the square-and-add (MOVER) rule for a
    weighted sum of independent proportions. Returns (score, (low, high)), or (None, None) with no data.
    """
    stats = []
    for tier_recs in tier_records.values():
        if tier_recs:
            passes = sum(r["status"] == "PASS" for r in tier_recs)
            stats.append((passes / len(tier_recs), *wilson(passes, len(tier_recs))))
    if not stats:
        return None, None
    weight = 1 / len(stats)
    score = sum(p for p, _, _ in stats) * weight
    low = score - weight * math.sqrt(sum((p - lo) ** 2 for p, lo, _ in stats))
    high = score + weight * math.sqrt(sum((hi - p) ** 2 for p, _, hi in stats))
    return score, (max(0.0, low), min(1.0, high))


def score_model(records, best=None):
    records = [r for r in records if tier_of(r["task"]) in TIERS]  # easy_* and other unscored tasks are ignored
    graded = [r for r in records if r["status"] not in INFRA]
    riscv = [r for r in graded if r["mode"] == "riscv"]
    python = [r for r in graded if r["mode"] == "python"]
    by_task = defaultdict(lambda: {"riscv": [], "python": []})
    for record in graded:
        by_task[record["task"]][record["mode"]].append(record)

    # Codegen given comprehension: RISC-V pass rate, weighted by how often the task was solved in Python.
    paired = [(rate(t["riscv"]), rate(t["python"])) for t in by_task.values() if t["riscv"] and t["python"]]
    weight = sum(py for _, py in paired)
    by_tier = {tier: [r for r in riscv if tier_of(r["task"]) == tier] for tier in TIERS}
    score, interval = tier_average(by_tier)
    cases_total = sum(r["total"] for r in riscv)
    latencies = [r["latency_s"] for r in riscv if r.get("latency_s") is not None]
    tokens = [r["usage"]["completion_tokens"] for r in riscv if (r.get("usage") or {}).get("completion_tokens")]
    ratios = [r["instructions"] / best[r["task"]] for r in riscv
              if r["status"] == "PASS" and r.get("instructions") and best]
    return {
        "latency_s": statistics.median(latencies) if latencies else None,
        "output_tokens": statistics.mean(tokens) if tokens else None,
        "run_cost_vs_best": statistics.mean(ratios) if ratios else None,
        "score": score,
        "ci95": interval,
        "attempts": len(riscv),
        "tiers": {tier: rate(tier_recs) for tier, tier_recs in by_tier.items()},
        "tiers_missing": [tier for tier, tier_recs in by_tier.items() if not tier_recs],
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


LEGEND = """\
How to read the scorecard (one "attempt" = one model's answer to one task):

| Column | Unit | Meaning |
| --- | --- | --- |
| Vex Score % | percent, 0-100 | The headline: (med % + hard % + vex4 (concurrency) %) / 3. Each tier counts for a third, however many tasks it has. |
| (95% CI) | percent range | Range the true score plausibly lies in given the number of attempts in each tier. Overlapping ranges = no proven difference. |
| * after the score | flag | A tier has no graded attempts yet for this model, so the score is the average of the tiers that do. Not comparable with complete rows. |
| med % / hard % | percent, 0-100 | Attempts that passed every test case / graded attempts, on tasks named med_* / hard_*. No partial credit. |
| vex4 (concurrency) % | percent, 0-100 | The same pass rate on the four concurrency tasks (par_*: long programs with `par` blocks, from vex4/). |
| Cases % | percent, 0-100 | Individual test cases passed / all test cases (partial credit; not part of the Vex Score). |
| Comprehension % | percent, 0-100 | Pass rate when translating the same tasks to Python: did the model understand the spec? |
| Codegen % | percent, 0-100 | Assembly pass rate on the tasks the model solved in Python: given it understood, could it write the assembly? |
| Latency (s) | seconds | Median time per attempt (request time for run_bench.py, whole agent step for Harbor). |
| Tokens | output tokens | Mean output tokens per attempt, reasoning included. |
| Run cost (x best) | ratio, >= 1.00 | Instructions the passing assembly executed / the fewest any scored model needed on that task, averaged. 1.00 = always the fastest. |
| RISC-V failures | attempts | Failed attempts by type. API_ERROR / TASK_ERROR = the model produced no answer (counted as a fail). |
| Excluded | attempts | Dropped from every column above because our grader broke on an existing answer. Attempts with no answer are NOT excluded: API_ERROR and TASK_ERROR (rate limit, timeout, sandbox error) count as fails. |

easy_* tasks were removed from the suite; leftover easy results are ignored in every column.
Cases %, Comprehension %, Codegen %, Latency, Tokens and Run cost pool all scored attempts and are not tier-averaged.
"-" means not measured for that row. "[harbor]" rows were run through Valkyrie. They are also one
completion per task, but the prompt layout, model endpoint and reasoning setting differ from
run_bench.py, so they are kept on separate rows."""


def markdown_table(scores, legend=True):
    header = ["Model", "Vex Score % (95% CI)", *(f"{TIER_LABELS.get(tier, tier)} %" for tier in TIERS), "Cases %", "Comprehension %",
              "Codegen %", "Latency (s)", "Tokens", "Run cost (x best)", "RISC-V failures", "Excluded"]
    lines = ["| " + " | ".join(header) + " |", "|" + " --- |" * len(header)]
    for model, s in sorted(scores.items(), key=lambda item: -(item[1]["score"] or 0)):
        interval = f" ({pct(s['ci95'][0])}-{pct(s['ci95'][1])})" if s["ci95"] else ""
        interval = ("*" if s["tiers_missing"] and s["score"] is not None else "") + interval
        failures = ", ".join(f"{status} {count}" for status, count in s["failures"].items()) or "-"
        lines.append("| " + " | ".join([
            model, f"**{pct(s['score'])}**{interval}", *(pct(s["tiers"][tier]) for tier in TIERS),
            pct(s["cases"]), pct(s["comprehension"]), pct(s["codegen"]),
            num(s["latency_s"], ".0f"), num(s["output_tokens"], ".0f"), num(s["run_cost_vs_best"], ".2f"),
            failures, str(s["excluded"]),
        ]) + " |")
    return "\n".join(lines) + (f"\n\n{LEGEND}" if legend else "")


def score_summaries(paths):
    records = load_records(paths)
    best = fewest_instructions(records)
    by_model = defaultdict(list)
    for record in records:
        by_model[record["model"]].append(record)
    return {model: score_model(records, best) for model, records in by_model.items()}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("summaries", nargs="*",
                        help=f"run_bench.py summaries and/or `valk run results` files, optionally FILE=MODEL "
                             f"(default: {' '.join(DEFAULT_SUMMARIES)})")
    parser.add_argument("--json", type=Path, help="also write the scores to this JSON file")
    parser.add_argument("--no-legend", action="store_true", help="print only the table, without the column guide")
    args = parser.parse_args()
    paths = args.summaries or [p for p in DEFAULT_SUMMARIES if Path(p).is_file()]
    if not paths:
        parser.error("no summary files found; run run_bench.py first or pass summary paths")

    scores = score_summaries(paths)
    print(markdown_table(scores, legend=not args.no_legend))
    if args.json:
        args.json.write_text(json.dumps(scores, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
