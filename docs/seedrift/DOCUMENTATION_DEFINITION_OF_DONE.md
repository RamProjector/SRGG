# Documentation Definition of Done

**Status:** REQUIRED completion gate.

## A file is not complete because it exists
A title, placeholder, generic headings, or copied outline is not a deliverable. Every file must contain usable Seedrift-specific information.

## 1. Required content
Purpose/scope; precise definitions; relevant science/engineering; Seedrift application; dependencies/cross-links; decisions versus proposals; uncertainty/evidence status; testable validation; source references; and change history when decisions materially change.

## 2. Domain completion
- Planet: parameter ledger, units, energy/climate constraints, geology, atmosphere, hydrology, hazards, open canon decisions.
- Biome: climate, substrate, water, habitat structure, ecological roles, transitions, seasonal dynamics, species suitability.
- Species: taxonomy, anatomy, physiology, energy budget, life history, trade-offs, behavior, ecology, player interaction, implementation status, tests.
- Ecology: resource pathways, interactions, spatial populations, disturbance, feedback, recovery.
- Simulation/technical: ownership, stable IDs, determinism, runtime tiers, threading, persistence, budgets, failure modes, tests.
- Research: traceable source records, findings, limitations, design implications.

## 3. Cross-document checks
All internal links resolve; terms/IDs consistent; no contradictory canon; implementation claims point to source/tests; proposals are not described as implemented; evidence is not overstated; technical recommendations match Godot 4.3 unless explicitly marked otherwise.

## 4. Review rubric
Score 0–2 for specificity, evidence, completeness, consistency, validation, and traceability. A document is not complete if any category is zero. Critical system docs should score at least 10/12 with no high-severity contradiction.

## 5. Project-level completion
All planned files substantive; index lists all files; internal links resolve; existing Seedrift content accounted for; code claims reconciled; proposed systems have owners/dependencies; open decisions collected; sources deduplicated; final report lists deferred topics.

## 6. Honest reporting
Report files created/updated, files substantively reviewed, link-check result, contradictions, research coverage, incomplete documents, tests not run, branch/commit/PR state. Never call the encyclopedia complete if only its foundation exists.
