# Vex Harness — verification commands

- Build the grader image: `docker build -t vex-eval .`
- Unit tests (inside the image): `docker run --rm vex-eval python3 test_harness.py`
- Task sanity (mutant gates, coverage): `python3 check_tasks.py` → `ALL CHECKS PASSED`
- Re-pick test cases after editing a task: `python3 scripts/select_cases.py tasks/<name>.json`
- Prove every task is solvable: `python3 scripts/reference_solutions.py --grade` (writes + grades references under `bench_outputs/reference/`)
- Rebuild the Harbor dataset: `python3 scripts/build_harbor_dataset.py` then `valk dataset check ./harbor`
