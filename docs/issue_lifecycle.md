# Issue Lifecycle

This is the official lifecycle for AO Rebirth / Preservation bug reports.

Each issue should move through these states as it becomes clearer, more verified, and eventually fixed or closed.

## `status:new`

Use this for newly submitted reports that have not been sorted yet.

Example:

```text
A player reports that a shop is empty. No moderator has checked the report yet.
```

What happens next:

- Read the report.
- Check whether the issue has enough detail.
- Add area and evidence labels if obvious.

## `status:needs-info`

Use this when the report needs more details before anyone can check it.

Example:

```text
A player says "mission broken" but does not say where the mission was or what happened.
```

What happens next:

- Ask a clear follow-up question.
- Keep the issue open while waiting.
- Move it forward if the reporter adds enough detail.

## `status:confirmed`

Use this when the issue has been reproduced, verified, or accepted as a real finding.

Example:

```text
Two testers confirm that the same vendor shop opens with an empty item list.
```

What happens next:

- Add the best area label.
- Add evidence labels if helpful.
- Escalate to a maintainer if it needs deeper investigation.

## `status:investigating`

Use this when a maintainer is actively checking the cause.

Example:

```text
A maintainer is comparing the report against internal data and tester notes.
```

What happens next:

- Keep public comments short and useful.
- Avoid guessing at the cause.
- Add maintainer notes where the project tracks them.

## `status:ready-for-fix`

Use this when the problem is understood well enough for fix work to begin.

Example:

```text
Maintainers know which shop list needs correction and what the expected result should be.
```

What happens next:

- Assign or queue the fix work if the project uses assignments.
- Keep the issue open.
- Move to testing after the fix is made.

## `status:fixed`

Use this when a fix or correction has been made.

Example:

```text
The missing NPC now appears in the expected place during testing.
```

What happens next:

- Ask for retesting if needed.
- Close the issue after the fix is confirmed or no more follow-up is needed.

## `closed`

Use this when the issue no longer needs active tracking.

Examples:

```text
The issue was fixed and confirmed.
```

```text
The issue is a duplicate of another report and has been linked there.
```

```text
The report cannot be checked after reasonable follow-up.
```

Closed issues can be reopened if new information shows the problem still exists.

