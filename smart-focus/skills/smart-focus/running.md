# Running a session

The work loop:

1. Dispatch a round of sub-agents.
2. Wait for all of them to return.
3. Update the ledger.
4. Print the status line.
5. Run the dispatch check before the next round.

This repeats until the check sends you to hand off or to propose done.

## Token ledger

The ledger is your running estimate of your own context, in Copilot's token terms.

- **Start:**
  - session #1: the indicator figure from kickoff;
  - later sessions: baseline + the launch prompt + the handoff file.
- **Add** everything that enters your context:
  - sub-agent reports;
  - your own file reads and tool or terminal outputs;
  - user messages;
  - your own messages;
  - wiki writes.

  Estimate each at about characters ÷ 4 (roughly 10 tokens per line of code), then multiply by the **calibration factor**.
- **Recalibrate** whenever the user gives the real figure, e.g. "indicator shows 61k":
  1. new factor = old factor × real ÷ ledger;
  2. set the ledger to the real figure;
  3. show `recalibrated` in the next status line.

  Never ask the user for the figure.

### Status line

Print it after every dispatch round, and whenever the dispatch check changes what you do next:

```
📊 #2 · ~96k / band 80–120k (strict, Claude Sonnet 4.6) · AC 2/5 ✅ · green
```

Your latest status line is the ledger's record: read the figure back from it and add to it.

## Dispatch check

Before every dispatch, compare the ledger with the band ([bands.md](bands.md): lower L, upper U, midpoint M, trigger T). If sub-agents are still running when a threshold is crossed, wait for all of them to return before acting on it.

| Mode | Works toward a handoff from | Then | At or past U |
|---|---|---|---|
| very strict | T | Dispatch nothing new except a fix round. Hand off at the next **natural break**. | **Hard stop** |
| strict | L | Dispatch nothing new except a fix round. Hand off at the next natural break. | Hard stop |
| normal | L | Dispatch only **small sub-tasks** (expected report ≤ W/3), and only while the ledger ≤ M. Past M, dispatch nothing new, and hand off once running sub-agents return. | Hard stop |
| loose | L | Small sub-tasks are allowed, even past M, but head for the next natural break as soon as possible. | No ceiling. Add `⚠️ past the recommended <U>` to the status line, and hand off at the next natural break. |

**Hard stop:** dispatch nothing, not even a fix round. Once running sub-agents return, hand off and record the current green/red state.

Below the "works toward a handoff from" figure, dispatch freely.

## Natural break

A natural break is reached when:

1. every sub-agent of the current round has returned; and
2. you have run the project's build, tests and lint on localhost:
   - **Green:** that is a natural break.
   - **Red:** run **one fix round**. Afterwards it is a natural break, whatever the result: record any remaining failures for the handoff.

A hard stop overrides the fix round.

## Done

When every criteria-list item is ✅ and the work is green, follow [handoff.md § Completion](handoff.md#completion) instead of handing off.

## Blockers

On a blocker, halt. Send the user a brief (what happened, what you need from them) and wait.

- The next step touches a non-localhost environment: commit, push, deploy, remote database, or a write to DevOps or an issue tracker.
- A decision only the user can make.
- **Persistent red:** the same failures at two natural breaks in a row.
- The model has changed or is unclear.
- The configured dispatcher is missing.
- Work outside the criteria list is needed.

After the user answers, continue. Anything durable they said becomes a standing instruction.

## Standing instructions

Whatever the user says that should outlast this session joins the **standing instructions**, which are carried in every handoff file. Examples: "switch to very strict", "tests before refactors". A mode switch applies from the next dispatch check.

## Dispatchers

The config's `dispatcher` decides how you plan and brief sub-agents. Whichever is used, the rules in this file (dispatch check, rounds, natural break, blockers) take precedence over the dispatcher's own.

- **`chief-of-staff`:** look for `chief-of-staff/SKILL.md` under `~/.copilot/skills/`, `~/.agents/skills/` and `~/.claude/skills/`, and take the first match. Read it and follow it. The user chose it explicitly in the config, so its `disable-model-invocation` setting doesn't stop you reading it. Any of its steps that would publish or push is a blocker. If it isn't found anywhere, that's a blocker: offer `smart-focus-delegation` or `native`.
- **`smart-focus-delegation`** (experimental): follow [delegation.md](delegation.md). Show "(experimental)" next to it in the status line at kickoff and in handoff files.
- **`native`:** dispatch with Copilot's built-in sub-agent tool. Brief each sub-agent with:
  - the goal;
  - the criteria items it serves;
  - pointers to files, specs and issues rather than pasted content;
  - the scope;
  - "localhost only".

  Ask for an outcome-first report.
