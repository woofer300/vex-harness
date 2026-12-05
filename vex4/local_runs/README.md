# Local runs of Claude models on the Vex 4 tasks

These are not API results. Each attempt was a Claude Code subagent given the exact prompt `run_bench.py`
sends for the task and told to write one answer file, with no other tools, no testing and no revision.
The model can reason before answering; there is no fixed reasoning setting, and times include tool
overhead. The Sonnet runs were Sonnet 5.5. The Opus runs used Claude Code's `opus` model, whose exact
version was not recorded. Run on 2026-12-05, two attempts per model per task.

An attempt with no answer after 1800 s (the Harbor agent timeout for these tasks) is recorded as TIMEOUT.

| Model | par_112 | par_203 | par_375 | par_430 | Attempts passed | Passed every run |
| --- | --- | --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | 2/2 | 1/2 | 0/2 | 1/2 | 4/8 | 1/4 |
| claude-opus (local) | 2/2 | 2/2 | 1/2 | 2/2 | 7/8 | 3/4 |

Attempts that did not pass:

| Model | Task | Run | Status | Test cases passed |
| --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | par_203 | 2 | WRONG_ANSWER | 5/6 |
| claude-sonnet-5.5 (local) | par_375 | 1 | TIMEOUT | 0/6 |
| claude-sonnet-5.5 (local) | par_375 | 2 | TIMEOUT | 0/6 |
| claude-sonnet-5.5 (local) | par_430 | 1 | ASSEMBLE_ERROR | 0/6 |
| claude-opus (local) | par_375 | 1 | WRONG_ANSWER | 3/6 |

`outputs/` holds every answer as written by the model. To grade them again:

```
python3 run_bench.py --regrade vex4/local_runs --mode riscv
```
