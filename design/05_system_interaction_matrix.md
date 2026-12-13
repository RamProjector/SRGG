# 05 — System Interaction Matrix

For every system pair, define whether their interaction is **Intended**, **Acceptable**, or a
**Bug**. This is the document that prevents emergent exploits and unintended synergies.

Legend: **I** = Intended (design relies on it) · **A** = Acceptable (harmless, monitor) ·
**B** = Bug (must be fixed) · **—** = no meaningful interaction.

| | M1 Scan | M2 Stability | M3 Risk | M4 Splices | M5 Hazard | M6 Tiers | M7 Rank | M8 Log | M9 Beacon | M10 AI | M11 Time | M12 Stamina |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **M1 Scan** | — | I | I | I | A | I | I | I | A | I | I | A |
| **M2 Stability** | I | — | A | I | A | — | — | A | — | A | — | I |
| **M3 Risk** | I | A | — | I | I | I | A | A | I | A | A | I |
| **M4 Splices** | I | I | I | — | I | I | I | A | A | A | A | A |
| **M5 Hazard** | A | A | I | I | — | I | A | A | I | — | I | I |
| **M6 Tiers** | I | — | I | I | I | — | I | I | I | I | A | A |
| **M7 Rank** | I | — | A | I | A | I | — | A | I | — | — | — |
| **M8 Log** | I | A | A | A | A | I | A | — | A | I | I | — |
| **M9 Beacon** | A | — | I | A | I | I | I | A | — | — | — | — |
| **M10 AI** | I | A | A | A | — | I | — | I | — | — | I | A |
| **M11 Time** | I | — | A | A | I | A | — | I | — | I | — | — |
| **M12 Stamina** | A | I | I | A | I | A | — | — | — | A | — | — |

---

## Notable interactions explained

### I1 — Scan × Splices (Intended)
Lumen Sense raises scan speed and quality; Resonance Map raises range. This is the core
"power fantasy" synergy — investing in a splice should visibly improve the primary verb.

### I2 — Hazard × Splices (Intended)
Each hazard tier has a counter splice. This is the *access* loop: hazard creates demand, splice
satisfies it. Without this, hazards would be pure punishment.

### I3 — Tiers × Beacons (Intended)
Building a beacon resets the local tier origin, so the player can "push the frontier" and make
a formerly-deep biome shallow. This is the spatial progression loop and the reason beacons are
worth their escalating cost.

### I4 — Risk × Stamina (Intended)
Carrying heavy samples drains stamina faster (M12), and fainting loses samples (M3). This
creates a *weight-vs-safety* tension: the more you carry, the more fragile you are.

### I5 — Time × Hazard (Intended)
Night raises hazard in T3+ (M11 × M5). This makes the day/night cycle a planning tool, not
decoration.

### A1 — Scan × Hazard (Acceptable)
Scanning in a hostile biome is possible but the hazard meter keeps ticking. This is fine — it
creates urgency without blocking the verb. Monitor: if players feel they *cannot* scan in T4,
reduce hazard rate.

### A2 — Log × Rank (Acceptable)
Field-log milestones grant RD, which counts toward rank. This is a mild double-dip but bounded
by one-time milestone rewards. Monitor: ensure milestones are not a dominant income source.

### B1 — Re-scan farming (Bug — must fix)
Without the `rescan_multiplier = 0.4` guardrail, a player could stand at a beacon and re-scan a
logged species forever for infinite RD. **Fix:** re-scan pays 40% and the same species cannot
be re-scanned more than once per in-game day. `[PLACEHOLDER]`

### B2 — Sample duplication via save/load (Bug — must fix)
The current save manager serializes inventory. If a player samples, saves, analyzes, then loads,
they could duplicate RD. **Fix:** analysis must write to the save immediately (or analysis must
be idempotent per sample instance id). Add a `sample_instance_id` to each sample.

### B3 — Beacon radius overlap exploit (Bug — must fix)
If two beacons' safe radii overlap, a player could build a chain of cheap beacons to make the
whole planet safe. **Fix:** beacon cost growth (1.8×) already discourages this, but also cap
the number of *active* beacons at 6 and require a minimum spacing of 60 m. `[PLACEHOLDER]`

### B4 — Splice hot-swap during hazard (Bug — must fix)
Unequipping a hazard counter mid-hazard to equip something else could let a player dodge the
hazard. **Fix:** the 5 s unequip cost (M4) plus a rule that hazard counters cannot be unequipped
while the hazard meter is above 50. `[PLACEHOLDER]`

### B5 — Glide Weave × fall recovery (Acceptable, monitor)
Glide Weave slows falls, which could let a player survive a fall that should faint them. This is
acceptable (it is the splice's purpose) but monitor that it does not trivialize T4 traversal.

---

## Emergent strategies to playtest for

We *want* players to find these — they are the reward for a systemic design:

1. **The "clean sweep"** — a player who walks (never sprints) and scans from max range maximizes
   quality and RD/hour. *Intended emergent strategy.*
2. **The "bank run"** — a player who builds a beacon deep, then repeatedly fills a pack and banks
   it, minimizing travel. *Intended emergent strategy.*
3. **The "tier ladder"** — a player who builds beacons in a line to progressively shallow the
   frontier. *Intended emergent strategy.*
4. **The "night specialist"** — a player who equips Lumen Sense III + Spore Filter III and farms
   nocturnal rare spawns. *Intended emergent strategy.*

We do **not** want:
- Infinite RD loops (B1, B2).
- Hazard immunity via hot-swap (B4).
- Planet-wide safety via beacon spam (B3).

## Playtest instruction for testers

> "Your job is to **break** this. Find a way to get rich without risk, or to make the world
> safe, or to skip a tier. Report the exact steps." — incentivize adversarial playtesting.
