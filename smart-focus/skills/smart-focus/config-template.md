# Project config template

On first run in a project, write this to `.github/smart-focus.md`, after the user confirms it ([kickoff.md](kickoff.md) step 1). Everything between the two `~~~` lines is the file.

~~~markdown
---
smart-focus-config: 1
sessions-folder: docs/sessions/
sessions-in-git: completion-only   # no | completion-only | all  (smart-focus never commits)
dispatcher: chief-of-staff         # chief-of-staff | smart-focus-delegation | native
default-mode: strict               # very-strict | strict | normal | loose
very-strict-trigger: 90%           # very strict works toward a handoff from this share of the lower threshold
wiki:                              # wiki folder for smart-focus-delegation, e.g. docs/wiki/
bands: {}                          # optional overrides by context size, e.g. { "200K": "70000-110000" }
---

# smart-focus config

## Prompt 0

To perform the selected task, use sub-agents with {dispatcher}. Make sure to only work on localhost and not change any other environment until I tell you so.

## Prompt 2

Restart work using handoff file. Make sure to use sub-agents to perform tasks with {dispatcher}. Make sure to only work on localhost and not change any other environment until I tell you so.
~~~

`{dispatcher}` is filled in when a prompt is used:

| `dispatcher` | Filled in as |
|---|---|
| `chief-of-staff` | the chief-of-staff skill |
| `smart-focus-delegation` | Smart Focus delegation (experimental) |
| `native` | Copilot's built-in sub-agents |
