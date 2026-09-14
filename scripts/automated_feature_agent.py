#!/usr/bin/env python3
"""Turn an approved GitHub issue into a constrained, reviewable Godot PR."""
import json
import os
import re
import urllib.request
from pathlib import Path

ROOT = Path.cwd()
ALLOWED_PREFIXES = ("scripts/", "scenes/", "data/", "assets/", "tests/", "README.md")
FORBIDDEN_PARTS = (".git", ".github", "__pycache__")
MAX_FILE_BYTES = 200_000


def request_json(url: str, payload: dict, token: str) -> dict:
    body = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=body,
        method="POST",
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=120) as response:
        return json.loads(response.read().decode("utf-8"))


def extract_json(text: str) -> dict:
    text = text.strip()
    if text.startswith("```"):
        text = re.sub(r"^```(?:json)?\s*|\s*```$", "", text, flags=re.S)
    return json.loads(text)


def validate_path(path: str) -> Path:
    normalized = path.replace("\\", "/").lstrip("/")
    candidate = Path(normalized)
    if normalized != candidate.as_posix() or ".." in candidate.parts:
        raise ValueError(f"unsafe path: {path}")
    if any(part in FORBIDDEN_PARTS for part in candidate.parts):
        raise ValueError(f"forbidden path: {path}")
    if not normalized.startswith(ALLOWED_PREFIXES):
        raise ValueError(f"path outside editable game areas: {path}")
    if normalized.endswith((".import", ".uid")):
        raise ValueError(f"generated/imported file is not allowed: {path}")
    return ROOT / candidate


def main() -> None:
    api_key = os.environ["OPENAI_API_KEY"]
    model = os.environ.get("OPENAI_MODEL", "gpt-4.1-mini")
    issue_title = os.environ["ISSUE_TITLE"]
    issue_body = os.environ["ISSUE_BODY"]
    files = []
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file() or any(part in FORBIDDEN_PARTS for part in path.parts):
            continue
        rel = path.relative_to(ROOT).as_posix()
        if rel.startswith(ALLOWED_PREFIXES) and path.stat().st_size <= MAX_FILE_BYTES:
            files.append({"path": rel, "content": path.read_text(encoding="utf-8", errors="replace")})
    prompt = {
        "role": "You are a senior Godot 4 gameplay programmer working in a small Seedrift vertical slice.",
        "rules": [
            "Implement the requested feature or bug fix as a minimal, coherent change.",
            "Return complete replacement contents for every changed text file, never a diff.",
            "Only change files under scripts/, scenes/, data/, assets/, tests/, or README.md.",
            "Do not change project.godot, CI workflows, permissions, secrets, or release configuration.",
            "Preserve existing public classes, node paths, input actions, and automated test contracts unless the issue requires a compatible extension.",
            "Add or update a focused test when practical.",
            "Use valid Godot 4 GDScript and scene syntax. Do not invent external dependencies.",
        ],
        "issue": {"title": issue_title, "body": issue_body},
        "repository_files": files,
        "output_schema": {
            "summary": "short human-readable summary",
            "changes": [{"path": "relative path", "content": "complete UTF-8 file contents"}],
            "tests": ["commands or checks to run"],
        },
    }
    response = request_json(
        "https://api.openai.com/v1/chat/completions",
        {
            "model": model,
            "temperature": 0.1,
            "response_format": {"type": "json_object"},
            "messages": [
                {"role": "system", "content": "Return only JSON matching the requested schema."},
                {"role": "user", "content": json.dumps(prompt)},
            ],
        },
        api_key,
    )
    result = extract_json(response["choices"][0]["message"]["content"])
    changes = result.get("changes", [])
    if not changes or len(changes) > 12:
        raise ValueError("agent returned no changes or too many changes")
    changed_paths = []
    for change in changes:
        path = validate_path(str(change["path"]))
        content = str(change["content"])
        if len(content.encode("utf-8")) > MAX_FILE_BYTES:
            raise ValueError(f"file too large: {change['path']}")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        changed_paths.append(path.relative_to(ROOT).as_posix())
    Path("agent-result.json").write_text(json.dumps({
        "summary": result.get("summary", "Automated Godot update"),
        "tests": result.get("tests", []),
        "changed_paths": changed_paths,
    }, indent=2), encoding="utf-8")
    print(json.dumps({"summary": result.get("summary"), "changed_paths": changed_paths}))


if __name__ == "__main__":
    main()
