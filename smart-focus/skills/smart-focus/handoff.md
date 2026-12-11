# Handoff and completion

## Handoff

Use this when [running.md](running.md) tells you to hand off.

### 1. Write the handoff file

Write `<sessions-folder><name-slug>-<N>.md`, where `<N>` is **your** session number. `<name-slug>` is the session name in lower case, with spaces turned into `-` and no `#`.

Use exactly this structure:

````
> This is a smart-focus relay handoff. If smart-focus isn't active, read and follow `<absolute path of this skill folder>/SKILL.md` in continue mode first.

# [<Session name>] #<N> → #<N+1>

Written <YYYY-MM-DD HH:MM, local time>. Every claim below was true then and may have moved on: check the working tree, branches, tests and issues before acting on it.

## Relay state

| Key | Value |
|---|---|
| smart-focus | v0.1.0 |
| Session | <Session name> #<N> (next: #<N+1>) |
| Mode | <mode> |
| Model | <model> |
| Context size / band | <size> / <lower>–<upper> |
| Baseline | <tokens> |
| Calibration factor | <factor> |
| Ledger at handoff | ~<tokens> |
| Dispatcher | <dispatcher> (experimental, if smart-focus-delegation) |

## Criteria list

- ✅ AC1 <text>
- ⬜ AC2 <text>

## State at handoff

<green, or red with the failing tests/checks by name>

## Next scope

<only unmet criteria items and red-state fixes; name the concrete first step>

## Standing instructions

- <each one, or "none">

## Summary

<what this session did and learned, with decisions and their reasons; point at specs, ADRs, issues, commits, diffs and wiki pages by path or URL instead of copying them>

## Suggested skills

- <skills the next session should use, and for what>
````

Writing rules:

- Redact API keys, passwords, tokens and personal data.
- Write every section for the next scope. Leave out history the next session won't need.

Done when: every section is filled, and the criteria list matches the one confirmed at kickoff, with the current ✅/⬜ status.

### 2. Launch session #N+1

Run this in the terminal:

```powershell
code chat -r -m agent -a '<absolute path of the handoff file>' '[<Session name> #<N+1>] Read and follow <absolute path of this skill folder>/SKILL.md (continue mode) using the attached handoff file. <config Prompt 2, {dispatcher} filled>'
```

- **Quoting:** quote every argument in single quotes and double any `'` inside them (PowerShell). In bash or zsh, close and reopen the quote around it as `'\''`.
- **What goes in the launch prompt:** only the fixed text above. The next scope lives in the handoff file alone.
- **Approval:** the user may have to approve the command. The skill never changes their auto-approve settings.

### 3. Hand over

Then print, whether the command succeeded or not:

```
Handed off to #<N+1> → <handoff file path>
If no new chat opened: start a new agent chat, attach <handoff file path>, and send:
[<Session name> #<N+1>] Read and follow <absolute path of this skill folder>/SKILL.md (continue mode) using the attached handoff file. <Prompt 2>
```

Stop. This session's work is over.

## Completion

Use this when every criteria-list item is ✅ and the work is green.

1. **Write the completion file.** Write `<sessions-folder><name-slug>-done.md` with these sections:
   - the timestamp line;
   - the relay state table;
   - the **criteria list** with evidence per item: test names, files, commands;
   - **How to verify:** commands the user can run on localhost;
   - **What changed:** files and areas, by path;
   - **Suggested follow-ups:** retro findings, friction offers, and anything left outside the criteria list.
2. **Propose done.** Tell the user the task looks complete and point at the completion file. Don't launch another session.
3. **Wait.** If the user names something missing, add it to the criteria list, mark it ⬜, and continue the work loop in this session.

Done when: the user confirms done, or has named what's missing.
