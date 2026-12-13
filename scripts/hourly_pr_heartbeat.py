#!/usr/bin/env python3
"""Update one hourly heartbeat comment on every open pull request.

This is intentionally separate from the test-status comment so an hourly
heartbeat does not overwrite the latest test report.
"""

from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone

MARKER = "<!-- seedrift-hourly-heartbeat -->"


def required(name: str) -> str:
    value = os.environ.get(name, "").strip()
    if not value:
        raise RuntimeError(f"Missing required environment variable: {name}")
    return value


def request(method: str, url: str, token: str, payload: dict | None = None):
    body = None if payload is None else json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=body, method=method)
    req.add_header("Accept", "application/vnd.github+json")
    req.add_header("Authorization", f"Bearer {token}")
    req.add_header("X-GitHub-Api-Version", "2022-11-28")
    if body is not None:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=20) as response:
            raw = response.read().decode("utf-8")
            return json.loads(raw) if raw else None
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"GitHub API {method} {url} returned {exc.code}: {detail}") from exc


def open_pull_requests(api: str, token: str, repository: str) -> list[dict]:
    encoded = urllib.parse.quote(repository, safe="/")
    data = request("GET", f"{api}/repos/{encoded}/pulls?state=open&per_page=100", token)
    return data if isinstance(data, list) else []


def existing_heartbeat(api: str, token: str, repository: str, number: int) -> dict | None:
    encoded = urllib.parse.quote(repository, safe="/")
    data = request("GET", f"{api}/repos/{encoded}/issues/{number}/comments?per_page=100", token)
    if not isinstance(data, list):
        return None
    for comment in data:
        if MARKER in str(comment.get("body", "")):
            return comment
    return None


def update_comment(api: str, token: str, repository: str, number: int, body: str) -> str:
    encoded = urllib.parse.quote(repository, safe="/")
    existing = existing_heartbeat(api, token, repository, number)
    if existing:
        url = f"{api}/repos/{encoded}/issues/comments/{existing['id']}"
        request("PATCH", url, token, {"body": body})
        return "updated"
    url = f"{api}/repos/{encoded}/issues/{number}/comments"
    request("POST", url, token, {"body": body})
    return "created"


def main() -> int:
    try:
        token = required("GITHUB_TOKEN")
        repository = required("GITHUB_REPOSITORY")
        api = os.environ.get("GITHUB_API_URL", "https://api.github.com").rstrip("/")
        server = os.environ.get("GITHUB_SERVER_URL", "https://github.com").rstrip("/")
        run_id = os.environ.get("GITHUB_RUN_ID", "")
        now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
        workflow_url = f"{server}/{repository}/actions/runs/{run_id}" if run_id else ""
        prs = open_pull_requests(api, token, repository)
        for pr in prs:
            number = int(pr["number"])
            body = "\n".join([
                MARKER,
                "## Seedrift hourly status",
                "",
                f"Hourly heartbeat: **{now}**",
                f"Pull request: [#{number}]({pr.get('html_url', '')})",
                "",
                "This pull request is still open and is being monitored automatically.",
                f"[View hourly workflow run]({workflow_url})" if workflow_url else "",
                "",
                "_The test-status comment is updated separately when the test workflow runs._",
            ])
            result = update_comment(api, token, repository, number, body)
            print(f"PR #{number}: heartbeat {result}")
        print(f"Updated {len(prs)} open pull request(s)")
        return 0
    except (RuntimeError, KeyError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
