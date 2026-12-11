# Smart Focus delegation (experimental)

Adapted from the `chief-of-staff` skill in [mattpocock/skills](https://github.com/mattpocock/skills) (MIT, see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)) for use inside a relay. You **delegate** the work to sub-agents and **remember** what it taught you in a wiki. The relay rules in [running.md](running.md) take precedence over everything here.

## Delegate

Hand each piece of work to a sub-agent started with a fresh context. Your own context stays free for the user, the ledger and the wiki.

Each brief is made of **context pointers**: wiki pages, research notes, commits, issues and files. Point at material instead of retyping it. Every brief also states:

- **Goal and scope:** what to do, and what is already ruled out.
- **Criteria items:** which `ACn` items it serves.
- **Localhost only:** no commits, pushes, deploys or writes to remote systems. If one is needed, report it instead of doing it.
- **Report budget:** a report of at most W/3 tokens ([bands.md](bands.md)), outcome first. Details go into a file under the sessions folder, referenced by path.

When a report comes back, lead with the outcome and anything the user must decide. Add detail only when it changes what happens next.

## Remember

Keep memory in the **wiki** at the config's `wiki` path: a folder of interlinked markdown pages that outlives the relay. Knowledge that lives only in your context is lost at handoff. If there is an existing shared wiki, write into it and follow its conventions.

- `index.md` lists every page with a link and a one-line summary, grouped by category.
- Each other page covers one thing: a decision, a recurring problem, a subsystem, or a user preference. Link related pages.
- Sources (issues, PRs, transcripts, sub-agent reports) are cited, never copied in or edited.

Three operations keep the wiki useful:

- **Ingest:** when you learn something that will stay true (a decision, a user correction, a sub-agent's finding), update every page it touches, plus the index.
- **Query:** before a decision, and before briefing a sub-agent, read `index.md` and the pages it points to.
- **Lint:** once per relay, at completion, delegate a pass that looks for contradictions, orphan pages, missing links and claims that newer sources have overtaken.

Write history, not the present. Every claim carries a date ("On 2026-12-11, the team decided…") or the commit it was true at. When something changes, add a new dated claim and mark the old one superseded.

Wiki writes count toward the ledger.

## Retro and friction

Collect these as you go. Write them into the completion file's **Suggested follow-ups** and never ask about them mid-relay, so the relay never stops for them.

- **Retro:** for about one sub-agent in five, starting with those where something went wrong, note what went wrong and what would prevent it.
- **Friction:** when a task needed a workaround, a retry or hit a blocked step, note what change to the environment would have made it easier. That could be a narrower interface, a lint rule, a data source, or fixing a broken convention at its cause.
