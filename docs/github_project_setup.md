# GitHub Project Setup

This guide explains how to put the AO Rebirth / Preservation bug tracker on GitHub and create a project board for maintainer triage.

## Create the GitHub Repository

1. Sign in to GitHub.
2. Click the **+** button in the top-right corner.
3. Choose **New repository**.
4. Enter a repository name, such as `ao-rebirth-preservation-tracker`.
5. Add a short description, such as `Community bug tracker for AO Rebirth / Preservation`.
6. Choose whether the repository should be public or private.
7. Do not add a README, `.gitignore`, or license if you plan to push this local folder as-is.
8. Click **Create repository**.

After GitHub creates the repository, leave the page open. It will show the repository URL you need for pushing.

## Push This Local Folder to GitHub

From `D:/Ao Rebirth Bug Tracker`, run these commands in a terminal.

Replace `YOUR-USER-OR-ORG` and `YOUR-REPO-NAME` with the GitHub owner and repository name.

```powershell
git status
git add .
git commit -m "Add community bug tracker setup"
git branch -M main
git remote add origin https://github.com/YOUR-USER-OR-ORG/YOUR-REPO-NAME.git
git push -u origin main
```

If `git remote add origin` says the remote already exists, check it with:

```powershell
git remote -v
```

If the remote is wrong, update it with:

```powershell
git remote set-url origin https://github.com/YOUR-USER-OR-ORG/YOUR-REPO-NAME.git
```

## Enable Issues

1. Open the repository on GitHub.
2. Click **Settings**.
3. Open the general repository settings.
4. Find **Features**.
5. Make sure **Issues** is checked.
6. Save changes if GitHub asks you to save.

After Issues are enabled, click the **Issues** tab and then **New issue**. The AO Rebirth / Preservation issue forms should appear.

## Create the Project Board

Create a GitHub Project named:

```text
AO Rebirth Preservation Tracker
```

Recommended setup:

1. Open GitHub.
2. Go to the organization or user account that owns the repository.
3. Open **Projects**.
4. Click **New project**.
5. Choose a board-style project or create a new project and add a board view.
6. Name it `AO Rebirth Preservation Tracker`.
7. Link the project to the repository if GitHub prompts for a repository connection.

## Recommended Board Columns

Use these columns as the main triage flow:

- `New`
- `Needs Info`
- `Confirmed`
- `Investigating`
- `Ready For Fix`
- `Fix In Progress`
- `Needs Testing`
- `Fixed`
- `Closed`

In newer GitHub Projects, board columns usually come from a single-select field such as `Status`. If so, create these as `Status` field options, then group the board by `Status`.

## Recommended Project Fields

Create these fields to help maintainers sort and verify reports:

- `Area`
- `Severity`
- `Status`
- `Evidence Type`
- `Playfield`
- `Coordinates`
- `Internal ID Notes`
- `Validation Result`

Suggested field types:

| Field | Suggested type | Purpose |
| --- | --- | --- |
| `Area` | Single select | Gameplay, vendor, world, client, launcher, database, or research. |
| `Severity` | Single select | Blocker, major, or minor. |
| `Status` | Single select | Matches the project board columns. |
| `Evidence Type` | Single select | Screenshot, video, log, live client, database, or packet capture. |
| `Playfield` | Text | Internal or plain-language area name. |
| `Coordinates` | Text | Location details when maintainers know them. |
| `Internal ID Notes` | Text | Maintainer-only IDs, references, or investigation notes. |
| `Validation Result` | Text | What was checked and whether the report was confirmed. |

## Suggested Maintainer Flow

1. New issue arrives with `status:new`.
2. Maintainer checks whether the report has enough details.
3. If more details are needed, set `status:needs-info` and move the project item to `Needs Info`.
4. If the report can be reproduced or verified, set `status:confirmed`.
5. During investigation, set `status:investigating`.
6. When the fix path is clear, set `status:ready-for-fix`.
7. When work begins, move the project item to `Fix In Progress`.
8. After a fix lands, move it to `Needs Testing`.
9. After testing passes, set `status:fixed` and move it to `Fixed`.
10. Close the issue when no more follow-up is needed.

