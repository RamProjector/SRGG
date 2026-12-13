#!/usr/bin/env python3
"""Create or update one sticky GitHub pull-request status comment.

Required environment variables:
    GITHUB_TOKEN       GitHub token with pull-request comment permission
    GITHUB_REPOSITORY  owner/repository
    PR_NUMBER          pull-request number

Optional environment variables:
    GITHUB_API_URL     GitHub API root; defaults to https://api.github.com
    GITHUB_SERVER_URL  GitHub server URL; defaults to https://github.com
    TEST_REPORT        Automated-test JSON path
    BENCHMARK_REPORT   NPC benchmark JSON path
    WORKFLOW_URL       URL shown in the comment
    COMMENT_MARKER    Stable hidden marker used to find the existing comment

The script uses only Python's standard library and updates an existing comment
instead of creating a new comment on every workflow run.
"""

from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

DEFAULT_MARKER = "<!-- seedrift-automated-status -->"


def env_required(name: str) -> str:
    value = os.environ.get(name, "").strip()
    if not value:
        raise RuntimeError(f"Missing required environment variable: {name}")
    return value


def api_request(method: str, url: str, token: str, payload: dict | None = None) -> tuple[int, dict | list | None]:
    body = None if payload is None else json.dumps(payload).encode("utf-8")
    request = urllib.request.Request(url, data=body, method=method)
    request.add_header("Accept", "application/vnd.github+json")
    request.add_header("Authorization", f"Bearer {token}")
    request.add_header("X-GitHub-Api-Version", "2022-11-28")
    if body is not None:
        request.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            raw = response.read().decode("utf-8")
            return response.status, json.loads(raw) if raw else None
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"GitHub API {method} {url} returned {exc.code}: {detail}") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"GitHub API request failed: {exc.reason}") from exc


def load_json(path_value: str) -> dict | None:
    if not path_value:
        return None
    path = Path(path_value)
    if not path.is_file():
        return None
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"Warning: could not read {path}: {exc}", file=sys.stderr)
        return None
    return value if isinstance(value, dict) else None


def status_icon(passed: bool | None) -> str:
    if passed is True:
        return "PASS"
    if passed is False:
        return "FAIL"
    return "N/A"


def format_test_report(report: dict | None) -> list[str]:
    if report is None:
        return ["### Automated integration tests", "Report unavailable; inspect the workflow log or artifacts."]
    passed = bool(report.get("passed", False))
    lines = [
        "### Automated integration tests",
        f"**Status:** `{status_icon(passed)}`  ",
        f"**Failures:** `{report.get('failure_count', 'unknown')}`  ",
        f"**Duration:** `{float(report.get('duration_ms', 0.0)) / 1000.0:.2f}s`",
    ]
    results = report.get("results", [])
    if isinstance(results, list):
        failures = [str(item.get("name", "unknown")) for item in results if isinstance(item, dict) and not item.get("passed", False)]
        if failures:
            lines.append(f"**Failed checks:** `{', '.join(failures)}`")
    return lines


def format_benchmark_report(report: dict | None) -> list[str]:
    if report is None:
        return []
    lines = ["### NPC stress benchmark"]
    passed = report.get("completed")
    lines.append(f"**Status:** `{status_icon(bool(passed))}`  ")
    lines.append(f"**Budget failures:** `{report.get('budget_failure_count', 'unknown')}`  ")
    rows = report.get("results", [])
    if isinstance(rows, list) and rows:
        lines.append("")
        lines.append("| NPCs | Physics worst | Process worst | Worst FPS | Budgets |")
        lines.append("|---:|---:|---:|---:|:---:|")
        for row in rows:
            if not isinstance(row, dict):
                continue
            physics = float(row.get("physics_worst_ms", 0.0))
            process = float(row.get("process_worst_ms", 0.0))
            fps = float(row.get("fps_worst", 0.0))
            budgets = "PASS" if row.get("physics_budget_pass") and row.get("frame_budget_pass") else "FAIL"
            lines.append(f"| {int(row.get('requested_npcs', 0))} | {physics:.2f} ms | {process:.2f} ms | {fps:.1f} | {budgets} |")
    return lines


def build_body(test_report: dict | None, benchmark_report: dict | None) -> str:
    marker = os.environ.get("COMMENT_MARKER", DEFAULT_MARKER)
    repository = env_required("GITHUB_REPOSITORY")
    workflow_url = os.environ.get("WORKFLOW_URL", "")
    lines = [marker, "## Seedrift automated status", "", f"Repository: `{repository}`", ""]
    lines.extend(format_test_report(test_report))
    lines.append("")
    lines.extend(format_benchmark_report(benchmark_report))
    if workflow_url:
        lines.extend(["", f"[View workflow run]({workflow_url})"])
    lines.extend(["", "_This comment is automatically updated by GitHub Actions._"])
    return "\n".join(lines)


def find_existing_comment(base_url: str, token: str, repository: str, marker: str) -> dict | None:
    encoded_repo = urllib.parse.quote(repository, safe="/")
    page = 1
    while page <= 10:
        url = f"{base_url}/repos/{encoded_repo}/issues/{env_required('PR_NUMBER')}/comments?per_page=100&page={page}"
        _, data = api_request("GET", url, token)
        if not isinstance(data, list):
            return None
        for comment in data:
            if marker in str(comment.get("body", "")):
                return comment
        if len(data) < 100:
            break
        page += 1
    return None


def main() -> int:
    try:
        token = env_required("GITHUB_TOKEN")
        repository = env_required("GITHUB_REPOSITORY")
        pr_number = env_required("PR_NUMBER")
        base_url = os.environ.get("GITHUB_API_URL", "https://api.github.com").rstrip("/")
        marker = os.environ.get("COMMENT_MARKER", DEFAULT_MARKER)
        test_report = load_json(os.environ.get("TEST_REPORT", ""))
        benchmark_report = load_json(os.environ.get("BENCHMARK_REPORT", ""))
        body = build_body(test_report, benchmark_report)
        encoded_repo = urllib.parse.quote(repository, safe="/")
        existing = find_existing_comment(base_url, token, repository, marker)
        if existing:
            comment_url = f"{base_url}/repos/{encoded_repo}/issues/comments/{existing['id']}"
            method = "PATCH"
        else:
            comment_url = f"{base_url}/repos/{encoded_repo}/issues/{pr_number}/comments"
            method = "POST"
        status, _ = api_request(method, comment_url, token, {"body": body})
        print(f"GitHub PR comment {'updated' if existing else 'created'} (HTTP {status})")
        return 0
    except RuntimeError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
