# Local runs of Claude models

These are not API results. Each attempt was a Claude Code subagent given the exact prompt `run_bench.py`
sends for the task and told to write one answer file, with no other tools, no testing and no revision.
There is no fixed reasoning setting: the model decides how much to think before answering. The Sonnet
runs were Sonnet 5.5. The Opus runs used Claude Code's `opus` model, whose exact version was not
recorded. Run on 2026-12-05: one attempt per med and hard task, two per concurrency (`par_*`) task.

On the med and hard tasks every answer came back in 15 to 36 seconds (recorded as 25 s). Answers that
fast involve little reasoning, so the med and hard figures here may understate what these models score
when called through an API with reasoning enabled. Treat them as a lower bound.

## Time limit on the concurrency tasks

These results are scored at a limit of 570 s (9 minutes 30 seconds). The Modal runs of other models were
held to 600 s at first and 540 s later, and `run_bench.py` and the Harbor tasks currently say 540 s. No
local answer took between 540 and 600 s, so the scores are the same at any of those limits. The local
concurrency runs were in fact allowed 1800 s (30 minutes). Both scorings are given. Under the limit, an attempt that had not answered in time is a TIMEOUT and scores 0, whatever it produced later. Only the
570 s scoring is comparable with other models' results; the 1800 s scoring shows what the models can do
with more time and must be labeled as such wherever it is quoted. Med and hard results are the same
under either limit.

### Held to a 570 s limit (`summary_9min30.json`)

| Model | med (5 tasks) | hard (15 tasks) | par_112 | par_203 | par_375 | par_430 |
| --- | --- | --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | 5/5 | 7/15 | 2/2 | 0/2 | 0/2 | 0/2 |
| claude-opus (local) | 5/5 | 14/15 | 2/2 | 2/2 | 0/2 | 0/2 |

| Model | Vex Score % (95% CI) | med % | hard % | vex4 (concurrency) % | Cases % | RISC-V failures |
| --- | --- | --- | --- | --- | --- | --- |
| claude-opus (local) | **81** (62-91) | 100 | 93 | 50 | 91 | TIMEOUT 4, WRONG_ANSWER 1 |
| claude-sonnet-5.5 (local) | **57** (40-71) | 100 | 47 | 25 | 63 | WRONG_ANSWER 8, TIMEOUT 6 |

### Concurrency tasks allowed 1800 s (`summary.json`)

| Model | med (5 tasks) | hard (15 tasks) | par_112 | par_203 | par_375 | par_430 |
| --- | --- | --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | 5/5 | 7/15 | 2/2 | 1/2 | 0/2 | 1/2 |
| claude-opus (local) | 5/5 | 14/15 | 2/2 | 2/2 | 1/2 | 2/2 |

| Model | Vex Score % (95% CI) | med % | hard % | vex4 (concurrency) % | Cases % | RISC-V failures |
| --- | --- | --- | --- | --- | --- | --- |
| claude-opus (local) | **94** (74-97) | 100 | 93 | 88 | 95 | WRONG_ANSWER 2 |
| claude-sonnet-5.5 (local) | **66** (47-78) | 100 | 47 | 50 | 66 | WRONG_ANSWER 9, TIMEOUT 2, ASSEMBLE_ERROR 1 |

Vex Score is the plain average of the med, hard and concurrency percentages (see `score.py`).

## Attempts that did not pass (as graded, 1800 s)

| Model | Task | Run | Result | Test cases passed |
| --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | hard_2 | 1 | WRONG_ANSWER | 2/24 |
| claude-sonnet-5.5 (local) | hard_3 | 1 | WRONG_ANSWER | 9/24 |
| claude-sonnet-5.5 (local) | hard_4 | 1 | WRONG_ANSWER | 1/24 |
| claude-sonnet-5.5 (local) | hard_6 | 1 | WRONG_ANSWER | 4/24 |
| claude-sonnet-5.5 (local) | hard_8 | 1 | WRONG_ANSWER | 0/24 |
| claude-sonnet-5.5 (local) | hard_9 | 1 | WRONG_ANSWER | 8/24 |
| claude-sonnet-5.5 (local) | hard_10 | 1 | WRONG_ANSWER | 1/24 |
| claude-sonnet-5.5 (local) | hard_14 | 1 | WRONG_ANSWER | 9/24 |
| claude-opus (local) | hard_4 | 1 | WRONG_ANSWER | 1/24 |
| claude-sonnet-5.5 (local) | par_203 | 2 | WRONG_ANSWER | 5/6 |
| claude-sonnet-5.5 (local) | par_375 | 1 | TIMEOUT | 0/6 |
| claude-sonnet-5.5 (local) | par_375 | 2 | TIMEOUT | 0/6 |
| claude-sonnet-5.5 (local) | par_430 | 1 | ASSEMBLE_ERROR | 0/6 |
| claude-opus (local) | par_375 | 1 | WRONG_ANSWER | 3/6 |

## Time taken on the concurrency tasks

| Model | Task | Run | Seconds | Result as graded | Within 570 s |
| --- | --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | par_112 | 1 | 465 | PASS (6/6) | yes |
| claude-sonnet-5.5 (local) | par_112 | 2 | 398 | PASS (6/6) | yes |
| claude-sonnet-5.5 (local) | par_203 | 1 | 713 | PASS (6/6) | no |
| claude-sonnet-5.5 (local) | par_203 | 2 | 698 | WRONG_ANSWER (5/6) | no |
| claude-sonnet-5.5 (local) | par_375 | 1 | over 1800 | TIMEOUT (0/6) | no |
| claude-sonnet-5.5 (local) | par_375 | 2 | over 1800 | TIMEOUT (0/6) | no |
| claude-sonnet-5.5 (local) | par_430 | 1 | 1550 | ASSEMBLE_ERROR (0/6) | no |
| claude-sonnet-5.5 (local) | par_430 | 2 | 1668 | PASS (6/6) | no |
| claude-opus (local) | par_112 | 1 | 306 | PASS (6/6) | yes |
| claude-opus (local) | par_112 | 2 | 281 | PASS (6/6) | yes |
| claude-opus (local) | par_203 | 1 | 501 | PASS (6/6) | yes |
| claude-opus (local) | par_203 | 2 | 530 | PASS (6/6) | yes |
| claude-opus (local) | par_375 | 1 | 850 | WRONG_ANSWER (3/6) | no |
| claude-opus (local) | par_375 | 2 | 822 | PASS (6/6) | no |
| claude-opus (local) | par_430 | 1 | 1489 | PASS (6/6) | no |
| claude-opus (local) | par_430 | 2 | 898 | PASS (6/6) | no |

`outputs/` holds every answer as written by the model. To grade and score them again:

```
python3 run_bench.py --regrade local_runs --mode riscv
python3 score.py local_runs/summary_9min30.json
python3 score.py local_runs/summary.json
```
