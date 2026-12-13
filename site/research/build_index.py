#!/usr/bin/env python3
"""Assemble a searchable index of Seed Rift's committed research documents."""
from __future__ import annotations
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / "docs"
OUT = ROOT / "_site" / "research"
PAPERS = OUT / "papers"

def classify(name: str) -> str:
    n = name.lower()
    if any(k in n for k in ("quantum", "cosmic", "cosmolog", "galax", "stellar", "star_")):
        return "Cosmology & fundamental physics"
    if any(k in n for k in ("hamilton", "mechanic", "thermodynamic", "fluid", "numerical", "physics", "gravity", "electromag", "plasma")):
        return "Physics & numerical methods"
    if any(k in n for k in ("planet", "geolog", "atmospher", "ocean", "tecton", "seismic", "climate", "hydro")):
        return "Planetary & astrophysics"
    if any(k in n for k in ("chem", "prebiotic", "molecular", "bioenerget", "origin_of_life", "replicator")):
        return "Chemistry & origins of life"
    if any(k in n for k in ("vvuq", "uncertainty", "provenance", "validation", "verification", "error_budget")):
        return "Verification & uncertainty"
    if any(k in n for k in ("metaphys", "philosoph", "causal", "emergence", "origin")):
        return "Foundations & emergence"
    return "Systems research"

def pretty_title(stem: str) -> str:
    title = re.sub(r"^SEEDRIFT_", "", stem, flags=re.I)
    title = re.sub(r"_RESEARCH_\d{4}-\d{2}-\d{2}$", "", title, flags=re.I)
    title = re.sub(r"_\d{4}-\d{2}-\d{2}$", "", title)
    title = title.replace("_", " ").replace("SEEDRIFT", "Seed Rift").strip()
    return title[:1].upper() + title[1:].lower()

def summary(text: str) -> str:
    for paragraph in re.split(r"\n\s*\n", text):
        p = paragraph.strip()
        if not p or p.startswith("#") or p.startswith("**") or p.startswith("~~~"):
            continue
        p = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", p)
        p = p.replace("*", "").replace("_", "").replace(">", "")
        return re.sub(r"\s+", " ", p)[:360]
    return "Open the document to inspect its scope, equations, assumptions, evidence and references."

def main() -> None:
    PAPERS.mkdir(parents=True, exist_ok=True)
    entries = []
    for source in sorted(DOCS.glob("*.md")):
        shutil.copy2(source, PAPERS / source.name)
        text = source.read_text(encoding="utf-8", errors="replace")
        entries.append({
            "title": pretty_title(source.stem),
            "file": source.name,
            "category": classify(source.stem),
            "kind": "Seed Rift research / technical document",
            "summary": summary(text),
        })
    (OUT / "papers-index.json").write_text(
        json.dumps(entries, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Indexed {len(entries)} Seed Rift research documents.")

if __name__ == "__main__":
    main()
