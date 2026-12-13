#!/usr/bin/env python3
"""Assemble a searchable research index with discipline-specific classification."""
from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / "docs"
OUT = ROOT / "_site" / "research"
PAPERS = OUT / "papers"

CATEGORIES = (
    "Classical mechanics & orbital dynamics",
    "Statistical mechanics & thermodynamics",
    "Quantum physics & field theory",
    "Cosmology & spacetime",
    "Particle & nuclear physics",
    "Stellar & galactic astrophysics",
    "Planetary systems & formation",
    "Planetary geology & geodynamics",
    "Planetary geophysics & seismology",
    "Planetary atmosphere & climate",
    "Planetary chemistry & geochemistry",
    "Planetary observation & data systems",
    "Chemistry & molecular physics",
    "Origins of life & biospheres",
    "Mathematics & numerical methods",
    "Verification, validation & uncertainty",
    "Foundations & metaphysics",
    "Systems & data infrastructure",
)


def classify(name: str) -> str:
    n = name.lower()

    # Cross-cutting assurance documents take precedence over their domain words.
    if any(k in n for k in ("vvuq", "uncertainty", "provenance", "validation",
                            "verification", "error_budget", "acceptance_matrix",
                            "covariance_propagation")):
        return "Verification, validation & uncertainty"

    # Planetary subdisciplines are intentionally disaggregated; the old single
    # Planetary & astrophysics bucket obscured distinct research programmes.
    if "planetary" in n:
        if any(k in n for k in ("seismic", "geophysical", "geophysics", "gravity_field", "geopotential", "magnetism", "dynamo",
                                "magnetosphere", "magnetohydro", "impactor", "subsurface",
                                "seismo", "observatory", "radiation_physics", "geothermal")):
            return "Planetary geophysics & seismology"
        if any(k in n for k in ("atmospher", "climate", "ocean", "water_cycle",
                                "hydrolog", "weather", "cloud", "precipitation")):
            return "Planetary atmosphere & climate"
        if any(k in n for k in ("geochem", "mineral", "chemical", "chemistry",
                                "electrochem", "fluid_rock", "volatile")):
            return "Planetary chemistry & geochemistry"
        if any(k in n for k in ("tectonic", "geodynamic", "geology", "geolog",
                                "geomorph", "volcan", "mantle", "interior",
                                "soil", "crust", "impact_physics")):
            return "Planetary geology & geodynamics"
        if any(k in n for k in ("remote_sensing", "spectroscop", "data_assimilation",
                                "data_infrastructure", "geodesy", "scientific_visualization",
                                "sensor", "observab")):
            return "Planetary observation & data systems"
        if any(k in n for k in ("biosphere", "biodiversity", "bio geochem",
                                "bio geochemical", "habitability", "life_detection")):
            return "Origins of life & biospheres"
        return "Planetary systems & formation"

    if any(k in n for k in ("quantum", "field_theory", "effective_theor")):
        if any(k in n for k in ("cosmic_origins", "quantum_cosmology")):
            return "Cosmology & spacetime"
        return "Quantum physics & field theory"
    if any(k in n for k in ("cosmolog", "cosmic_origins", "structure_formation")):
        return "Cosmology & spacetime"
    if any(k in n for k in ("nubase", "ame2026", "nuclear", "radioactive",
                            "decay", "mass_relations", "reaction_network")):
        return "Particle & nuclear physics"
    if any(k in n for k in ("stellar", "star_", "galax", "astrophys")):
        return "Stellar & galactic astrophysics"
    if any(k in n for k in ("orbital", "gravity", "hamilton", "mechanic",
                            "noether", "classical")):
        return "Classical mechanics & orbital dynamics"
    if any(k in n for k in ("statistical", "thermodynamic", "fluid",
                            "active_matter", "multiscale_physics")):
        return "Statistical mechanics & thermodynamics"
    if any(k in n for k in ("prebiotic", "origin_of_life", "bioenergetic",
                            "replicator", "biosphere", "emergent_biosphere",
                            "membrane_biophysics", "molecular_heredity")):
        return "Origins of life & biospheres"
    if any(k in n for k in ("chem", "molecular", "electrochem", "mineral")):
        return "Chemistry & molecular physics"
    if any(k in n for k in ("numerical", "mathemat", "solver", "integration",
                            "stability", "convergence", "geometry", "topology")):
        return "Mathematics & numerical methods"
    if any(k in n for k in ("metaphys", "philosoph", "causal", "emergence")):
        return "Foundations & metaphysics"
    if any(k in n for k in ("archive", "infrastructure", "deterministic",
                            "reproducib", "runtime", "systems")):
        return "Systems & data infrastructure"
    return "Systems & data infrastructure"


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
            "kind": "ISOVYRA research / technical document",
            "summary": summary(text),
        })
    (OUT / "papers-index.json").write_text(
        json.dumps(entries, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Indexed {len(entries)} research documents across {len(CATEGORIES)} discipline categories.")


if __name__ == "__main__":
    main()
