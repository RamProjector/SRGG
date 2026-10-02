# Seedrift — Core Design Overhaul (Design Package v1.0)

**Author:** GameDesigner (systems & mechanics)
**Target repo:** `RamProjector/SRGG` (Godot 4.3, GDScript)
**Status:** Design proposal — review before implementation
**Date:** 2026-10-02

---

## Why this package exists

The current vertical slice proves the *verbs* (move, scan, sample, splice, save) but the
**core loop does not yet close**. This package diagnoses the design gaps and specifies a
coherent, balanced, buildable overhaul of the game's systems, mechanics, loops, and economy.

It is written to be **implementable without ambiguity**: every mechanic has a spec, every
number is a `[PLACEHOLDER]` hypothesis with a rationale, and the balance model ships as both
human-readable sheets and a machine-readable `balance_config.json`.

## Read in this order

| # | Document | What it answers |
|---|----------|-----------------|
| 00 | [Design Pillars](00_design_pillars.md) | What experience must never be compromised |
| 01 | [Core Loops](01_core_loops.md) | Moment / session / long-term loop, and the fun hypothesis |
| 02 | [Economy Model](02_economy_model.md) | Sources, sinks, equilibrium, inflation guardrails |
| 03 | [Mechanics Spec](03_mechanics_spec.md) | Full specs for revised + new mechanics |
| 04 | [Progression & Onboarding](04_progression_and_onboarding.md) | Rank curve, splice tiers, first-session flow |
| 05 | [System Interaction Matrix](05_system_interaction_matrix.md) | Every system pair: intended / acceptable / bug |
| 06 | [Balance Sheets](06_balance_sheets.md) | Tuning tables + how to read the CSVs |
| — | [`balance_config.json`](balance_config.json) | Single source of truth for all tunables |
| — | [`balance_sheets/`](balance_sheets/) | CSV tuning spreadsheets |
| — | [`reference_impl/`](reference_impl/) | Reference GDScript for the new systems |

## The one-paragraph diagnosis

Seedrift is a **non-lethal field-research game** on a seamless cyclic planet. Today the loop
is `scan → sample → auto-unlock splice`, and it **terminates after four samples**: there is no
sink, no repeatable reward, no risk, and no reason to leave the starting biome. The economy is
a dead end (samples are never consumed, XP has no spend), the scan-quality lever is
under-rewarded, and the twelve biomes are cosmetic because nothing gates or pressures them.
The overhaul below turns the slice into a **self-sustaining research economy**: samples become
a *consumed input*, Research Data becomes the *spendable currency*, hazards create *risk*, and
tools/splice tiers create *aspirational sinks* that pull the player across the planet.

## Changelog

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-10-02 | Initial overhaul: pillars, loops, economy, mechanics, progression, matrix, balance model, reference impls |

> **Convention:** every numeric value is a hypothesis marked `[PLACEHOLDER]` until playtested.
> `balance_config.json` is the single source of truth; the docs explain *why* each number exists.
