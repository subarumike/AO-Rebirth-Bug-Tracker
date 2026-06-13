# First-Time Admin Checklist

This checklist is for someone who has never used GitHub before. Follow it one step at a time.

## 1. Create a GitHub Account

1. Go to GitHub.
2. Click **Sign up**.
3. Create an account with your email address.
4. Verify your email if GitHub asks.
5. Sign in.

## 2. Create a New Repository

1. Click the **+** button in the top-right corner.
2. Choose **New repository**.
3. Name the repository.
4. Add a short description.
5. Choose public or private.
6. Do not add a README, `.gitignore`, or license if you are going to push this folder from your computer.
7. Click **Create repository**.

## 3. Upload or Push This Folder

There are two common ways to put this folder on GitHub.

The recommended way is to push it with Git:

1. Open a terminal in `D:/Ao Rebirth Bug Tracker`.
2. Run `git status`.
3. Run `git add .`.
4. Run `git commit -m "Add community bug tracker setup"`.
5. Run `git branch -M main`.
6. Run `git remote add origin REPOSITORY-URL`.
7. Run `git push -u origin main`.

Replace `REPOSITORY-URL` with the URL GitHub shows for your new repository.

The easier web upload option can also work:

1. Open the empty repository on GitHub.
2. Choose **uploading an existing file** if GitHub shows that option.
3. Drag the files and folders into GitHub.
4. Make sure the `.github` folder is included. This folder is required for issue forms.
5. Click **Commit changes**.

If your computer hides the `.github` folder during upload, use the Git push method instead.

## 4. Turn On Issues

1. Open the repository on GitHub.
2. Click **Settings**.
3. Find **Features**.
4. Check **Issues**.
5. Save if GitHub asks you to save.

## 5. Check That Issue Forms Appear

1. Open the repository on GitHub.
2. Click **Issues**.
3. Click **New issue**.
4. Confirm that these forms appear:
   - Gameplay Bug
   - Vendor / Shop Issue
   - Missing World Content
   - Client / Launcher Problem
   - Preservation Research Finding

If the forms do not appear, check that the files are inside `.github/ISSUE_TEMPLATE`.

## 6. Create Labels

1. Open the repository on GitHub.
2. Click **Issues**.
3. Click **Labels**.
4. Create the labels listed in `docs/label_setup.md`.
5. Use the names exactly as written.
6. Use the descriptions from the document.

## 7. Create the Project Board

1. Open GitHub.
2. Go to the account or organization that owns the repository.
3. Open **Projects**.
4. Click **New project**.
5. Create a project named `AO Rebirth Preservation Tracker`.
6. Add a board view if GitHub does not create one automatically.
7. Add these columns or `Status` options:
   - New
   - Needs Info
   - Confirmed
   - Investigating
   - Ready For Fix
   - Fix In Progress
   - Needs Testing
   - Fixed
   - Closed

## 8. Create a Discord Webhook

1. Open Discord.
2. Open the server.
3. Create or choose a channel such as `#ao-bug-reports`.
4. Open the channel settings.
5. Open **Integrations**.
6. Open **Webhooks**.
7. Create a webhook named `GitHub Issues`.
8. Copy the webhook URL.

Warning: Discord webhook URLs are private secrets. Do not post them in public channels, GitHub issues, documentation, screenshots, or chat logs.

## 9. Add the GitHub Webhook to Discord

1. Open the repository on GitHub.
2. Click **Settings**.
3. Click **Webhooks**.
4. Click **Add webhook**.
5. Paste the Discord webhook URL into **Payload URL**.
6. Add `/github` to the end of the Discord webhook URL.
7. Set **Content type** to `application/json`.
8. Choose **Let me select individual events**.
9. Select issue events for delivery, especially **Issues** and **Issue comments**.
10. Save the webhook.

Do not paste a real webhook URL into this document. Use the private URL from your own Discord server only in the GitHub webhook settings page.

## 10. Make a Test Bug Report

1. Go to the repository on GitHub.
2. Click **Issues**.
3. Click **New issue**.
4. Choose **Gameplay Bug**.
5. Enter a short test report.
6. Submit the issue.

Use a title like:

```text
[Test] Discord webhook check
```

After the test works, close the test issue so maintainers know it was only a setup check.

## 11. Confirm Discord Receives the Test Post

1. Open Discord.
2. Go to the channel connected to the webhook.
3. Confirm that a GitHub message appeared for the test issue.
4. Click the GitHub link in Discord.
5. Make sure it opens the test issue.

If Discord does not receive the test post, check:

- The GitHub webhook URL ends with `/github`.
- The GitHub webhook content type is `application/json`.
- Issue events are selected in the GitHub webhook settings.
- The Discord webhook URL was copied correctly.
- The Discord webhook was not deleted.

