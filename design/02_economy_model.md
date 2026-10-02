# 02 — Economy Model

## The problem with the current economy

Today: `scan → XP (no spend)`, `sample → auto-unlock splice (one-time)`. After four samples the
economy is **saturated**: nothing is consumed, nothing is spent, nothing is scarce. There is no
supply, no demand, no equilibrium — so there is no reason to keep playing.

## The fix: two currencies, one consumed input

| Resource | Type | Source | Sink | Why it exists |
|----------|------|--------|------|---------------|
| **Research Data (RD)** | Soft currency, spendable | Scanning (quality-scaled) + analyzing samples | Splice upgrades, tool blueprints, beacon builds | The *spend* that makes scanning matter |
| **Samples** | Physical, weight-limited, **at risk** | Sampling creatures/flora | **Consumed** by analysis at the beacon | The *risk* that makes trips matter |
| **Weave Capacity** | Hard cap (not currency) | Research Rank ups | Equipping splices | The *scarcity* that makes loadouts matter |

**Key change:** samples are no longer a one-time unlock trigger. They are a **consumed input**
that converts to RD. This single change creates supply (gather), demand (analyze), and a sink
(consumption) — the three things the current economy lacks.

---

## Sources (faucets)

### S1 — Scanning (primary, repeatable)
```
RD_scan = round( base_scan_rd × quality × biome_tier_multiplier × first_scan_bonus )
```
- `base_scan_rd = 10` `[PLACEHOLDER]`
- `quality ∈ [0.15, 1.0]` (distance + calmness + splice modifiers)
- `biome_tier_multiplier`: T1 = 1.0, T2 = 1.6, T3 = 2.4, T4 = 3.5 `[PLACEHOLDER]`
- `first_scan_bonus = 2.0` for a species never logged, else `1.0`

**Rationale:** scanning is the *safe* faucet — it always pays, but pays little. It rewards
patience (quality) and exploration (tier, first-scan). A perfect T1 first scan = 20 RD; a
perfect T4 first scan = 70 RD. This is the "always one more thing" drip.

### S2 — Sample analysis (primary, bursty)
```
RD_analyze = round( sample_base_rd × sample_quality × biome_tier_multiplier )
```
- `sample_base_rd`: organic_unit 15, spore_cluster 12, lumen_dust 8, signal_shard 30 `[PLACEHOLDER]`
- `sample_quality` = the quality captured at sample time (0.15–1.0)
- Samples are **consumed** on analysis.

**Rationale:** analysis is the *bursty* faucet — a full pack of good samples is a big payday,
which is exactly why carrying them is tense. Signal shards are the "rare ore" (high value, low
stack, heavy).

### S3 — Discovery milestones (one-time)
- First scan of a species: +25 RD bonus `[PLACEHOLDER]`
- Complete a biome's field log: +150 RD + a tool blueprint `[PLACEHOLDER]`
- Chart a new region: +1 RD per 1% coverage `[PLACEHOLDER]`

**Rationale:** milestone faucets give the completionist a parallel track and reward breadth.

---

## Sinks (drains)

### K1 — Splice upgrades (primary sink, escalating)
Upgrade a splice tier I→II→III. Cost escalates super-linearly so the sink never saturates:
```
cost(tier) = round( base_cost × tier_growth^(tier-1) )
```
- `base_cost = 120` RD, `tier_growth = 2.6` `[PLACEHOLDER]`
- Tier II = 120 RD, Tier III = 312 RD, (future IV = 811 RD)

**Rationale:** super-linear growth means each upgrade is a meaningful goal, and the sink
outruns income forever — no terminal state (P5).

### K2 — Tool blueprints (gates, one-time)
Tools gate biome access (see [Mechanics](03_mechanics_spec.md)). Each is a one-time RD sink:
- Thermal Weave (T3 heat biomes): 200 RD
- Pressure Shell (T4 ocean/cave): 350 RD
- Signal Array (long-range rumour detection): 150 RD `[PLACEHOLDER]`

**Rationale:** tools convert RD into *access*, which converts into *higher-tier income* — a
virtuous loop that pulls the player outward (P3).

### K3 — Beacon network (repeatable sink, spatial)
Build a new beacon: `cost = 100 × 1.8^(beacons_built)` RD + 2 signal_shard `[PLACEHOLDER]`
Upgrade a beacon's safe radius: 80 RD per +5 m `[PLACEHOLDER]`

**Rationale:** beacons are the *spatial* sink — they extend the safe range, letting the player
push deeper. This is the long-term "empire" goal and a repeatable RD drain.

### K4 — Sample loss (the risk sink)
On faint (hazard/stamina collapse) or forced retreat, **carried samples are lost** (RD already
banked is kept). This is not a currency sink but a *stakes* sink — it is what makes K1–K3 feel
like they cost something.

---

## Equilibrium model

Let:
- `I` = RD income per expedition
- `C` = RD cost of the next upgrade
- `E` = expeditions needed for the next upgrade = `C / I`

**Target:** `E` should sit in a **3–6 expedition band** for the *current* progression tier.
Below 3 → upgrades feel free (no aspiration). Above 6 → grind (no momentum).

| Progression stage | Typical I (RD/expedition) | Next sink C | E (expeditions) | Verdict |
|---|---|---|---|---|
| Early (T1 only) | ~60 | 120 (splice II) | 2.0 | Slightly fast — acceptable for onboarding |
| Early-mid (T1–T2) | ~110 | 200 (Thermal Weave) | 1.8 | Fast — intentional (unlock momentum) |
| Mid (T2–T3) | ~180 | 312 (splice III) | 1.7 | Fast — but competes with beacon sink |
| Mid-late (T3) | ~260 | 350 (Pressure Shell) | 1.3 | Fast — gated by *access*, not RD |
| Late (T3–T4) | ~420 | 811 (splice IV) | 1.9 | Healthy |
| Endgame (T4) | ~600 | 1,800 (beacon #4) | 3.0 | Healthy |

> **Note:** the early band is deliberately fast (1.3–2.0) because *onboarding momentum* beats
> *aspiration* in the first hour. The band widens toward 3.0 as the player matures. `[PLACEHOLDER]`

**Solvency check:** because K1/K3 costs grow geometrically (2.6×, 1.8×) while income grows
roughly linearly with tier (1.6× per tier), the sink **always outruns the faucet** in the long
run. There is no infinite-money loop. Verified by the paper simulation in
[`balance_sheets/economy_flow.csv`](balance_sheets/economy_flow.csv).

---

## Inflation detection (define the metric before it breaks)

**Metric:** `RD_per_active_hour` = total RD earned ÷ hours played, measured per progression tier.

**Threshold:** if `RD_per_active_hour` at a given tier exceeds **1.5× the design target** for
that tier for two consecutive playtest sessions, trigger a balance pass.

| Tier | Design target RD/hour | Alert threshold |
|------|----------------------|-----------------|
| T1 | 300 | 450 |
| T2 | 550 | 825 |
| T3 | 900 | 1,350 |
| T4 | 1,500 | 2,250 |

**Guardrails against runaway inflation:**
1. **Diminishing scan returns** — re-scanning an already-logged species pays 40% RD `[PLACEHOLDER]`.
2. **Sample consumption** — samples cannot be hoarded as value; they must be spent to convert.
3. **Weight cap** — the inventory weight limit caps how much value one trip can carry.
4. **Tier gating** — high-tier income requires tools, which require RD, which requires lower tiers.

---

## Player archetype coverage

| Archetype | Need | Sink that serves them |
|-----------|------|----------------------|
| **Completionist** | Prestige, "100%" | Field log completion, planet survey %, rare spawns |
| **Optimizer** | Efficiency, builds | Splice tiers, loadout theory-crafting, quality-maxing |
| **Explorer** | Novelty, distance | Beacon network, tool-gated biomes, rumours |
| **Casual** | Low-pressure progress | Scan-only income (safe faucet), milestone bonuses |

Every archetype has a faucet they enjoy and a sink that pulls them forward. No archetype is
forced into a playstyle they dislike (P1: non-lethal; casual players never *must* risk samples).

---

## Economy invariants (must hold in every build)

1. **No infinite loop:** no combination of actions yields RD without consuming time or risk.
2. **No dead end:** every RD balance has a purchasable sink at or below it.
3. **No forced loss:** a player can always choose the safe faucet (scanning) and still progress.
4. **No saturation:** the top sink cost always exceeds the player's current balance.
5. **Risk is opt-in:** sample loss only occurs if the player chose to carry samples outward.
