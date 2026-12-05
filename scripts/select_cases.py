#!/usr/bin/env python3
"""Choose test cases for Vex tasks so that they pass check_tasks.py's gates.

Keeps each task's existing cases and appends inputs drawn from task_inputs.py: first to reach full coverage,
then to kill every mutant the gate's random pool can kill, then until every misreading (and 32-bit
arithmetic) is caught often enough, then up to --target cases preferring new outputs and a mix of small and
beyond-32-bit values. Candidates include check_tasks.py's own pool, so any mutant that pool kills can be
killed here. Run check_tasks.py afterwards: it is the authority on whether a task passes.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
import json
import os
from pathlib import Path
import random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import check_tasks as ct  # noqa: E402
from misreadings import parse  # noqa: E402
from score import suite_task_paths  # noqa: E402

EXTRA_POOL = 2600
FILL_SAMPLE = 60


def magnitude(case):
    biggest = max((abs(v) for arg in case for v in (arg if isinstance(arg, list) else [arg])), default=0)
    return 2 if biggest >= 1 << 31 else 1 if biggest > 60 else 0


def dump(task):
    cases = ",\n".join(f"    {json.dumps(case)}" for case in task["test_cases"])
    return (f'{{\n  "name": {json.dumps(task["name"])},\n  "vex_code": {json.dumps(task["vex_code"])},\n'
            f'  "signature": {json.dumps(task["signature"])},\n  "test_cases": [\n{cases}\n  ]\n}}\n')


class Candidate:
    def __init__(self, case, value, src, modes, gate=False):
        self.case, self.value, self.gate = case, value, gate
        self.src, self.modes = src, modes
        self.items = ct.covered_items(ct.reference(src, case)[1])
        self._diffs = None

    @property
    def diffs(self):
        if self._diffs is None:
            self._diffs = ct.differing_modes(self.src, self.case, self.value, self.modes)
        return self._diffs


def select(path, target):
    parse.cache_clear()
    path = Path(path)
    task = json.loads(path.read_text(encoding="utf-8"))
    name, src, sig = task["name"], task["vex_code"], task["signature"]
    modes = ct.modes_for(sig)
    rng = random.Random(f"{name}:fill")
    notes = []

    chosen = [Candidate(case, ct.reference(src, case)[0], src, modes) for case in task["test_cases"]]
    seen = {json.dumps(c.case) for c in chosen}
    pool = []
    for gate, (cases, results) in ((True, ct.input_pool(name, src)),
                                   (False, ct.input_pool(name, src, EXTRA_POOL, tag="select"))):
        for case, value in zip(cases, results):
            if json.dumps(case) not in seen:
                seen.add(json.dumps(case))
                pool.append(Candidate(case, value, src, modes, gate))

    def add(candidate):
        chosen.append(candidate)
        pool.remove(candidate)

    # 1. Coverage.
    required = set(ct.required_items(src))
    while True:
        missing = required - set().union(*(c.items for c in chosen))
        if not missing:
            break
        best = max(pool, key=lambda c: len(c.items & missing), default=None)
        if best is None or not best.items & missing:
            notes.append(f"unreachable from the pool: {[ct.required_items(src)[m] for m in missing]}")
            break
        add(best)

    # 2. Mutants the gate's pool can kill.
    for label, text in ct.mutants(src):
        if ct.distinguishes(text, [c.case for c in chosen], [c.value for c in chosen]):
            continue
        killer = next((c for c in pool if c.gate and ct.variant(text, c.case) != c.value), None)
        if killer:
            add(killer)

    # Edge case: the shortest arrays the pool allows (loops that run zero times or once).
    for position in [i for i, kind in enumerate(sig) if kind == "arr"]:
        shortest = min((len(c.case[position]) for c in pool), default=None)
        if pool and all(len(c.case[position]) != shortest for c in chosen):
            add(max((c for c in pool if len(c.case[position]) == shortest), key=lambda c: len(c.diffs)))

    # 3. Misreadings and 32-bit arithmetic, then 4. fill up to the target; repeat while the bar rises with size.
    while True:
        size = max(target, len(chosen))
        need = {m: ct.min_differing(size) for m in modes} | {"int32": ct.MIN_INT32_DIFFERING}
        short = {m for m, n in need.items() if sum(m in c.diffs for c in chosen) < n}
        if short:
            best = max(rng.sample(pool, min(len(pool), 400)), key=lambda c: len(c.diffs & short), default=None)
            if best is None or not best.diffs & short:
                notes.append(f"no candidate helps misreading modes {sorted(short)}")
                break
            add(best)
            continue
        if len(chosen) >= target:
            break
        values = {c.value for c in chosen}
        mix = [sum(magnitude(c.case) == k for c in chosen) for k in range(3)]
        best = max(rng.sample(pool, min(len(pool), FILL_SAMPLE)),
                   key=lambda c: 3 * (c.value not in values) + len(c.diffs) + (mix[magnitude(c.case)] == min(mix)))
        add(best)

    task["test_cases"] = [c.case for c in chosen]
    path.write_text(dump(task), encoding="utf-8")
    return f"{name}: {len(chosen)} cases" + "".join(f"\n  NOTE: {n}" for n in notes)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("tasks", nargs="*", type=Path, default=suite_task_paths())
    parser.add_argument("--target", type=int, default=24, help="number of cases per task (default 24)")
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 1)
    args = parser.parse_args()
    with ProcessPoolExecutor(max_workers=max(1, args.jobs)) as pool:
        for line in pool.map(select, args.tasks, [args.target] * len(args.tasks)):
            print(line, flush=True)


if __name__ == "__main__":
    main()
