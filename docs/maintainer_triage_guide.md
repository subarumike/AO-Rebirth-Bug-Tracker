# Maintainer Triage Guide

The public issue forms are intentionally simple. Reporters should not need Git, code knowledge, database knowledge, packet names, internal IDs, or reverse-engineering terms. Maintainers can translate plain reports into internal labels, fields, and follow-up tasks after the issue is submitted.

## First Pass

For each new report:

1. Confirm the issue type matches the report.
2. Add or correct area labels.
3. Keep `status:new` until someone has read and sorted it.
4. Move to `status:needs-info` if the report cannot be checked without more details.
5. Move to `status:confirmed` when another maintainer or tester can reproduce or verify it.
6. Move to `status:investigating` when someone is actively tracing the cause.
7. Move to `status:ready-for-fix` when the problem is understood well enough to implement.
8. Move to `status:fixed` after the fix lands and has been checked.

## Recommended Labels

Area labels:

- `area:gameplay`
- `area:vendor`
- `area:world`
- `area:client`
- `area:launcher`
- `area:database`
- `area:research`

Status labels:

- `status:new`
- `status:needs-info`
- `status:confirmed`
- `status:investigating`
- `status:ready-for-fix`
- `status:fixed`

Severity labels:

- `severity:blocker`
- `severity:major`
- `severity:minor`

## Translating User Reports

Use the reporter's plain-language answers to choose internal labels:

| User report says | Suggested labels |
| --- | --- |
| Broken quest, combat, interaction, skill, item use, or NPC behavior | `area:gameplay` |
| Empty shop, wrong shop items, odd prices, cannot buy, cannot sell | `area:vendor` |
| Missing NPC, door, object, spawn, sign, mission marker, or placement problem | `area:world` |
| Crash, rendering problem, UI problem, or game window issue | `area:client` |
| Launcher does not open, update, patch, log in, or start the game | `area:launcher` |
| Data mismatch, missing records, bad migration, or storage-backed content issue | `area:database` |
| Old screenshots, archive links, forum posts, memories, or source comparisons | `area:research` |

Severity guidance:

| Impact | Suggested severity |
| --- | --- |
| Prevents login, launch, character access, or broad playtesting | `severity:blocker` |
| Blocks a quest, progression path, major system, or common play action | `severity:major` |
| Visual issue, typo, small mismatch, rare edge case, or workaround exists | `severity:minor` |

## Internal Fields Maintainers May Add

Add these in a maintainer comment, project field, or linked internal task when they are known. Do not require public reporters to provide them.

- `playfield`
- `coordinates`
- `statel ID`
- `template ID`
- `vendor template`
- `packet/message ID`
- `source file/function`
- `database table`
- `validation result`

## Suggested Triage Comment

When a report needs more information, keep the request friendly and specific:

> Thanks for the report. Could you add the area name and tell us whether it happens every time or only sometimes? A screenshot would also help if it is easy to capture.

When converting a report into internal work, add a short maintainer note:

> Triage note: confirmed in testing. Internal tracking added: playfield, coordinates, likely data source, and validation result.

## Closing Guidance

Close an issue when the problem is fixed, a duplicate has been linked, or the report cannot be checked after reasonable follow-up. If closing because more information is missing, explain what would allow the issue to be reopened.

