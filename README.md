# Vex Bench

WEBSITE:
https://limecode-slidecraft.lovable.app

DEMO:
https://youtu.be/qc8BJ9bSSDk

VIDEO:
https://youtu.be/qc8BJ9bSSDk

Vex Bench is an eval that asks a model to act as a compiler: translate a program written in **Vex**, a
made-up language it has never seen, into RV64IM (RISC-V) assembly, in a single answer with no tools and no
chance to test.

Vex looks familiar but breaks common assumptions: arrays start at 1, zero means true, division rounds
down, operators have no precedence and are evaluated right to left, and functions use a non-standard calling
convention. A model has to read the spec (`VEX_SPEC.md`) and follow it instead of falling back on habits
from C.

## Results

| Model | Vex Score % (95% CI) | Medium % | Hard % | Concurrency % | Run cost (x best) | How it was run |
| --- | --- | --- | --- | --- | --- | --- |
| GPT-6.2 Sol | **93** (71-99) | 80 (4/5) | 100 (15/15) | 100 (4/4) | 1.09 | Local (Codex app) |
| Claude Opus 5.5 | **81** (62-91) | 100 (5/5) | 93 (14/15) | 50 (4/8) | 1.22 | Local (Claude Code) |
| DeepSeek V4.1 Flash | **66** (49-82) | 80 (4/5) | 93 (14/15) | 25 (1/4) | 1.82 | API (Valkyrie + Modal) |
| GPT-6.1 Terra | **64** (48-81) | 100 (5/5) | 93 (14/15) | 0 (0/4) | 1.37 | Local (Codex app) |
| Kimi K3 | **60** (44-77) | 80 (4/5) | 100 (15/15) | 0 (0/4) | 1.65 | API (Valkyrie + Modal) |
| Claude Sonnet 5.5 | **57** (40-71) | 100 (5/5) | 47 (7/15) | 25 (2/8) | 1.48 | Local (Claude Code) |
| Muse Spark Open | **38** (23-58) | 60 (3/5) | 53 (8/15) | 0 (0/4) | 2.27 | API (Valkyrie + Modal) |

Numbers in brackets are attempts passed / attempts made. Run on 2026-12-05, one run per model. The models
were not all run the same way, so read the caveats in **[results/README.md](results/README.md)**, which
also has failures by type, the tasks each model missed and the source files.

## How it is scored

- The suite has 24 tasks: 5 medium, 15 hard (`tasks/`) and 4 concurrency programs of 112 to 430 lines with
  `par` blocks (`vex4/tasks/`).
- The model's assembly is assembled and run under QEMU on hidden test inputs, and its outputs are compared
  with the reference interpreter (`vex.py`).
- A task passes only if every test case is right. No partial credit, and no answer counts as a fail.
- **Vex Score** = (Medium % + Hard % + Concurrency %) / 3, shown with a 95% confidence interval.

## Run it

```
docker build -t vex-eval .                       # grader image
python3 run_bench.py                             # medium and hard tasks; needs AI_GATEWAY_API_KEY
python3 run_bench.py --tasks vex4/tasks/*.json   # concurrency tasks
python3 score.py results/valkyrie/*.json local_runs/summary_9min30.json   # reproduce the scorecard
```

## What is where

| Path | What it is |
| --- | --- |
| `VEX_SPEC.md`, `vex4/VEX4_SPEC.md` | The language specs given to the model |
| `tasks/`, `vex4/tasks/` | The tasks |
| `vex.py` | Reference interpreter |
| `grade.py` | Assembles and runs a solution, and checks it |
| `run_bench.py` | Runs models on the tasks through an API gateway |
| `score.py` | Turns result files into the scorecard |
| `harbor/`, `agents/` | The same suite packaged for Valkyrie |
| `results/` | Final results |
| `local_runs/` | Answers and details for the locally run models |
| `AGENTS.md` | Commands for verifying the harness and tasks |
