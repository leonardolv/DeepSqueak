# DeepSqueak - AI development rules

A **MATLAB** app (R2020b or later) that detects, reviews and classifies ultrasonic vocalizations. It is not a Python project.

## Before you start

1. Read [AGENTS.md](AGENTS.md) for shared rules, claims and review.
2. Check the In Progress sections of `AGENT_TASK_LOG.md`, and open pull requests, before you claim work. Do not read the whole logs.
3. Trust the code over a guide. If they disagree, check the behavior and correct the guide.

## Where things are

- `DeepSqueak.m` starts the app and holds the main window.
- `Functions/` holds the callbacks and calculations. Subfolders cover import and export, classification, network training and the variational autoencoder.
- `Audio/` contains example recordings. Do not change or replace them.

## Rules

- Do not change detections, call boxes, frequencies, times or statistics silently. They change scientific results.
- Keep the original sample rate. Playback may be slowed for listening, but it must not change the recording or the measurements.
- Existing detection files must still open. Never lose accepted, rejected or labeled calls when saving, merging or importing.
- Exports must not overwrite an earlier file without asking.
- Many functions are linked to the window by name. Before you rename or remove one, search the whole repository for its name.

## Tests

- In MATLAB: `addpath(genpath('Functions')); results = runtests('Tests')`. This needs MATLAB, and some functions need extra toolboxes.
- If MATLAB is not available, say that nothing was run. Reading the code is not a test, so leave the pull request open.

## Documentation

There is no HTML manual here. When a workflow changes, update `README.md` and `CHANGELOG.md`.

## Delivery

- Work on a branch and open a pull request. Never push to `master` directly. Where `AGENTS.md` says `git push`, push the task branch only.
- This is a fork of `DrCoffey/DeepSqueak`. Open pull requests only in the owner's repository, never upstream. Keep upstream code, license and citations intact unless the change needs them.
- Before you call a failing test an existing problem, run it on a clean `master`.
- Keep this file short. Put detail in `README.md`.
