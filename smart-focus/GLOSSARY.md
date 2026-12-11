# smart-focus

A VS Code Copilot skill that keeps a long-running task out of the dumb zone by handing work off from one chat session to a fresh one before the orchestrator's context grows too large.

## Language

### Sessions

**Relay**:
The chain of sessions that together carry one task from start to completion.
_Avoid_: chain, run, loop

**Session**:
One chat in a relay, named "[Session name] #N", where N counts up from 1.
_Avoid_: leg, chat, conversation

**Handoff**:
The move from session #N to session #N+1, including writing the handoff file and launching the next session.
_Avoid_: break, restart

**Handoff file**:
The document in docs/sessions that a session writes at handoff and the next session starts from.
_Avoid_: summary, notes

**Completion file**:
The final document in docs/sessions written when the orchestrator proposes the task as done.

**Kickoff**:
The single exchange at the start of session #1 in which the user confirms the session name, model, baseline, mode and criteria list.
_Avoid_: setup, onboarding

**Criteria list**:
The task's acceptance criteria as confirmed at kickoff, frozen for the whole relay and carried with done/not-done status in every handoff file.
_Avoid_: AC list, requirements, checklist

**Resume**:
Starting the next session of an interrupted relay by hand, from its latest handoff file plus the current working tree and test results, confirmed by the user before work continues.
_Avoid_: restart, recover

**Next scope**:
The part of the task's remaining acceptance criteria that the next session should focus on, chosen by the outgoing session.
_Avoid_: next step, focus

**Standing instructions**:
Notes from the user that every following session must honour, carried forward through every handoff file.

**Blocker**:
A situation in which the relay halts and asks the user instead of handing off or continuing.

### Context control

**Orchestrator**:
The main chat session that runs the task and dispatches sub-agents via chief-of-staff; the only context whose size smart-focus watches.
_Avoid_: main agent, parent

**Dispatcher**:
The way the orchestrator plans and hands work to sub-agents in a relay: chief-of-staff, Smart Focus delegation, or native.
_Avoid_: delegator, orchestration skill

**Smart Focus delegation**:
smart-focus's own experimental dispatcher, adapted from chief-of-staff's way of delegating for use inside a relay.

**Native dispatch**:
The fallback dispatcher: the orchestrator hands work to Copilot's built-in sub-agents with no delegation skill guiding it.
_Avoid_: plain sub-agents

**Sub-agent**:
A worker dispatched by the orchestrator with its own separate context; only its result enters the orchestrator's context.
_Avoid_: child session, worker session

**Dumb zone**:
The region of context fullness where the model's output quality noticeably degrades.

**Model**:
The language model selected in the Copilot model picker (e.g. Claude Sonnet, GPT-x); what smart-focus detects to choose thresholds.
_Avoid_: agent, harness

**Mode**:
A named strictness profile (very strict, strict, normal, loose) that sets the handoff threshold for each model.
_Avoid_: level, profile

**Context size**:
The context window Copilot gives the selected model (e.g. 200K, ~1M), confirmed by the user at kickoff; it selects the threshold band.
_Avoid_: window, max tokens

**Threshold band**:
The token range, in Copilot's own token terms, set by context size (with exceptions for some model families), inside which the orchestrator works toward a handoff; bounded by a lower and an upper threshold. Modes differ in how they act on the band, not in the band itself.
_Avoid_: limit, cap, handoff threshold

**Very-strict trigger**:
The fraction of the lower threshold (90% unless the project sets otherwise) at which very strict mode starts working toward a handoff.

**Hard stop**:
Handing off at the upper threshold regardless of where the work stands; applies in every mode except loose.

**Token ledger**:
The orchestrator's running estimate of its own context size: a per-model baseline plus the approximate size of everything that has entered the context.
_Avoid_: token counter, usage meter

**Baseline**:
The tokens already in context at the start of a fresh chat (system prompt, tool definitions), read by the user from Copilot's context indicator at the start of session #1 and reused by every later session.

**Small sub-task**:
A sub-task whose expected result adds at most one third of the threshold band's width (upper minus lower) to the token ledger.
_Avoid_: quick task, minor task

**Calibration factor**:
The ratio between Copilot's real token count, as reported by the user, and the token ledger's estimate; it corrects later estimates and is carried forward through handoffs.

**Dispatch check**:
The comparison of the token ledger against the threshold band, made only just before dispatching the next sub-agent.

**Dispatch round**:
One batch of sub-agents dispatched together by the orchestrator, complete when every one of them has returned.
_Avoid_: wave, batch

**Natural break**:
A completed dispatch round whose work is green on localhost — or, if it was red, after one fix round has been tried, whatever its outcome.
_Avoid_: checkpoint, stopping point
