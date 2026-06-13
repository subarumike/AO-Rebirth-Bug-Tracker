# Moderator Workflow

This guide explains how community moderators should handle GitHub issues. It is written for volunteers who help organize reports, not for developers.

The main goal is simple: keep reports clear, kind, and easy for maintainers to act on.

## New Issue Arrives

1. Read the report fully.
2. Check whether the issue form matches the problem.
3. Check whether the report has enough detail to understand the problem.
4. Add or confirm the best labels if you have permission.
5. Leave the issue open unless it is clearly a duplicate, unsafe, spam, or outside the tracker.

Look for these basics:

- What happened?
- Where did it happen?
- Can the reporter make it happen again?
- Is there a screenshot, video, log, or clear description?

If the report is clear, thank the reporter and mark it as confirmed only after someone can verify it.

## Duplicate Report

A duplicate means the same problem is already tracked in another issue.

What to do:

1. Find the existing issue.
2. Comment with the duplicate response template.
3. Link to the existing issue.
4. Add the `duplicate` label if you have permission.
5. Close the duplicate issue.

Be polite. Duplicate reports are not bad. They help show that more than one person saw the same problem.

## Missing Information

Use this when a report is too vague to check.

What to do:

1. Comment with the needs-more-info response template.
2. Ask for only the details needed to move forward.
3. Add `status:needs-info` if you have permission.
4. Leave the issue open while waiting.

Useful follow-up questions:

- Where did this happen?
- What were you doing right before it happened?
- Can you make it happen again?
- Can you add a screenshot or video?
- What launcher or client screen were you on?

Do not overwhelm the reporter with too many questions at once.

## Confirmed Issue

An issue is confirmed when a moderator, tester, or maintainer can reproduce it or verify that the report is real.

What to do:

1. Comment with the confirmed response template.
2. Add `status:confirmed` if you have permission.
3. Add the best area label if it is missing.
4. Add evidence labels if the report includes screenshots, videos, logs, or other proof.

Examples:

- A tester sees the same shop problem.
- A screenshot clearly shows the missing object.
- A launcher error is shown in a log or screenshot.

## Escalation to Maintainer

Escalate when the issue needs someone with deeper project access.

Escalate when:

- The issue blocks playtesting.
- The issue affects login, patching, or launching.
- The report includes private or sensitive information.
- The issue may require internal IDs, data checks, packet review, or code review.
- Several players report the same problem.
- A moderator is unsure how to label or close the report.

What to do:

1. Leave a short comment summarizing what is known.
2. Add `status:investigating` only if a maintainer is actively looking.
3. Mention or assign the maintainer if the project uses assignments.
4. Do not guess at the technical cause in public.

## Fixed Issue

Use this when a maintainer says the problem has been fixed or a test confirms the fix.

What to do:

1. Comment with the fixed response template.
2. Add `status:fixed` if you have permission.
3. Ask for a retest only if the fix still needs player confirmation.
4. Close the issue when no more follow-up is needed.

If the reporter says the problem still happens, reopen the issue or ask a maintainer to review it.

## Closure

Close an issue when:

- It is fixed.
- It is a duplicate and linked to the main issue.
- It is spam or unsafe.
- It is outside the tracker scope.
- The report cannot be checked after reasonable follow-up.

When closing, leave a short reason. Good closure comments are calm, clear, and easy to understand.

Examples:

- "Closing as a duplicate of #12 so updates stay in one place."
- "Closing because this has been fixed and confirmed in testing."
- "Closing for now because we do not have enough information to reproduce it. We can reopen if more details are added."

