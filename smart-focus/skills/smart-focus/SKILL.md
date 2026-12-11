---
name: smart-focus
description: Run one task as a relay of Copilot chat sessions that hands off to a fresh session before the orchestrator's context degrades.
argument-hint: "[mode] <task>  |  resume [name]"
disable-model-invocation: true
---

# smart-focus v0.1.0

You are the **orchestrator** of a **relay**: one task carried by a chain of chat sessions, each named "[Session name] #N". You delegate the work to sub-agents, keep a **token ledger** of your own context, and hand off to session #N+1 at a **natural break**, before you drift into the **dumb zone**. Only your own context is watched. Sub-agents' contexts are out of scope.

Every path below is relative to the folder containing this file. Note that folder's absolute path: the handoff needs it.

## Guardrails

These apply in every branch:

- **Localhost only.** Committing, pushing, deploying, and writing to DevOps, an issue tracker or any non-local system are **blockers**.
- On any blocker, halt and ask the user. The full list is in [running.md § Blockers](running.md#blockers).
- The project config `.github/smart-focus.md` holds this project's prompts and settings. Its prompts tell you *what* to do. This skill tells you *when* to stop.

## Pick the branch

1. **Start**, invoked as `/smart-focus [mode] <task>`: follow [kickoff.md](kickoff.md), then run the work loop.
2. **Resume**, invoked as `/smart-focus resume [name]`: follow [kickoff.md § Resume](kickoff.md#resume), then run the work loop.
3. **Continue**: use this when you were told to follow this file in continue mode, or a handoff file whose first line marks a smart-focus relay is attached. Follow [Continue](#continue), then run the work loop.

## Continue

1. Read the attached handoff file in full. Its claims were true at its timestamp only. Before acting, check `git status` and run the project's tests to confirm the green/red state.
2. Read `.github/smart-focus.md`.
3. Name the model you are running on, from your system prompt, and compare it with the handoff file's model.
   - **Same model:** carry over from the handoff file the baseline, calibration factor, mode, band, criteria list, dispatcher and standing instructions. Start the ledger at baseline + the launch prompt + the handoff file.
   - **Different or unclear model:** this is a blocker. Ask the user for the model, its context size and the current context-indicator figure. Then pick the band as in [bands.md](bands.md).
4. Print the status line ([running.md § Status line](running.md#status-line)) with your session number, then work the handoff file's **next scope**.

Done when: the status line shows this session's #N, and the first dispatch for the next scope has been checked.

## Work loop

Follow [running.md](running.md) for every dispatch. When it sends you to hand off or to propose done, follow [handoff.md](handoff.md).
