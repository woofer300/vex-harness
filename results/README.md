# Vex Bench results

Final results for the 24-task suite (5 medium, 15 hard, 4 concurrency), run on 2026-12-05.
Every number here is produced by `score.py` from the result files in this repo; see *Reproduce* below.

## Scorecard

| Model | Vex Score % (95% CI) | Medium % | Hard % | Concurrency % | Run cost (x best) | How it was run |
| --- | --- | --- | --- | --- | --- | --- |
| GPT-6.2 Sol | **93** (71-99) | 80 (4/5) | 100 (15/15) | 100 (4/4) | 1.09 | Local (Codex app) |
| Claude Opus 5.5 | **81** (62-91) | 100 (5/5) | 93 (14/15) | 50 (4/8) | 1.22 | Local (Claude Code) |
| DeepSeek V4.1 Flash | **66** (49-82) | 80 (4/5) | 93 (14/15) | 25 (1/4) | 1.82 | API (Valkyrie + Modal) |
| GPT-6.1 Terra | **64** (48-81) | 100 (5/5) | 93 (14/15) | 0 (0/4) | 1.37 | Local (Codex app) |
| Kimi K3 | **60** (44-77) | 80 (4/5) | 100 (15/15) | 0 (0/4) | 1.65 | API (Valkyrie + Modal) |
| Claude Sonnet 5.5 | **57** (40-71) | 100 (5/5) | 47 (7/15) | 25 (2/8) | 1.48 | Local (Claude Code) |
| Muse Spark Open | **38** (23-58) | 60 (3/5) | 53 (8/15) | 0 (0/4) | 2.27 | API (Valkyrie + Modal) |

Numbers in brackets after each tier percentage are attempts passed / attempts made.

## How to read it

- **Vex Score** = (Medium % + Hard % + Concurrency %) / 3. Each tier counts for a third, however many tasks it has.
- **A task passes** only if the model's assembly gets every hidden test case right. There is no partial credit.
- **No answer counts as a fail**: a timeout, a missing solution file, or an API or task error.
- **95% CI** is the range the true score plausibly lies in given how few attempts there are. Overlapping ranges mean the difference is not proven.
- **Concurrency** tasks are the four `par_*` programs in `vex4/tasks/`: 112 to 430 lines with `par` blocks.
- **Run cost** is instructions executed by a model's passing assembly, divided by the fewest any model here needed on the same task, averaged over the tasks it passed. 1.00 is best. It is not part of the Vex Score.

## Failures by type

| Model | Failed attempts | Breakdown |
| --- | --- | --- |
| GPT-6.2 Sol | 1 | 1 wrong answer |
| Claude Opus 5.5 | 5 | 4 timeout, 1 wrong answer |
| DeepSeek V4.1 Flash | 5 | 3 wrong answer, 1 no solution, 1 assembly error |
| GPT-6.1 Terra | 5 | 4 assembly error, 1 wrong answer |
| Kimi K3 | 5 | 4 no solution, 1 wrong answer |
| Claude Sonnet 5.5 | 14 | 8 wrong answer, 6 timeout |
| Muse Spark Open | 13 | 4 assembly error, 4 wrong answer, 3 runtime crash, 2 ABI violation |

## Task by task

Tasks each model did not pass (a concurrency task with two attempts is listed unless both passed).

| Model | Tasks not passed |
| --- | --- |
| GPT-6.2 Sol | med_1 |
| Claude Opus 5.5 | hard_4, par_375, par_430 |
| DeepSeek V4.1 Flash | med_3, hard_10, par_112, par_203, par_375 |
| GPT-6.1 Terra | hard_2, par_112, par_203, par_375, par_430 |
| Kimi K3 | med_1, par_112, par_203, par_375, par_430 |
| Claude Sonnet 5.5 | hard_2, hard_3, hard_4, hard_6, hard_8, hard_9, hard_10, hard_14, par_203, par_375, par_430 |
| Muse Spark Open | med_1, med_4, hard_4, hard_5, hard_6, hard_7, hard_8, hard_9, hard_11, par_112, par_203, par_375, par_430 |

Passed by all 7 models: med_2, med_5, hard_1, hard_12, hard_13, hard_15.
Passed by none: none.

## Caveats

- **One run per model.** With 24 tasks the intervals are wide; treat close scores as a tie.
- **The models were not all run the same way.** DeepSeek, Kimi and Muse were called once per task through Valkyrie on Modal. The Claude and GPT models were run locally through desktop coding tools with the same prompt, no tools and one answer per task. Details are in `local_runs/README.md`.
- **Reasoning settings differ.** The GPT runs used medium reasoning effort; the Claude runs had no fixed setting and answered medium and hard tasks in 15 to 36 seconds, so those figures may be a lower bound; the Valkyrie runs sent no reasoning setting.
- **Time limits differ slightly.** Valkyrie runs were cut off at 540 s per task; local runs are scored at 570 s. No local attempt finished between 540 and 570 s, so this does not change any result here.
- **Attempts per concurrency task differ.** The Claude models had two attempts per concurrency task; every other model had one.
- **The Opus version** is Opus 5.5 according to the team member who ran it; the run log itself did not record the version.

## Source files

| File | What it is |
| --- | --- |
| `results/valkyrie/deepseek-v4.1-flash.json` | Valkyrie run `b56d11db`, dataset `vex-bench/vex-compile@3` |
| `results/valkyrie/kimi-k3.json` | Valkyrie run `686d71c0`, dataset `vex-bench/vex-compile@3` |
| `results/valkyrie/muse-spark-open.json` | Valkyrie run `52e65397`, dataset `vex-bench/vex-compile@3` |
| `local_runs/summary_9min30.json` | Local Claude and GPT runs, scored at the 570 s limit |
| `results/scores.json` | The scorecard above as JSON |

The Valkyrie files are `valk run results` output with account and infrastructure fields removed; per-task results are untouched.

## Reproduce

```
python3 score.py results/valkyrie/*.json local_runs/summary_9min30.json
```
