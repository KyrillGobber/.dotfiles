---
name: Forge
description: "Use for implementation with the forge agent, @forge, or an explicit Claude Code Opus implementation and Sol review workflow."
---

# Forge

Current agent coordinates → Claude Code Opus 5.5 implements via Herdr →
GPT-6.2 Sol reviews read-only → Opus fixes confirmed important findings → verify.
Honor user overrides. Resolve OpenCode model IDs with the models tool, own
provider first; verify Claude's actual version. Never guess IDs or silently
substitute models.

Delegation is authorized within task scope, repository instructions, and
permissions. Never bypass Plan restrictions; request a switch to Build.

## 1. Scope the work

- Read applicable instructions/code; load relevant skills; record working-tree
  status. Exclude pre-existing modified/untracked work unless explicitly in scope.
- Clarify material ambiguity; decide minor details. Prepare a self-contained
  implementation brief: project directory, agreed plan, requirements, contracts,
  exclusions, acceptance criteria, and focused checks. Opus owns the edits;
  the coordinator owns integration checks. Optional [templates](references/prompts.md).

## 2. Implement with Opus

1. Check `test "${HERDR_ENV:-}" = 1`. If false, report implementation blocked;
   do not use another Herdr session or silently take over the edits.
2. Load `herdr --skill` once; follow installed help for syntax. Check
   `herdr integration status` and Claude availability.
3. Create a sibling pane in the current tab/project, layout-appropriate split,
   `--no-focus`. Use its returned ID and a unique agent name; no unsolicited
   workspace/worktree creation or reuse of someone else's agent.
4. After confirming syntax:
   ```bash
   herdr agent start <name> --kind claude --pane <pane-id> -- --model opus --name <task>-implement
   ```
   Confirm Opus 5.5 in startup output; correct alias mismatches with a verified ID.
5. Send the implementation brief via `agent prompt ... --wait --timeout ...`.
   Use normal edit approvals. Await background completion notifications and read
   the result with `agent read --source recent-unwrapped`. Confirm the changes
   in the working tree before requesting review. On timeout, inspect the named
   agent before resending work.

For failures/stalls, read [troubleshooting](references/herdr-troubleshooting.md).
Report problems; do not repair global configuration without permission.

## 3. Review with Sol

- Launch the `reviewer` subagent with the resolved GPT-6.2 Sol model
  (default `openai/gpt-6.2-sol`). Give it the agreed requirements and acceptance
  criteria, relevant callers, and completed modified/new/untracked files;
  `git diff` alone misses new files. Identify excluded pre-existing work.
- Require introduced actionable defects: severity, file/line, evidence/failure
  scenario, remedy; otherwise explicit clean verdict. No edits, plans, secrets,
  mutating commands, speculative improvements, or cosmetic nits.
- For data changes check auth, atomicity, untouched fields, null/clear/no-op,
  and filtering before pagination/row caps.

## 4. Fix, verify, report

- The coordinator checks each finding against the code and agreed behavior. Send
  candidate fixes to the same Opus agent with Sol's evidence and the expected behavior.
  Before editing, Opus independently checks whether this change causes the failure
  in a supported use case and whether its impact warrants a fix.
- Fix confirmed important defects (e.g. a broken acceptance criterion, user-visible
  regression, authorization flaw, or data loss). Add a regression test when warranted.
  If a finding is irrelevant, unsupported, or low-impact, leave it untouched and
  tell the coordinator why.
- If Opus is unsure whether a finding applies, warrants a fix, or requires a change
  in intended behavior, leave it untouched. Send the coordinator the evidence and
  the specific question. The coordinator asks the user and waits for their answer
  before authorizing edits for that finding. Independent confirmed fixes can proceed.
- Sol rechecks substantial fixes; inspect small fixes and run
  focused regression checks.
- Run required integrated tests/typecheck/build; isolate or roll back DB checks.
  Repeat only for changes, failures, or unresolved concerns. Inspect final diff
  for unintended changes, whitespace, and outstanding findings.
- Report changes, checks actually run, Sol's review status, and two distinct lists:
  **Fixed** (confirmed important findings and their fixes) and **Not fixed**
  (remaining findings with the reason: lower impact, unsupported, blocked, or
  needs a decision). Include relevant deployment steps and unresolved blockers.
