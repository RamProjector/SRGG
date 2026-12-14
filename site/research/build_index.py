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
    "Fluid mechanics & transport phenomena",
    "Quantum physics & field theory",
    "Quantum cosmology & spacetime origins",
    "Cosmology & large-scale structure",
    "Particle & nuclear physics",
    "Stellar physics & nucleosynthesis",
    "Galactic astrophysics & structure",
    "Planetary systems & formation",
    "Planetary geology & geodynamics",
    "Planetary geophysics & seismology",
    "Planetary atmosphere & climate",
    "Planetary chemistry & geochemistry",
    "Planetary observation & data systems",
    "Plasma & electromagnetic physics",
    "Chemistry & molecular physics",
    "Origins of life & early biospheres",
    "Evolutionary biology & development",
    "Organismal biology, physiology & behavior",
    "Ecology & ecosystems",
    "Earth systems, hydrology & climate",
    "Mathematics & numerical methods",
    "Verification, validation & uncertainty",
    "Computational science & simulation engineering",
    "Research governance & project documentation",
    "Foundations & metaphysics",
    "Cross-domain physical sciences",
    "Systems & data infrastructure",
)


def has(name: str, *patterns: str) -> bool:
    return any(re.search(pattern, name) for pattern in patterns)


def classify(name: str) -> str:
    n = name.lower()

    # Assurance and audit documents stay together even when they mention a
    # particular scientific domain. This keeps acceptance evidence discoverable.
    if has(n, r"vvuq", r"uncertaint", r"provenance", r"validation",
           r"verification", r"error[_ -]?budget", r"acceptance[_ -]?(matrix|gate)",
           r"covariance[_ -]?(propagation|psd|audit)"):
        return "Verification, validation & uncertainty"

    # Project records and non-research governance documents should not be
    # mistaken for scientific papers just because they mention physics terms.
    if has(n, r"master[_ -]?plan", r"project[_ -]?(identity|governance|scope)",
           r"name[_ -]?clearance", r"research[_ -]?(review|dependency|completion|policy)",
           r"implementation[_ -]?gap", r"third[_ -]?party[_ -]?notices",
           r"asset[_ -]?intake", r"legacy[_ -]?godot", r"godot[_ -].*migration",
           r"prototype[_ -]?visual[_ -]?review"):
        return "Research governance & project documentation"

    # Quantum cosmology must precede the general quantum and cosmology rules.
    if has(n, r"quantum[_ -]?cosmolog", r"cosmic[_ -]?origin",
           r"initial[_ -]?conditions.*spacetime", r"spacetime.*emergence"):
        return "Quantum cosmology & spacetime origins"

    # Planetary specialisms are ordered from specific observable processes to
    # broad planetary formation, preventing a generic "planetary" match from
    # swallowing geology, climate, geochemistry, or observation work.
    if "planetary" in n or has(n, r"protoplanetary", r"planet[_ -]?generation"):
        if has(n, r"seismic", r"geophys", r"gravity[_ -]?field", r"geopotential",
               r"magnet", r"dynamo", r"impactor", r"subsurface", r"seismo",
               r"geothermal", r"fracture[_ -]?seismic", r"impact[_ -]?physics"):
            return "Planetary geophysics & seismology"
        if has(n, r"atmospher", r"climate", r"ocean", r"water[_ -]?cycle",
               r"hydrolog", r"weather", r"cloud", r"precipitation"):
            return "Planetary atmosphere & climate"
        if has(n, r"geochem", r"mineral", r"chemical", r"chemistry",
               r"electrochem", r"fluid[_ -]?rock", r"volatile"):
            return "Planetary chemistry & geochemistry"
        if has(n, r"tectonic", r"geodynamic", r"geolog", r"geomorph",
               r"volcan", r"mantle", r"interior", r"soil", r"crust",
               r"impact", r"bombardment", r"cratering"):
            return "Planetary geology & geodynamics"
        if has(n, r"remote[_ -]?sensing", r"spectroscop", r"data[_ -]?assimilation",
               r"data[_ -]?infrastructure", r"geodesy", r"sensor",
               r"observab", r"planetary[_ -]?sensing"):
            return "Planetary observation & data systems"
        return "Planetary systems & formation"

    # Earth-system processes are separate from planetary surface science and
    # from organism/ecosystem biology.
    if has(n, r"earth[_ -]?system", r"hydrosphere", r"cryosphere",
           r"watershed", r"groundwater", r"river[_ -]?basin",
           r"natural[_ -]?hazard", r"cascading[_ -]?disaster",
           r"environment[_ -]?systems", r"vegetation[_ -]?climate",
           r"carbon[_ -]?cycle", r"paleoclimate", r"coupled[_ -]?thmc"):
        return "Earth systems, hydrology & climate"

    if has(n, r"plasma", r"electromagnet", r"magnetohydrodynamic", r"mhd",
           r"charged[_ -]?particle", r"space[_ -]?weather", r"magnetosphere",
           r"radiative[_ -]?transfer"):
        return "Plasma & electromagnetic physics"

    # Origins-of-life is not a synonym for all biology. It is deliberately
    # checked before ecology and general organismal/evolutionary subjects.
    if has(n, r"prebiotic", r"origin[_ -]?of[_ -]?life", r"bioenergetic",
           r"replicator", r"emergent[_ -]?biosphere", r"membrane[_ -]?biophysics",
           r"molecular[_ -]?heredity", r"life[_ -]?detection",
           r"habitability", r"protocell", r"abiogenesis",
           r"metabolism[_ -]?first", r"rna[_ -]?peptide", r"genetic[_ -]?code"):
        return "Origins of life & early biospheres"

    if has(n, r"ecolog", r"ecosystem", r"trophic", r"food[_ -]?web",
           r"biome", r"biodiversity", r"community[_ -]?dynamics",
           r"species[_ -]?interaction", r"cross[_ -]?species",
           r"host[_ -]?parasite", r"microbial[_ -]?community", r"biofilm",
           r"quorum", r"symbiosis", r"cooperation[_ -]?competition"):
        return "Ecology & ecosystems"

    if has(n, r"developmental[_ -]?biology", r"morphogen",
           r"evolutionary[_ -]?biology", r"population[_ -]?genetic",
           r"phylogen", r"speciation", r"natural[_ -]?selection",
           r"cross[_ -]?species[_ -]?evolution", r"genetic[_ -]?evolution",
           r"evolutionary[_ -]?development", r"embodied[_ -]?learning",
           r"local[_ -]?adaptation", r"spatial[_ -]?genomics", r"ecoevolution"):
        return "Evolutionary biology & development"

    if has(n, r"physiolog", r"organism", r"behavior", r"neural",
           r"neurobiolog", r"morphology", r"anatomy", r"plant[_ -]?hydraulic",
           r"photosynthesis", r"quantum[_ -]?biology", r"biomaterial",
           r"biological[_ -]?coherence"):
        return "Organismal biology, physiology & behavior"

    if has(n, r"quantum", r"field[_ -]?theory", r"effective[_ -]?theor"):
        return "Quantum physics & field theory"

    if has(n, r"cosmolog", r"structure[_ -]?formation", r"large[_ -]?scale[_ -]?structure"):
        return "Cosmology & large-scale structure"

    if has(n, r"nubase", r"ame2026", r"nuclear", r"radioactive",
           r"decay", r"mass[_ -]?relations", r"reaction[_ -]?network",
           r"particle[_ -]?physics", r"extreme[_ -]?energy[_ -]?physics",
           r"isotope", r"radiolysis"):
        return "Particle & nuclear physics"

    if has(n, r"stellar", r"star[_ -]", r"nucleosynthesis", r"stellar[_ -]?evolution",
           r"stellar[_ -]?burning"):
        return "Stellar physics & nucleosynthesis"

    if has(n, r"galax", r"galactic", r"astrophys"):
        return "Galactic astrophysics & structure"

    if has(n, r"orbital", r"gravity", r"hamilton", r"mechanic",
           r"noether", r"classical"):
        return "Classical mechanics & orbital dynamics"

    if has(n, r"statistical", r"thermodynamic", r"lennard", r"\blj[_ -]",
           r"molecular[_ -]?dynamics", r"nist[_ -]?lj", r"lj[_ -]", r"active[_ -]?matter",
           r"multiscale[_ -]?physics", r"non[_ -]?equilibrium"):
        return "Statistical mechanics & thermodynamics"

    if has(n, r"fluid[_ -]?dynamics", r"fluid[_ -]?mechanics",
           r"granular[_ -]?fluid", r"heat[_ -]?transfer", r"turbulence",
           r"multiphase[_ -]?flow"):
        return "Fluid mechanics & transport phenomena"

    if has(n, r"chem", r"molecular", r"electrochem", r"mineral",
           r"biomaterial", r"geochemical"):
        return "Chemistry & molecular physics"

    if has(n, r"numerical", r"mathemat", r"solver", r"integration",
           r"stability", r"convergence", r"geometry", r"topology"):
        return "Mathematics & numerical methods"

    if has(n, r"advanced[_ -]?physics", r"cross[_ -]?domain[_ -]?physics"):
        return "Cross-domain physical sciences"

    if has(n, r"metaphys", r"philosoph", r"ontolog", r"epistemic",
           r"computab", r"causal", r"emergence", r"nature[_ -]?of[_ -]?laws",
           r"scientific[_ -]?realism", r"instrumentalism",
           r"structural[_ -]?realism"):
        return "Foundations & metaphysics"

    if has(n, r"computational", r"simulation", r"software[_ -]?architecture",
           r"engine", r"runtime", r"reproducib", r"deterministic",
           r"pipeline", r"voxel", r"terrain", r"rendering", r"godot",
           r"prototype", r"migration", r"art[_ -]?pipeline"):
        return "Computational science & simulation engineering"

    if has(n, r"archive", r"infrastructure", r"data[_ -]?system",
           r"system[_ -]?architecture", r"systems", r"asset"):
        return "Systems & data infrastructure"

    # Keep the catch-all explicit and small; it is for genuinely cross-domain
    # or not-yet-classifiable material, not the default home of all research.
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
