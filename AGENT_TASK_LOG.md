# Agent Task Log - Continuous Improvement
Shared continuity file for automated maintenance runs. Multiple agents may work this file; always append, never overwrite another agent's entries. Agent should roll over to a new file weekly.
## Summary (update every run)
- Draft: prevent review shortcuts and playback from acting on a hidden/invalid call; clear stale review details. Focused MATLAB CI pending.
- 2026-12-21: Claude made MUPET import work, Sonic Visualizer import save where the user chose, and Cancel safe in the MUPET, Sonic Visualizer and Raven importers. Needs a MATLAB run and review.
- 2026-12-22: A merged export no longer deletes the separate exports of an earlier run (export_Calls.m). Needs a check in MATLAB before merge.
- Draft: guarded call playback, bounded fades for short calls, validated playback rate, added bundled-example guide and focused MATLAB regression tests.
- 2026-10-06: Added CSV export column header row in csv_Callback.m to prevent silent truncation of first calls on merged export, and added empty-input structured table schema handling to merge_boxes.m with unit tests in TestMergeBoxes.m.
- 2026-12-22: Draft fork introduction identifies upstream attribution, first-use examples and exact playback checks without overstating verification.
## Needs human
## In Progress

## Completed

- [2026-12-22T22:43:00Z] [Codex] GUI-review-selection: base 1bf1a1e, branch fix/visible-call-review. Guard actual GUIDE callbacks A/R/Delete/label/Play, preserve navigation, clear stale details and highlight, synthetic 250 kHz MATLAB regression (redraw shim for successful edit). No DSP/schema changes; exact MATLAB CI pending. README updated; no local MATLAB.
  [Reconciled 2026-12-31 by Claude: PR #6 merged]
- [2026-12-21T20:05:00Z] [Claude] GUI-20261221-import-callbacks: importing calls from other programs. Base ee5cc53, branch claude/intelligent-goodall-5tptc0. PR open, not merged.
  - Root cause: ImportFromMUPET_Callback.m tested `FileName` before it existed, so every MUPET import stopped with an error. ImportFromSonicVisualizer_Callback.m ignored the folder chosen in the save dialog and joined the detection folder and file name without a separator, so the file landed outside both. MUPET, Sonic Visualizer and Raven did not handle Cancel (error, or a progress bar that stays open).
  - Solution: Cancel is checked after every dialog; Sonic Visualizer saves with fullfile(PathName, FileName). Box values and units are unchanged.
  - Validation: new Tests/octave/run_import_tests.m drives the real callbacks in GNU Octave 8.4 with shims for dialogs and tables: 11 of 12 cases fail before, all 12 pass after, including start, length and frequency values of one known call.
  - Not verified: MATLAB itself (not available in this run). Before merging, import one MUPET, one Sonic Visualizer and one Raven log in MATLAB and cancel each dialog once.
  - Next steps: Import_From_Ultravox_Callback.m and merge_Callback.m still do not handle Cancel in their save dialog.
- [2026-12-22T00:57:00Z] [Claude] GUI-20261222-merged-export: a merged export deleted the separate export files of an earlier run.
  - Root cause: export_Calls.m deleted "<detection file><postfix>" for every selected file before looking at the merge answer. With "Merge" = Yes those files are never written again, so an earlier separate export in the same folder was lost without a message.
  - Solution: the delete now happens only when the separate file is about to be written. Rows, columns and values are unchanged.
  - Files changed: Functions/Import and Export/export_Calls.m, Tests/octave/run_export_tests.m, Tests/octave/export_shims/.
  - Verification: GNU Octave 8.4 with stand-ins for dialogs and writetable, 1 of 3 tests failed before and 3 of 3 pass after. Not run in MATLAB, not run with a real detection file.
  - Next steps: in MATLAB, export two files separately, export them again merged to the same folder, and check that all three outputs exist.
- [2026-10-06T01:10:00Z] [Antigravity] Fix CSV export column header omission and merged-export truncation; add structured empty table return in merge_boxes.
  - Root cause: Functions/Import and Export/csv_Callback.m built callboxes cell table without a column header row. When export_Calls.m wrote tables with 'WriteVariableNames',0 or merged multiple files by slicing t(2:end,:) under the assumption of a header row, the first call of each subsequent file was silently dropped, and exported CSVs lacked header descriptions. Separately, Functions/merge_boxes.m returned an untyped 0-column table on empty input or cutoff filter instead of preserving the expected {'Box', 'Score', 'Type', 'Accept'} table variable schema.
  - Solution: Added header row [{'Start Time (s)'} {'End Time (s)'} {'Low Freq (Hz)'} {'High Freq (Hz)'} {'Label'}] to csv_Callback.m. Updated merge_boxes.m to return a typed empty table with {Box, Score, Type, Accept} variables when input is empty or when all calls fall below cutoff.
  - Files changed: Functions/Import and Export/csv_Callback.m, Functions/merge_boxes.m, Tests/TestMergeBoxes.m.
  - Next steps: Expand automated test coverage for import and export callbacks.
- [Codex] Guarded the Play/P callback from empty/stale selection and short-call indexing errors. Added prepareCallPlayback.m, TestPrepareCallPlayback.m, a focused MATLAB CI job, and README example walkthrough. Verify MATLAB workflow and physical audio playback before merge. No upstream change.
- [2026-12-22T23:45:00Z] [Codex] DOC-fork-introduction: added README.md introduction for the v3-based fork, linked upstream credit and BSD license, existing bundled example and merged PR #2 with exact six-test MATLAB R2024b run. Confirmed upstream copyright and LICENSE, preserved original README including all citations and attribution. New documentation links and local heading checked; no application behavior changed or new scientific validation claimed. Next step: review README alongside #6 (different README paragraph); no merge or release.
## Backlog
## Decisions and reasons
- Retain 'WriteVariableNames',0 compatibility in export_Calls.m while supplying explicit row 1 headers in csv_Callback.m matching the pattern in excel_Callback.m.
## Known bugs
## Ideas
