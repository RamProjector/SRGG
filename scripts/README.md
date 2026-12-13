# Seedrift Automation Scripts

## `update_pr_comment.py`

This script creates or updates one sticky GitHub pull-request comment containing the latest Seedrift automated-test status. It uses the GitHub Issues Comments API because pull-request comments are represented as issue comments in GitHub’s API.

The comment includes:

- Overall automated test status
- Failure count
- Test duration
- Names of failed checks
- NPC stress benchmark rows when a benchmark report is available
- Physics and process worst-case times
- Worst FPS
- Budget status
- A link back to the workflow run

The hidden marker `<!-- seedrift-automated-status -->` makes the comment idempotent. Re-running the workflow updates the existing comment instead of adding another comment.

## Required environment

```text
GITHUB_TOKEN
GITHUB_REPOSITORY
PR_NUMBER
```

Optional variables include `GITHUB_API_URL`, `WORKFLOW_URL`, `TEST_REPORT`, `BENCHMARK_REPORT`, and `COMMENT_MARKER`.

## GitHub Actions integration

The pull-request workflow configures the script automatically after uploading the test artifacts:

```yaml
- name: Update pull-request status comment
  if: always() && github.event_name == 'pull_request'
  continue-on-error: true
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
    GITHUB_REPOSITORY: ${{ github.repository }}
    PR_NUMBER: ${{ github.event.pull_request.number }}
    TEST_REPORT: test-results/seedrift_automated_test_report.json
  run: python3 scripts/update_pr_comment.py
```

The workflow requests `issues: write` and `pull-requests: write`. The step uses `continue-on-error: true` so that a test failure remains the primary check result and a permissions limitation cannot hide it.

For pull requests from forks, repository policy may provide a read-only token. In that case the test job and artifacts still work, while the comment step may report a permission error without failing the test job. Do not expose a personal access token in workflow files.
