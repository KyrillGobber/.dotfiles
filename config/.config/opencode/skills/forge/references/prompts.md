# Forge Delegation Templates (Optional)

Replace brackets with concrete task details; omit unrelated history.

## Opus implementation

```text
Implement [scope] in [directory].
Requirements: [behavior, edge cases, auth].
Scope: [files/tests].
Contracts: [exports, types, null/omission, validation, errors].
Preserve/exclude: [existing user work].
Read applicable instructions/skills; use required editing tools. Coordinate
contract/ownership changes first. Never inspect credentials or expose secrets.
Run [focused checks]; coordinator owns [integration checks].
Return changed files, behavior, actual checks/results, blockers.
```

## Sol review

```text
Read-only review of [task] in [directory].
Requirements: [behavior/invariants].
Scope: [completed modified/new/untracked files].
Relevant context/callers: [paths]. Exclude: [user/unfinished work].
Inspect actual code/callers. Report introduced actionable defects with severity,
file/line, failure evidence, remedy; otherwise "No actionable findings".
Separate material defects from lower-impact findings. Do not fix either.
No edits, plans, secrets, mutating commands, speculation, or cosmetic nits.
State unreviewed scope and checks actually run.
```

## Fix / re-review

- Opus: Fix only [confirmed important finding/evidence] in [owned files]; preserve [contracts].
  Expected: [criteria]. Add warranted regression check; report fix/checks.
- Sol: Recheck [finding] after [fix/files/check], read-only. Confirm resolution
  and any newly introduced defect; avoid unrelated repeat review.
