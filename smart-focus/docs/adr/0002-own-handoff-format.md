# smart-focus owns its handoff format instead of calling the handoff skill

The `handoff` skill has `disable-model-invocation: true`, saves to the OS temp folder, and lives where the Copilot harness does not load skills, so a relay cannot invoke it on its own. More importantly, the handoff file is the interface between sessions of a relay. It must carry relay state that `handoff` knows nothing about: model, context size, baseline, calibration factor, ledger, criteria list, green/red state, next scope, standing instructions, and dispatcher. smart-focus therefore writes the file itself. It keeps every behaviour of `handoff` (timestamp and staleness warning, suggested skills, reference rather than duplicate, redaction, tailoring to the next scope), except that it saves to `docs/sessions/`.

## Consequences

The two handoff specs can drift apart. When `handoff` changes, smart-focus's handoff spec should be reviewed against it. The user's own `handoff` skill is left untouched.
