# Hourly GitHub Pull-Request Heartbeat

## What it does

`hourly_pr_heartbeat.py` updates one dedicated sticky comment on every open pull request. It runs once per hour through GitHub Actions and does not overwrite the separate automated-test status comment.

The heartbeat comment contains:

- UTC timestamp of the last hourly run
- Pull-request number and link
- Link to the hourly workflow run
- Notice that the pull request is still open and monitored

The stable marker is:

```html
<!-- seedrift-hourly-heartbeat -->
```

Existing heartbeat comments are edited. A new heartbeat comment is created only when one does not already exist.

## Schedule

The workflow uses:

```yaml
schedule:
  - cron: '0 * * * *'
```

This means the job starts at the beginning of every UTC hour. GitHub Actions can delay scheduled jobs during periods of high load, so the actual start may be a few minutes after the scheduled time.

## Activation requirements

The workflow becomes active after the repository contains `.github/workflows/seedrift-tests.yml` on its default branch. To activate it:

1. Commit the workflow and `scripts/hourly_pr_heartbeat.py`.
2. Push them to the repository’s default branch.
3. Ensure Actions are enabled in repository settings.
4. Grant the workflow `issues: write` and `pull-requests: write` permissions when repository policy requires approval.
5. Open or retain an open pull request.
6. Wait for the next UTC hour, or use **Actions → Seedrift Godot Tests → Run workflow** for an immediate manual test of the other jobs.

Scheduled workflows do not run from an unpushed local project, and they cannot be activated by the sandbox alone.

## Security and fork behavior

The heartbeat uses `${{ secrets.GITHUB_TOKEN }}` and never stores a personal access token in the repository. The workflow requests only repository content read access and issue/pull-request comment write access.

The hourly job runs from the default branch, not from pull-request code. This prevents pull-request changes from controlling the scheduled automation script.

If repository policy denies write access, the job fails rather than silently claiming that comments were updated. Adjust the repository Actions permissions or workflow approval policy; do not commit a token to the repository.
