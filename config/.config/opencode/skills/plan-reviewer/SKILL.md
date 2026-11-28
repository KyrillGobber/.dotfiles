---
name: plan-reviewer
description: Audit a saved plan, triage findings, then check feasibility. Defaults to GPT-6.2 Sol for audit and Claude Code Opus 5.5 for feasibility; either reviewer can be overridden.
---

Architect owns the plan and the discussion. The reviewers inspect the repo
read-only; neither edits the plan or implements anything. Run the stages in order.
Read the saved plan, identify the revision and project root, and ask for the path
if ambiguous. Keep each reviewed revision fixed while its reviewer is working.

## Reviewer selection

Default audit: `explore` with `openai/gpt-6.2-sol`. Default feasibility:
Claude Code Opus 5.5 via Herdr. Use these without asking unless the user names
a different reviewer. Honor overrides in the invocation or later in the conversation
for this review only. Change only the named role; keep its brief and stage order.
If the role is unclear, ask which check they mean.

Resolve a requested OpenCode model with the models tool and use its exact ID with
`explore` (or the requested agent if permitted). For a requested Claude Code
reviewer use the Herdr procedure below with the selected model and stage brief.
Do not start Herdr for an OpenCode reviewer. If a selection is unavailable or
not permitted, say so and ask what to use; never silently substitute.

Apply a change to a pending stage before dispatch. If the user replaces an
already dispatched reviewer, run the replacement against the current revision,
label prior results as superseded, and don't count late output as the replacement's
verdict. If a replacement audit changes the plan, recheck feasibility on that
revision. Attribute findings to the reviewers actually used.

## 1. Audit the plan

Launch the selected auditor. Give it the plan
path and revision, project root, agreed goals, decisions, exclusions, and relevant
code paths. Use this brief:

> Find holes in this plan and missing acceptance criteria. Trace the agreed
> behavior through the actual code and tests. Where could an implementation
> follow the plan as written, pass every listed check, and still miss the goal?
> For each distinct gap, cite the plan section and evidence, give a concrete
> failure example, and propose the smallest correction or an observable
> acceptance check. Flag anything that requires a product decision. Stay within
> scope; distinguish a real gap from a nice-to-have. If clean, say so.

## 2. Architect checks, fixes, and reports

Check each finding against the repo and the user's decisions. Apply material,
supported corrections to the **plan**, including testable criteria. Don't turn
a reviewer's preference into a requirement. If a fix requires a new decision,
ask the user rather than guessing. Only edit an authorized plan file; if the
path isn't writable, agree on a writable copy before sending a revised plan on.

**Report back before starting the feasibility check**, even if nothing changed. Account for every
distinct finding: **fixed** (what changed and where), **not taken/deferred**
(why), or **needs your decision** (options and recommendation). Group duplicates.
Resolve material open decisions with the user, save any resulting changes, and
read back the exact plan that the implementer would receive.

## 3. Check feasibility on the revised plan

Send the selected feasibility reviewer the revised plan path/revision, project
root, and the implementer brief below.

**Claude Code dispatch (only for a Claude Code selection):** Check
`test "${HERDR_ENV:-}" = 1`; if false, report the selected check is unavailable. Inside Herdr,
load `herdr --skill` once, confirm installed syntax and integration availability,
and create a `--no-focus` sibling pane in this project/tab. Use its returned pane
ID and a unique name; do not reuse another person's agent. Start in plan mode
(default feasibility example; adapt the model and label for overrides):

```sh
herdr agent start <name> --kind claude --pane <pane-id> -- --model opus --permission-mode plan --name <feature>-feasibility
```

Verify the selected model/version from startup output. Verify delivery with a
no-tools `REVIEW_READY` ping. Send the stage brief, plan path/revision and project
root via `agent prompt ... --wait --timeout ...`.
Background long waits, await notifications, and read the named agent's response
via `agent read --source recent-unwrapped`. On timeout inspect before resending.
Report startup or retrieval failures as unchecked, never as a clean review.

> You are the prospective implementer. Read this plan and inspect the repo as
> needed. Is anything **unbuildable or ambiguous**? Name the exact step you
> cannot carry out, the missing prerequisite, or two plausible interpretations
> that would produce materially different behavior. Cite evidence and state
> the smallest clarification or decision that would unblock you. Routine choices
> delegated to the implementer are not ambiguities. This is not a correctness
> audit: do not re-grade acceptance coverage, suggest redesigns, or implement.
> If nothing blocks you, say “Buildable as written.”

## 4. Reopen the conversation on feasibility findings

Bring each feasibility finding back to the user. Explain what the reviewer couldn't
build or would have to guess, check it against the code, and give a recommendation.
If the plan already answers it, show where; otherwise use the question tool to
discuss the highest-impact ambiguity first. Wait for the user's answer before
changing scope or behavior. Revise the plan with the agreed decisions and ask
the selected feasibility reviewer to recheck the affected steps. Keep unresolved items visible.
If clean, report the reviewed revision, plan path, and feasibility verdict.
Review ends with the user; it does not start implementation.
