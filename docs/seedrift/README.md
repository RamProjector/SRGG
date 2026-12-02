# Seedrift Design Encyclopedia

**Status:** PROPOSED documentation system; not a statement that every described feature exists.  
**Engine baseline:** Godot 4.3. **Research review:** 2026-11-12.

## Purpose
This directory is the research-backed reference for Seedrift's planet, environments, organisms, ecology, player-facing systems, and simulation architecture. It complements, rather than replaces:
- [Operational implementation plan](../SEEDRIFT_MASTER_PLAN.md): engineering priorities, invariants, audit workflow, and release gates.
- [Implementation status](../../IMPLEMENTATION_STATUS.md): claimed playable features and known limitations; verify against source and tests.
- [Level content](../../LEVEL_CONTENT.md) and [narrative world bible](../narrative/world_bible.md).
- Existing research: [planet generation](../SEEDRIFT_PLANET_GENERATION_RESEARCH_2026-11-05.md), [environment systems](../SEEDRIFT_ENVIRONMENT_SYSTEMS_RESEARCH_2026-11-07.md), and [player-view simulation](../SEEDRIFT_PLAYER_VIEW_SIMULATION_RESEARCH_2026-11-07.md).

## Truth labels
| Label | Meaning |
|---|---|
| IMPLEMENTED-VERIFIED | Confirmed in current source and a relevant passing test/runtime check. |
| IMPLEMENTED-UNVERIFIED | Source appears to contain it; current validation is missing. |
| PARTIAL | Some capabilities exist; the documented system is incomplete. |
| PROPOSED | Design recommendation, not implemented. |
| RESEARCH | External evidence, not a game feature. |
| CANON-CANDIDATE | Fictional fact awaiting approval. |
| DEFERRED | Deliberately excluded from the current milestone. |
| UNKNOWN | Not established by available evidence. |

Keep evidence status and implementation status separate. One subsystem may contain multiple statuses.

## Completion policy
A file is not complete because it exists or has headings. It must answer its scope, define terms, cite evidence, expose assumptions, link dependencies, record Seedrift-specific decisions, provide testable validation, and list unresolved issues. See [Definition of Done](DOCUMENTATION_DEFINITION_OF_DONE.md).

## Scope boundary
This encyclopedia does not authorize code changes, new content, paid services, engine upgrades, or architecture rewrites. Implementation remains subject to repository instructions and explicit prioritization.
