# Local runs of Claude models on the Vex 4 tasks

These are not API results. Each attempt was a Claude Code subagent given the exact prompt `run_bench.py`
sends for the task and told to write one answer file, with no other tools, no testing and no revision.
The model can reason before answering; there is no fixed reasoning setting, and times include tool
overhead. The Sonnet runs were Sonnet 5.5. The Opus runs used Claude Code's `opus` model, whose exact
version was not recorded. Run on 2026-12-05, two attempts per model per task. These models were not run
on the med and hard tasks, so their Vex Score below is the concurrency tier alone (marked `*`).

## Time limit

The benchmark's limit for these tasks is 540 s (9 minutes), and that is the limit the Modal runs of
other models were held to. These local runs were allowed 1800 s (30 minutes). Both scorings are given
here. Only the 540 s scoring is comparable with other models' results; the 1800 s scoring shows what
the models can do with more time and must be labeled as such wherever it is quoted.

### Held to the benchmark's 540 s limit (`summary_9min.json`)

| Model | par_112 | par_203 | par_375 | par_430 | Attempts passed | Passed every run |
| --- | --- | --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | 2/2 | 0/2 | 0/2 | 0/2 | 2/8 | 1/4 |
| claude-opus (local) | 2/2 | 2/2 | 0/2 | 0/2 | 4/8 | 2/4 |

| Model | Vex Score % (95% CI) | med % | hard % | vex4 (concurrency) % | Cases % | Latency (s) | RISC-V failures |
| --- | --- | --- | --- | --- | --- | --- | --- |
| claude-opus (local) | **50*** (22-78) | - | - | 50 | 50 | 676 | TIMEOUT 4 |
| claude-sonnet-5.5 (local) | **25*** (7-59) | - | - | 25 | 25 | 706 | TIMEOUT 6 |

### Allowed 1800 s (`summary.json`)

| Model | par_112 | par_203 | par_375 | par_430 | Attempts passed | Passed every run |
| --- | --- | --- | --- | --- | --- | --- |
| claude-sonnet-5.5 (local) | 2/2 | 1/2 | 0/2 | 1/2 | 4/8 | 1/4 |
| claude-opus (local) | 2/2 | 2/2 | 1/2 | 2/2 | 7/8 | 3/4 |

| Model | Vex Score % (95% CI) | med % | hard % | vex4 (concurrency) % | Cases % | Latency (s) | RISC-V failures |
| --- | --- | --- | --- | --- | --- | --- | --- |
| claude-opus (local) | **88*** (53-98) | - | - | 88 | 94 | 676 | WRONG_ANSWER 1 |
| claude-sonnet-5.5 (local) | **50*** (22-78) | - | - | 50 | 60 | 706 | TIMEOUT 2, WRONG_ANSWER 1, ASSEMBLE_ERROR 1 |

## Every attempt

| Model | Task | Run | Seconds | Result as graded | Within 540 s |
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

`outputs/` holds every answer as written by the model. To grade them again:

```
python3 run_bench.py --regrade vex4/local_runs --mode riscv
python3 score.py vex4/local_runs/summary.json
python3 score.py vex4/local_runs/summary_9min.json
```
