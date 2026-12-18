# smart-focus: specification

Status: agreed in a grilling session on 2026-12-11. Terms in **bold** are defined in [GLOSSARY.md](GLOSSARY.md).

## 1. Purpose

Run one well-defined task (typically a DevOps work item cut by `to-issues`) as a **relay** of **sessions** in VS Code Copilot Chat. Each session is named "[Session name] #N". The relay hands off to a fresh session before the **orchestrator** reaches the **dumb zone**, and repeats until the task is done.

It automates what the user does by hand today:

- PROMPT 0 starts the work.
- PROMPT 1 writes a handoff to `docs/sessions` when the session degrades.
- PROMPT 2 starts a new session from the handoff file plus a scope.

## 2. Hard constraints

- **Harness:** VS Code Copilot Chat, Copilot harness only. The harness cannot be changed: no extension, no VS Code or Copilot settings, no hooks. The skill only uses what a skill and the model's normal tools can do: read and write files, and run terminal commands.
- **Localhost only:** the skill never changes any environment beyond localhost. It never commits, pushes, or writes to DevOps or an issue tracker. Any such step is a **blocker**.
- **Who starts a relay:** `smart-focus` has `disable-model-invocation: true`. Only a person starts a relay.
- **What is watched:** only the orchestrator's context. A **sub-agent** reaching the dumb zone is deliberately out of scope.

## 3. Installation and distribution

- **Source:** `C:\ClaudeWS\smart-focus\`, to be built as a local git repo. Later it goes to the team's temporary repo, on a feature branch, when the user pushes it.
- **Install:** each developer installs a personal copy, linked into `~/.copilot/skills/smart-focus/` by `install.ps1`. The script:
  - creates or refreshes the link;
  - warns if `chief-of-staff` is not found in `~/.copilot/skills/`, `~/.agents/skills/` or `~/.claude/skills/`.
- **Updates:** `git pull`, then re-run `install.ps1` if needed.
- **Version:** the skill carries a version. It is shown at **kickoff** and written into every **handoff file** and the **completion file**.
- **Licence:** **Smart Focus delegation** adapts wording from `chief-of-staff` (`mattpocock/skills`, MIT). The skill folder therefore ships `THIRD-PARTY-NOTICES.md` with that MIT notice, and the delegation file names its source.

Repo layout (as built in v0.1.1):

```
smart-focus/                       # repo root
├── README.md · SPEC.md · GLOSSARY.md · docs/adr/
├── install.ps1                    # junction ~/.copilot/skills/smart-focus -> skills/smart-focus
└── skills/smart-focus/            # the installed skill
    ├── SKILL.md                   # entry point, guardrails, start / resume / continue branches
    ├── kickoff.md                 # first-run config, kickoff exchange, resume
    ├── bands.md                   # threshold bands and derived values (W, M, W/3, T)
    ├── running.md                 # ledger, status line, dispatch check, natural break, blockers, dispatchers
    ├── handoff.md                 # handoff file, launch, completion file
    ├── delegation.md              # Smart Focus delegation (experimental)
    ├── config-template.md         # default .github/smart-focus.md
    └── THIRD-PARTY-NOTICES.md
```

## 4. Entry points

| Invocation | Meaning |
|---|---|
| `/smart-focus [mode] [task]` | Start a new relay. `task` can be anything: a work item ID, a file, a link, or pasted text. |
| `/smart-focus resume [name]` | **Resume** an interrupted relay (§15). |
| Continue mode | Used by every launched session #N+1. It is not a slash command: the launch prompt and the first line of the handoff file tell the model to read `<path>/smart-focus/SKILL.md` and follow it in continue mode (§11). |

## 5. Project config: `.github/smart-focus.md`

**First run:** if the file is missing, the skill:

1. creates it from built-in defaults;
2. shows it to the user;
3. proposes a `.gitignore` line if one is needed for `sessions-in-git`;
4. waits for the user to confirm before kickoff.

| Setting | Default | Notes |
|---|---|---|
| `prompt-0` | "To perform the selected task, use sub-agents with {dispatcher}. Make sure to only work on localhost and not change any other environment until I tell you so." | Used for session #1. |
| `prompt-2` | "Restart work using handoff file. Make sure to use sub-agents to perform tasks with {dispatcher}. Make sure to only work on localhost and not change any other environment until I tell you so." | Used in every launch prompt. |
| `sessions-folder` | `docs/sessions/` | |
| `sessions-in-git` | `completion-only` | One of `no`, `completion-only`, `all`. The skill never commits anything itself. |
| `dispatcher` | `chief-of-staff` | One of `chief-of-staff`, `smart-focus-delegation`, `native` (§16). |
| `default-mode` | `strict` | |
| `very-strict-trigger` | `90%` | The percentage of the lower threshold. |
| `wiki` | *(none)* | Wiki location for Smart Focus delegation. Set at first run if that dispatcher is used. |
| `bands` | *(built-in)* | Optional overrides of the threshold bands. |

PROMPT 1 is not configurable. Its job is done by the built-in handoff (§10).

## 6. Kickoff (session #1)

Kickoff is one exchange. The skill shows what it detected or derived, and the user confirms or corrects:

1. **Skill version.** Shown only.
2. **Session name.** Default: `<work item ID> <short title>`.
3. **Model.** Self-detected from the system prompt; the user confirms.
4. **Context size.** The user confirms. If the size is not listed, the skill uses the nearest listed size below it and says so, e.g. "128K isn't listed, using the 100K band (40–60k). OK?"
5. **Baseline.** The user reads it from Copilot's context indicator.
6. **Mode.** The default shown follows this precedence: argument > project `default-mode` > built-in `strict`. Each mode is shown with a one-line guide:
   - very strict: keeps every session sharpest, with the most handoffs;
   - strict: the team default;
   - normal: stretch a session a little, when the decisions are simple;
   - loose: finish one logical unit even past the band, for complex decisions in a smaller project, quick jobs, or when splitting the unit would cost more than it saves.
7. **Criteria list.** Extracted from whatever task source was given. The user confirms it, and it is frozen for the whole relay.
8. **Dispatcher check.** If the configured dispatcher is missing, the skill offers an alternative, e.g. "chief-of-staff not found. Use Smart Focus delegation / native for this relay?" The answer is recorded in the handoff file.

Then session #1 runs PROMPT 0.

## 7. Token ledger

- **Start:** **baseline** (from kickoff, carried forward by every handoff).
- **Additions:** about `characters ÷ 4` for everything that enters the orchestrator's context:
  - sub-agent results;
  - the orchestrator's own file reads and tool outputs;
  - user messages;
  - the orchestrator's own replies;
  - wiki writes.
- **Scaling:** every estimate is multiplied by the **calibration factor** (1.0 until the user calibrates).
- **Status line:** printed after each **dispatch round**, e.g. `📊 ~48k / band 80–120k (strict, Sonnet) · AC 2/5 ✅`.
- **Recalibration:** whenever the user types the real figure (e.g. "indicator shows 61k"), the ledger is set to it and the calibration factor is updated. The factor is carried forward through handoffs. The skill never asks the user to recalibrate.

## 8. Threshold bands

Bands are in Copilot's token terms and are chosen by **context size**:

| Context size | Band (lower–upper) | Exception |
|---|---|---|
| 100K | 40,000–60,000 | |
| 200K | 80,000–120,000 | |
| 272K | 80,000–150,000 | GPT models: 100,000–150,000 |
| 872K | 100,000–150,000 | |
| ~1M (922K, 983K, 1.05M…) | 100,000–150,000 | Haiku 5.5, GPT‑6 Luna, MAI Code 2 Flash: 64,000–120,000 |

- **Unlisted context size:** use the nearest listed size below it.
- **Project overrides:** allowed via `bands`.
- **Small sub-task:** a sub-task whose expected result adds at most ⅓ of the band width (upper − lower). For example, about 13.3k on 200K and about 6.7k on 100K.

## 9. Modes and the dispatch check

The **dispatch check** runs only just before dispatching a sub-agent. If the band is crossed while sub-agents are running, the orchestrator waits for all of them, then acts. No new sub-agent is dispatched after a crossing except as the mode allows.

| Mode | Starts working toward a handoff at | In the band | At the upper threshold |
|---|---|---|---|
| very strict | `very-strict-trigger` × lower (default 90%) | Hand off at the next **natural break** | **Hard stop** |
| strict | lower | Hand off at the next natural break | Hard stop |
| normal | lower | Only small sub-tasks, and only while the ledger is ≤ the band midpoint. Past the midpoint, dispatch nothing new and hand off once running sub-agents return. | Hard stop |
| loose | lower | Small sub-tasks allowed, even past the midpoint, but the priority is the next natural break as soon as possible | No ceiling. The upper threshold is a recommendation; past it the status line warns `⚠️ past the recommended <upper>` and the orchestrator heads for the next natural break |

**Natural break:**

1. A dispatch round has completed (all its sub-agents have returned).
2. The orchestrator checks the build, tests and lint on localhost:
   - **Green:** it is a natural break.
   - **Red:** run one fix round.
     - Green after the fix round: natural break.
     - Still red: natural break anyway, with the failures recorded in the handoff file.
3. In very strict, strict and normal, the hard stop takes priority over the fix round. If the upper threshold is hit during it, the orchestrator hands off at once with the red state recorded.

**Switching mode:** the user can switch mode in any session, e.g. "switch to very strict". The new mode applies from the next dispatch check and is carried forward as a **standing instruction**.

## 10. Handoff file

**Location:** `<sessions-folder>/<name-slug>-<N>.md`. The `#` is left out of filenames to keep them safe in shells. Inside the file, the session is always named "[Session name] #N".

**Contents, in order:**

1. **First line, the relay marker:** "This is a smart-focus relay handoff. If smart-focus isn't active, read and follow `<path>/smart-focus/SKILL.md` in continue mode first."
2. **Date and time written,** plus a note that every claim was true at that time and may have moved on. The next session must check state (branches, PRs, issues, working tree) before acting on it.
3. **Relay state:**
   - skill version, session name and #N;
   - mode, model, context size, band;
   - baseline, calibration factor, ledger at handoff;
   - dispatcher (and whether it is experimental).
4. **Criteria list** with ✅/⬜ per item.
5. **Green/red state** at handoff, with any failing tests or checks.
6. **Next scope:** unmet acceptance criteria and red-state fixes only.
7. **Standing instructions.**
8. **Summary** of what this session did and learned. Reference specs, ADRs, issues, commits, diffs and wiki pages by path or URL; never copy them.
9. **Suggested skills** for the next session.

Redact API keys, passwords and personal data. Tailor the whole file to the next scope. This carries over every behaviour of the user's `handoff` skill except its save location.

## 11. Launch of session #N+1

1. Write the handoff file.
2. Run:
   ```
   code chat -r -m agent -a '<handoff file>' '[<Session name> #<N+1>] Read and follow <path>/smart-focus/SKILL.md (continue mode) using the attached handoff file. <prompt-2>'
   ```
   The launch prompt contains only fixed template text, the name and the config prompt. The next scope lives only in the handoff file, so shell quoting cannot corrupt it. The name comes first so that VS Code's auto-title very likely matches.
3. **Fallback:** if the command is refused or fails, or no new chat appears, print a ready-to-paste block: which file to attach and what to paste.
4. The old session prints "Handed off to #<N+1> → <file>" and stops.

The skill does not change terminal auto-approve settings. Users who add `code chat` to their own auto-approve list get unattended handoffs.

## 12. Session #N+1 start (continue mode)

1. Read the attached handoff file, then verify the current state.
2. Self-detect the model and compare it with the handoff file:
   - **Same model:** continue unattended with the carried-over baseline, calibration factor, mode and criteria list.
   - **Different or unclear model:** blocker. Ask for the model, context size and baseline.
3. Work the next scope with the configured dispatcher.

## 13. Next scope and standing instructions

- **Who writes the next scope:** the outgoing session.
- **What it may contain:** only items from the criteria list that are not yet met, plus red-state fixes. Work outside the criteria list is a blocker.
- **Standing instructions:** anything the user says that should outlast the current session (e.g. "tests before refactors", a mode switch). They are carried forward in every handoff file.

## 14. Done and blockers

**Done:**

1. When every criteria-list item is met and the work is green on localhost, the orchestrator proposes done.
2. It writes the **completion file**, `<sessions-folder>/<name-slug>-done.md`, containing:
   - what was done;
   - the criteria list with evidence;
   - how to verify;
   - **Suggested follow-ups:** retro findings and friction offers from Smart Focus delegation.
3. It does not launch another session, and waits for the user.
4. If the user names something missing, work continues in the same session under the normal dispatch checks.

**Blockers.** The relay halts and asks the user instead of continuing or handing off when:

- the next step would touch a non-localhost environment;
- there is a decision only the user can make;
- the red state persists: the same failures after two natural breaks in a row;
- the model changed or is unknown;
- the dispatcher is missing;
- work outside the criteria list is needed.

## 15. Resume

`/smart-focus resume [name]`:

1. Find the latest handoff file of the relay in `<sessions-folder>`.
2. Inspect `git status` and `git diff` since then, and run the tests.
3. Show a mini-kickoff summary (intent, current state, mode, model), which the user confirms.
4. Continue as session #N+1.

## 16. Dispatchers

| `dispatcher` | Behaviour |
|---|---|
| `chief-of-staff` (default) | Locate `chief-of-staff/SKILL.md` in `~/.copilot/skills/`, `~/.agents/skills/` or `~/.claude/skills/`, read it, and follow it. This works in the Copilot harness wherever it is installed, despite its `disable-model-invocation`, because the user chose it explicitly. |
| `smart-focus-delegation` (experimental) | See below. |
| `native` | The orchestrator plans and dispatches with Copilot's native `task` tool. |

All dispatchers are subject to the same dispatch checks, dispatch rounds and natural breaks.

**Smart Focus delegation (experimental)**, adapted from `chief-of-staff`:

- **Delegate:**
  - fresh-context sub-agents;
  - briefs made of context pointers rather than retyped material;
  - results reported outcome-first.
- **Relay-aware briefs:** every brief carries:
  - the localhost rule;
  - the criteria-list items it addresses;
  - a report budget: at most the small-sub-task size, with details written to files and referenced by path.
- **Remember:** a dated wiki at the config's `wiki` location:
  - look for an existing shared wiki first;
  - `index.md` plus one page per topic;
  - ingest / query / lint;
  - "write history, not the present": every claim dated or tied to a commit.

  Wiki writes count in the ledger.
- **Retro and friction:** collected into the completion file's Suggested follow-ups, never asked mid-relay.
- **Not included:** large-work procedures (`to-spec` → `to-tickets` → publish → `implement-spec`) and recurring jobs.
