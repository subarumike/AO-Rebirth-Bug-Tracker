# Connecting Discord and GitHub Issues

Discord is useful for quick community discussion, but GitHub should remain the main place for full bug reports. GitHub issues are easier to search, label, assign, and close.

Recommended Discord channels:

- `#ao-bug-reports`
- `#ao-known-issues`
- `#ao-testing`
- `#ao-preservation-research`

## Create Discord Channels

1. In Discord, open the server settings or channel list.
2. Create a text channel named `#ao-bug-reports` for quick bug discussion and links to GitHub issues.
3. Create `#ao-known-issues` for confirmed problems and workarounds.
4. Create `#ao-testing` for test session coordination.
5. Create `#ao-preservation-research` for archive links, old screenshots, memories, and research notes.
6. Set permissions so the community can post where appropriate and maintainers can pin, organize, or moderate reports.

## Create a Discord Webhook

1. In Discord, open the channel that should receive GitHub updates, such as `#ao-bug-reports`.
2. Open **Edit Channel**.
3. Open **Integrations**.
4. Choose **Webhooks**.
5. Create a new webhook.
6. Give it a clear name, such as `GitHub Issues`.
7. Copy the webhook URL.

Warning: Discord webhook URLs are secret. Anyone with the URL can post messages through that webhook. Do not paste real webhook URLs into GitHub issues, docs, chat logs, screenshots, or public files.

## Add the GitHub Repository Webhook

1. Open the repository on GitHub.
2. Go to **Settings**.
3. Open **Webhooks**.
4. Click **Add webhook**.
5. Paste the Discord webhook URL into **Payload URL** and add `/github` to the end of it.
6. Set **Content type** to `application/json`.
7. Keep SSL verification enabled.
8. Choose **Let me select individual events**.
9. Select issue-related events, especially **Issues** and **Issue comments**.
10. Save the webhook.
11. Open or comment on a test issue to confirm the Discord channel receives a message.

Example shape only:

```text
https://discord.com/api/webhooks/example/example/github
```

Do not use the example above as a real webhook URL.

## How the Flow Should Work

Discord can alert people that something happened on GitHub, such as a new issue or a new comment. Discord should not replace the GitHub issue form.

Recommended community flow:

1. A player notices a bug.
2. They open a GitHub issue using the best matching form.
3. GitHub posts an update into Discord.
4. Discord users can discuss the report briefly.
5. Anyone with full details, screenshots, videos, or files should click through to GitHub and add them there.

Keeping the full details on GitHub helps maintainers search old reports, apply labels, confirm fixes, and avoid losing information in chat history.

## References

- [Discord Support: Intro to Webhooks](https://support.discord.com/hc/en-us/articles/228383668-Intro-to-Webhooks)
- [GitHub Docs: Creating Webhooks](https://docs.github.com/en/webhooks/using-webhooks/creating-webhooks)

