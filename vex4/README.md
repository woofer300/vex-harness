# Vex 4: long programs with deterministic concurrency

A harder tier, separate from the tasks in `../tasks`. The language is specified in `VEX4_SPEC.md`:
the core Vex rules plus `par` blocks (coroutines with split read/write steps and uneven time slices),
rules that depend on where code is written, and an operand swap on every fifth operator.
Answers use the standard LP64 calling convention, not Vex-ABI.

| Task | Lines | `par` blocks |
| --- | --- | --- |
| par_112 | 112 | 2 |
| par_203 | 203 | 3 |
| par_375 | 375 | 8 |
| par_430 | 430 | 7 |
| par_591 | 591 | 12 |

Programs are randomly generated, the way compilers are fuzz-tested. Each task has six test cases, and
switching off any single rule in the reference interpreter changes at least three of the six answers.
The three longest tasks have no `/` or `%` with a non-constant divisor.

```
python3 vex4/check_tasks.py                              # tasks regenerate and match the interpreter
python3 vex4/grade4.py vex4/tasks/par_112.json answer.s  # needs the toolchain in the vex-eval image
python3 vex4/gen.py NAME SEED TARGET_LINES [--no-var-div]
```
