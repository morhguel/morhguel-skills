# Kickoff (session #1)

Kickoff turns a task into a relay. It takes one confirmation of the project config (first run only), then one exchange with the user.

## 1. Project config

Read `.github/smart-focus.md`. If it exists, go to step 2.

If it is missing:

1. Draft it from [config-template.md](config-template.md).
2. If `dispatcher` is `smart-focus-delegation`, look for an existing shared wiki in the repo (e.g. `docs/wiki/`, `wiki/`, a folder with an `index.md` of linked pages). Propose it, or propose `docs/wiki/`, as `wiki`.
3. Draft the `.gitignore` lines that `sessions-in-git` needs:
   - `completion-only`: `<sessions-folder>*` and `!<sessions-folder>*-done.md`;
   - `no`: `<sessions-folder>`;
   - `all`: nothing.
4. Show the user the draft config and the `.gitignore` lines. Write both only after the user confirms. They may edit first.

Done when: `.github/smart-focus.md` exists with the content the user confirmed.

## 2. Gather

Work these out before asking anything:

- **Model:** your model's name, as your system prompt states it.
- **Session name:** default `<work item ID> <short title>`, taken from the task.
- **Mode default:** the first that applies of: the mode in the invocation argument, then the config's `default-mode`, then `strict`.
- **Criteria list:** the task's acceptance criteria, numbered `AC1…ACn`. Read them from whatever the task gave you: a work item (via any read-only tool you have), a file, a link, or pasted text. If the source has no explicit criteria, draft them from the task and say so.
- **Dispatcher:** the config's `dispatcher`, checked as in [running.md § Dispatchers](running.md#dispatchers).

## 3. Ask

Send one message, shaped like this:

```
smart-focus v0.1.0: kickoff
1. Session name: 1234 Login rate limit            (default; rename?)
2. Model: Claude Sonnet 4.6                       (detected; correct?)
3. Context size: ?                                (as Copilot gives this model, e.g. 200K)
4. Context indicator now: ? tokens                (hover the context ring in the chat input)
5. Mode (default: strict):
   - very strict: sharpest sessions, most handoffs
   - strict: the team default
   - normal: stretch a session a little; best when decisions are simple
   - loose: finish one logical unit even past the band; for complex decisions in a
     smaller project, quick jobs, or when splitting would cost more than it saves
6. Criteria list: AC1 …  AC2 …  AC3 …            (correct and complete?)
7. Dispatcher: chief-of-staff ✅ found             (or: not found, use smart-focus-delegation (experimental) or native?)
```

When the user answers:

- **Band:** take it from [bands.md](bands.md) for the confirmed context size and model. If the size isn't listed, say which listed size you used, e.g. "128K isn't listed, using the 100K band (40,000–60,000)".
- **Ledger:** set it to the indicator figure the user gave.
- **Baseline:** that figure minus your estimate of everything this chat added before the user read it (the task text, this skill's files you read, the config, and the kickoff message itself). Later sessions start from it.
- **Calibration factor:** 1.00.

Done when: every one of the 7 items is answered, and the band, ledger and baseline are set.

## 4. Start

1. Print the status line ([running.md § Status line](running.md#status-line)) as session #1.
2. Take the config's **Prompt 0**, with `{dispatcher}` filled in, as your instruction for the work.
3. Run the work loop ([running.md](running.md)).

## Resume

Use this when invoked as `/smart-focus resume [name]` after a relay was interrupted.

1. **Find the handoff file.** In the config's `sessions-folder`, find the relay's latest handoff file: `<name-slug>-<N>.md` with the highest N. If no name was given, use the newest one. If several relays fit, list them and ask.
2. **Read the evidence.** Read the handoff file. Run `git status`, `git diff` and the project's tests.
3. **Confirm in one message.** Send a mini-kickoff covering:
   - the next scope from the handoff file;
   - what changed since it was written (diff summary, green/red);
   - the mode;
   - your model compared with the recorded one.

   Ask the user to confirm. If the model differs, also ask for its context size and the current indicator figure, then reset the band, ledger and baseline as in step 3.
4. **Continue.** You are session #N+1. Continue as in [SKILL.md § Continue](SKILL.md#continue), step 4.

Done when: the user has confirmed and the status line shows #N+1.
