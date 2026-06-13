# Maintainer Quick Start

This guide is for maintainers who want the simplest path to get the tracker ready.

## 1. Open PowerShell in This Folder

1. Open `D:/Ao Rebirth Bug Tracker` in File Explorer.
2. Click the address bar.
3. Type `powershell`.
4. Press Enter.

PowerShell should open inside the tracker folder.

## 2. Run Validation

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\validate_tracker.ps1
```

If validation passes, the local tracker files are present and the issue forms can be parsed.

If validation fails, read the `[FAIL]` lines first. They tell you what is missing or what needs to be installed.

## 3. Install GitHub CLI if Needed

The label setup script uses GitHub CLI, also called `gh`.

Check whether it is installed:

```powershell
gh --version
```

If PowerShell says `gh` is not found, install GitHub CLI from:

```text
https://cli.github.com/
```

After installing it, close PowerShell, open PowerShell in this folder again, and run `gh --version` once more.

## 4. Log Into GitHub CLI

Run:

```powershell
gh auth login
```

Follow the prompts. For most maintainers, the normal browser login option is easiest.

After login finishes, check it:

```powershell
gh auth status
```

## 5. Push the Repository to GitHub

Create the empty GitHub repository first, then run these commands from this folder.

Replace `YOUR-USER-OR-ORG` and `YOUR-REPO-NAME` with your GitHub owner and repository name.

```powershell
git status
git add .
git commit -m "Add AO Rebirth preservation tracker setup"
git branch -M main
git remote add origin https://github.com/YOUR-USER-OR-ORG/YOUR-REPO-NAME.git
git push -u origin main
```

If the remote already exists, check it:

```powershell
git remote -v
```

If it points to the wrong repository, update it:

```powershell
git remote set-url origin https://github.com/YOUR-USER-OR-ORG/YOUR-REPO-NAME.git
```

## 6. Run Label Setup

After the repository is on GitHub and `gh auth status` works, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create_labels.ps1
```

The script creates missing labels and updates existing labels. It is safe to run again later.

## 7. Turn On Issues

1. Open the repository on GitHub.
2. Click **Settings**.
3. Find **Features**.
4. Make sure **Issues** is checked.
5. Save if GitHub asks you to save.

## 8. Make a Test Issue

1. Open the repository on GitHub.
2. Click **Issues**.
3. Click **New issue**.
4. Choose **Gameplay Bug**.
5. Submit a small test report.

Use a title like:

```text
[Test] Tracker setup check
```

After the test is finished, close the test issue.

## 9. Confirm Discord Receives the Issue Update

If Discord webhooks are configured:

1. Open the Discord channel connected to GitHub.
2. Confirm that the test issue appeared.
3. Click the GitHub link in Discord.
4. Make sure it opens the test issue.

If the Discord message does not appear, check the webhook setup in `docs/discord_github_link.md`.

