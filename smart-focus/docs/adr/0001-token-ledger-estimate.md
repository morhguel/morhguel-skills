# Estimate context size with a token ledger instead of reading Copilot's count

Copilot shows the real context usage in the chat input, but it never passes that number to the model, tools or hooks. We cannot change the harness: no extension, no settings, no hooks. So the orchestrator keeps its own running estimate. That estimate is a baseline the user reads off the indicator at kickoff, plus about characters ÷ 4 for everything that enters the context, scaled by a calibration factor the user can correct at any time. Thresholds stay in Copilot's token terms, so users can compare the ledger against the indicator they already watch.

## Considered Options

- **Counting work units (sub-tasks, turns).** Rejected: ten small sub-agent results cost far less than one large one, so a count is the wrong signal.
- **Asking the user for the real number at every check.** Rejected because it isn't autonomous. It survives only as optional recalibration.
- **Reading the count through hooks or an extension.** Ruled out by the no-harness-change constraint, and Copilot exposes no token count to hooks anyway.

## Consequences

The ledger drifts. Users who see a mismatch recalibrate it by typing the indicator figure. A model change between sessions invalidates the baseline, so it is a blocker.
