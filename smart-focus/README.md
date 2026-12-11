# smart-focus

A VS Code Copilot skill that runs one task as a **relay** of chat sessions ("[Name] #1", "#2", …). Each session hands off to a fresh one before the orchestrator's context drifts into the dumb zone. Sub-agents do the work; the orchestrator keeps a token ledger, hands off at natural breaks, and stops for anything beyond localhost.

- Design: [SPEC.md](SPEC.md), [GLOSSARY.md](GLOSSARY.md), [docs/adr/](docs/adr/)
- The skill itself: [skills/smart-focus/](skills/smart-focus/)

## Install

From this repo, in PowerShell:

```powershell
./install.ps1
```

This links `~/.copilot/skills/smart-focus` to `skills/smart-focus`, so `git pull` updates the skill. It also warns if `chief-of-staff` isn't installed. Pick the **Copilot** harness in VS Code chat.

## Use

| You type | What happens |
|---|---|
| `/smart-focus [mode] <task>` | Starts a relay. The first time in a project, it drafts `.github/smart-focus.md` for you to confirm. Then one kickoff question covers name, model, context size, indicator figure, mode, criteria list and dispatcher. |
| `/smart-focus resume [name]` | Picks up an interrupted relay from its latest handoff file plus the working tree. |
| "indicator shows 61k" | Recalibrates the token ledger. |
| "switch to very strict" | Changes the mode from the next dispatch check onwards, for the rest of the relay. |

Modes: `very-strict`, `strict` (default), `normal`, `loose`. Handoff files go to `docs/sessions/`.

To start each new session without an approval click, add `code chat` to your own terminal auto-approve list. smart-focus never changes it.
