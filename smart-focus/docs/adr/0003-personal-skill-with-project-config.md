# A generic personal skill plus a per-project config file

smart-focus is installed per developer in `~/.copilot/skills/smart-focus/`, linked from a shared team repo by `install.ps1`, rather than living in each project's `.github/skills/`. This is because the user and their team want it in every project. Everything project-specific goes in `.github/smart-focus.md`: prompts, dispatcher, default mode, very-strict trigger, sessions-in-git, wiki, and band overrides. The skill creates that file from defaults on first run and asks the user to confirm it, so every project's rules end up explicit and committed.

## Considered Options

- **A repo skill (`.github/skills/smart-focus/`).** Simpler for one project, but it has to be copied into every repo and keeps drifting.
- **A personal skill with built-in defaults and no project file.** Rejected because projects without chief-of-staff or with different environment rules would silently get the wrong instructions.

## Consequences

There are two places to maintain. Teammates' skill versions can differ, so the version is shown at kickoff and written into every handoff file.
