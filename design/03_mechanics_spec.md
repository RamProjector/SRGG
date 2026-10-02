# 03 — Mechanics Specification

Every mechanic below follows the same template: **Purpose · Player Fantasy · Input · Output ·
Success · Failure · Edge Cases · Tuning Levers · Dependencies**. Values marked `[PLACEHOLDER]`
are hypotheses; the authoritative numbers live in [`balance_config.json`](balance_config.json).

---

## M1 — Scan Quality (REVISED)

**Purpose:** Make observation a skill, not a button. Convert patience into reward.
**Player Fantasy:** "A clean scan from the right distance is worth more than a rushed one."
**Input:** Hold `interact` (`E`) while a `Scannable` is under the reticle.
**Output:** `quality ∈ [0.15, 1.0]` → RD via `RD_scan`; field-log entry with quality stamp.

**Formula (revised):**
```
quality = clamp( distance_factor − state_penalty + splice_bonus , 0.15 , 1.0 )
distance_factor = clamp( distance / target_range , 0.2 , 1.0 )   # farther = better, up to range
state_penalty   = 0.35 if target is fleeing else 0.0
splice_bonus    = +0.10 if Lumen Sense II+ equipped else 0.0
```

**Success Condition:** quality ≥ 0.75 → "Clean scan" feedback (gold reticle, distinct chime).
**Failure State:** quality < 0.35 → "Noisy scan" (grey reticle, muted chime); still pays, but little.
**Edge Cases:**
- Target flees *mid-scan* → quality recomputed at completion (penalty applies).
- Player sprints during scan → duration ×1.25 (existing rule, kept).
- Target at max range → distance_factor = 1.0 (best), but harder to hold steady (see M2).
- Re-scan of logged species → RD ×0.4 (anti-inflation guardrail).

**Tuning Levers:** `base_scan_rd`, `target_range`, `state_penalty`, `first_scan_bonus`,
`rescan_multiplier`, `splice_bonus`.
**Dependencies:** M2 (stability), M4 (splices), M6 (biome tier), Economy S1.

---

## M2 — Scan Stability (NEW)

**Purpose:** Give the scan a *skill expression* beyond distance — a reason to stand still.
**Player Fantasy:** "Holding steady on a skittish creature is a real act of field craft."
**Input:** Player movement + aim while scanning.
**Output:** A `stability` multiplier `∈ [0.6, 1.0]` applied to scan progress speed.

**Rules:**
- Standing still: `stability = 1.0`
- Walking: `stability = 0.85`
- Sprinting: `stability = 0.6` (and duration ×1.25, existing)
- Aim drift (mouse velocity above threshold): `stability −= 0.1` `[PLACEHOLDER]`

**Success Condition:** player learns to stop and aim → faster, cleaner scans.
**Failure State:** sprint-scanning is possible but slow and low-quality — a *soft* punishment.
**Edge Cases:** stability never drops below 0.6 (never fully blocks progress); glide-weave
mid-air scanning uses walking stability.
**Tuning Levers:** `stability_walk`, `stability_sprint`, `aim_drift_penalty`.
**Dependencies:** M1, player controller.

---

## M3 — Sample Risk & Banking (NEW — the tension engine)

**Purpose:** Create the bank-vs-push decision that defines the session loop.
**Player Fantasy:** "Everything I'm carrying is on the line until I get it home."
**Input:** Sampling (existing) + returning to a beacon to analyze.
**Output:** Samples are **carried** (weight-limited, at risk) until analyzed at a beacon.

**Rules:**
1. Samples enter inventory (existing weight system).
2. **Carried samples are lost** if the player faints (hazard collapse, M5) or is force-retreated.
3. At a beacon, `Analyze` consumes all carried samples → RD (S2) + field-log credit.
4. RD already banked is **never** lost (we punish greed, not curiosity — P2).

**Success Condition:** player returns with a full pack and converts it → big RD burst.
**Failure State:** player faints deep → loses the pack → learns to bank earlier.
**Edge Cases:**
- Partial analysis: player may analyze a subset (choose which samples to bank).
- Faint with zero samples: no loss, only time (keeps early game forgiving).
- Beacon destroyed/out of range: nearest *active* beacon is the bank point.
**Tuning Levers:** `faint_sample_loss_ratio` (default 1.0 = all lost), `carry_weight_slowdown`.
**Dependencies:** M5 (hazards), inventory, beacon, Economy K4/S2.

---

## M4 — Splice Tiers & Weave Capacity (REVISED)

**Purpose:** Turn a one-time unlock list into a long-term build with real opportunity cost.
**Player Fantasy:** "My loadout is a sentence I write — three choices that define this run."
**Input:** Spend RD at the beacon to upgrade; equip/unequip within capacity.
**Output:** Splices gain tiers I/II/III with escalating effects; capacity caps equips.

**Tier effects (examples):**

| Splice | Tier I | Tier II | Tier III |
|--------|--------|---------|----------|
| Glide Weave | slow fall | +air control | +updraft ride |
| Spore Filter | fog −60% | fog −75% + hazard resist | immune to spore hazard |
| Lumen Sense | scan +30% speed | +0.10 quality | reveals hidden targets |
| Resonance Map | +50% scan range | reveals rumours | reveals rare spawns |

**Weave capacity:** starts at **3**, +1 at Research Rank 3, 6, 10 `[PLACEHOLDER]`.
**Success Condition:** player feels a genuine trade-off when equipping a 4th splice.
**Failure State:** capacity too high → no decision → boring (see loop health check).
**Edge Cases:** unequipping mid-expedition is allowed but costs 5 s (prevents hot-swap abuse).
**Tuning Levers:** `weave_capacity_base`, `capacity_rank_steps`, `splice_upgrade_base_cost`,
`tier_growth`.
**Dependencies:** Economy K1, M1, M5, M6.

---

## M5 — Environmental Hazards (NEW — the risk source)

**Purpose:** Provide non-lethal pressure so the world can hurt without combat (P1).
**Player Fantasy:** "The deep biomes are hostile places I must prepare for."
**Input:** Biome + time + equipped splices.
**Output:** A `hazard_meter ∈ [0, 100]` that fills in hostile biomes; at 100 → faint.

**Hazard types by biome tier:**

| Tier | Biomes | Hazard | Counter |
|------|--------|--------|---------|
| T1 | Bloomfields, Fungal Wetland | none | — |
| T2 | Relay Scar, Twilight Ridge | spore density | Spore Filter |
| T3 | Crystal Canopy, Ember Mire, Saltwind Dunes | heat / cold | Thermal Weave |
| T4 | Tidewater, Deepsea, Hollowroot, Crystal Grotto | pressure / darkness | Pressure Shell |

**Rules:**
- Hazard fills at `hazard_rate` per second in a hostile biome without the counter.
- With the counter equipped, fill rate ×0.25 `[PLACEHOLDER]`.
- At 100: player **faints** → respawn at last beacon, **lose carried samples** (M3).
- Hazard drains at `hazard_regen` per second in safe biomes / at beacons.
- HUD shows a hazard meter (mirrors the stamina bar, different colour).

**Success Condition:** player feels the world push back and prepares accordingly.
**Failure State:** hazard too fast → frustrating; too slow → ignorable. Tune to ~90 s to faint
in a T4 biome without a counter `[PLACEHOLDER]`.
**Edge Cases:** hazard pauses while at a beacon; night increases hazard rate ×1.2 in T3+.
**Tuning Levers:** `hazard_rate_by_tier`, `counter_multiplier`, `hazard_regen`, `night_multiplier`.
**Dependencies:** M3, M4, M6, planetary world, HUD.

---

## M6 — Biome Tiers & Distance Gating (NEW)

**Purpose:** Make the seamless planet a difficulty curve, not decoration (P3).
**Player Fantasy:** "The further I walk from home, the wilder and richer it gets."
**Input:** Player distance from the nearest beacon (wrapped distance).
**Output:** A `tier ∈ {1,2,3,4}` that scales rewards, hazards, and species rarity.

**Rules:**
- Tier is derived from wrapped distance to the nearest active beacon:
  - T1: 0–40 m, T2: 40–90 m, T3: 90–150 m, T4: 150 m+ `[PLACEHOLDER]`
- Tier multiplies scan/analyze RD (S1/S2) and hazard rate (M5).
- Higher tiers spawn rarer species (higher first-scan bonus, better samples).
- Building a beacon **resets the local tier origin**, letting the player "push the frontier".

**Success Condition:** player can *feel* the tier rise and chooses when to push.
**Failure State:** tiers invisible → player confused why rewards changed. Fix: HUD tier badge +
biome-transition notification (existing) + a subtle audio shift.
**Edge Cases:** at the planet seam, wrapped distance is used (existing `wrapped_distance`).
**Tuning Levers:** `tier_distance_bands`, `tier_reward_multipliers`, `tier_hazard_multipliers`.
**Dependencies:** planetary world, M5, Economy S1/S2, beacon network.

---

## M7 — Research Rank & Tool Blueprints (NEW)

**Purpose:** A meta-progression spine that gates content and gives RD a long-term purpose.
**Player Fantasy:** "My research is making me permanently more capable."
**Input:** Total RD earned (lifetime, not current balance).
**Output:** Rank ups → +Weave capacity, tool blueprints, cosmetic log stamps.

**Rank curve (lifetime RD):**
```
rank_threshold(n) = round( 100 × n^1.6 )   # n = rank number
```
| Rank | Lifetime RD | Reward |
|------|-------------|--------|
| 1 | 100 | +1 Weave capacity (→4) |
| 2 | 303 | Signal Array blueprint |
| 3 | 600 | +1 Weave capacity (→5) |
| 4 | 1,000 | Thermal Weave blueprint |
| 5 | 1,500 | Rare-spawn tracking |
| 6 | 2,100 | +1 Weave capacity (→6) |
| 10 | 5,000 | Pressure Shell blueprint |

**Success Condition:** every rank feels like a real capability jump.
**Failure State:** ranks too fast → no aspiration; too slow → grind. Target ~1 rank per 2–3
expeditions early, slowing to ~1 per 5 late `[PLACEHOLDER]`.
**Edge Cases:** lifetime RD never decreases (spending does not lower rank).
**Tuning Levers:** `rank_base`, `rank_exponent`, `rank_rewards`.
**Dependencies:** Economy, M4, M6.

---

## M8 — Field Log & Discovery (REVISED)

**Purpose:** The trophy case and the completionist track (P5).
**Player Fantasy:** "My log is a record of everything I've understood on this world."
**Input:** Successful scans/samples.
**Output:** Per-species entries with best-quality stamp, habitat, risk, and count.

**Rules:**
- Each species logs: first-scan date, best quality, times scanned, sample count.
- Completing a biome's log → milestone reward (S3) + a log stamp.
- Rare species only appear in T3+ and at certain times of day (night for Lumen Moth variants).
**Success Condition:** player opens the log to admire progress and plan next targets.
**Failure State:** log is a flat list with no completion signal → no pull. Fix: per-biome
completion bars.
**Tuning Levers:** `biome_completion_reward`, `rare_spawn_rates`.
**Dependencies:** M1, M6, Economy S3.

---

## M9 — Beacon Network (REVISED)

**Purpose:** The spatial sink and the "empire" long-term goal.
**Player Fantasy:** "I'm extending the frontier of safe ground, one beacon at a time."
**Input:** Spend RD + signal shards at a build site.
**Output:** A new active beacon: bank point, respawn point, tier-origin reset, safe radius.

**Rules:**
- Build cost escalates: `100 × 1.8^(beacons_built)` RD + 2 signal_shard `[PLACEHOLDER]`.
- Each beacon has a safe radius (default 15 m) where hazard drains and samples can be banked.
- Upgrading a beacon's radius: 80 RD per +5 m.
- Beacons are the *only* bank points (M3) — so the network defines the risk map.
**Success Condition:** player plans a beacon route to reach a distant biome.
**Failure State:** beacons too cheap → no risk; too expensive → no reach. Tune to ~1 beacon per
3–4 expeditions mid-game.
**Tuning Levers:** `beacon_base_cost`, `beacon_cost_growth`, `beacon_safe_radius`, `radius_upgrade_cost`.
**Dependencies:** M3, M5, M6, Economy K3.

---

## M10 — Creature Behaviour as a Data Lever (REVISED)

**Purpose:** Make the grazer's state machine *matter* to the economy, not just look alive.
**Player Fantasy:** "A calm creature gives clean data; a spooked one gives noise."
**Input:** Player noise (sprint), proximity, time of day.
**Output:** Creature state (forage/alert/flee) → scan quality penalty (M1) and sample quality.

**Rules (extends existing grazer):**
- `forage` → best scan quality (no penalty).
- `alert` → creature stops and looks (easier to hit, no penalty) — the *reward* for careful approach.
- `flee` → −0.35 quality (M1) and sample quality ×0.7.
- Sprinting raises effective alert range (existing) — so *sneaking is economically optimal*.
**Success Condition:** players discover that walking beats sprinting for data.
**Failure State:** penalty invisible → players never learn. Fix: HUD shows "Spooked −35%".
**Tuning Levers:** `flee_quality_penalty`, `sample_quality_flee_mult`, `alert_range`, `base_noise_radius`.
**Dependencies:** M1, M3, grazer AI.

---

## M11 — Time of Day as a Modifier (REVISED)

**Purpose:** Give the existing 4-minute day/night cycle mechanical weight.
**Player Fantasy:** "Some things only come out at night."
**Input:** `time_of_day` (existing).
**Output:** Modifiers to spawns, hazard, and scan targets.

**Rules:**
- Night: rare nocturnal species spawn (Lumen Moth variants); hazard rate ×1.2 in T3+.
- Dawn/Dusk: "golden hour" — scan quality +0.05 `[PLACEHOLDER]` (reward for timing).
- Day: baseline.
**Success Condition:** players plan expeditions around the cycle.
**Failure State:** cycle too fast to plan around (4 min is short) → consider 6–8 min `[PLACEHOLDER]`.
**Tuning Levers:** `day_length_seconds`, `night_hazard_multiplier`, `golden_hour_bonus`.
**Dependencies:** game_state, M5, M8.

---

## M12 — Stamina & Sprint Economy (REVISED)

**Purpose:** Make movement a resource decision, not a free toggle.
**Player Fantasy:** "Sprinting is a cost I pay to save time — and it spooks the wildlife."
**Input:** Sprint (`Shift`).
**Output:** Stamina drain; exhausted → slow; noise → creature alert (M10).

**Rules (extends existing):**
- Keep existing drain/regen/exhaustion.
- Add: sprinting while carrying heavy samples drains stamina ×1.3 `[PLACEHOLDER]` (weight pressure).
- Add: exhausted state also reduces scan stability (M2) — you can't scan well when winded.
**Success Condition:** players weigh time vs. data quality vs. stamina.
**Failure State:** stamina irrelevant → remove or strengthen. Tune so a full sprint lasts ~5 s.
**Tuning Levers:** `stamina_drain_per_second`, `stamina_regen_per_second`, `carry_drain_multiplier`.
**Dependencies:** M2, M10, inventory.

---

## Mechanic dependency graph

```
M6 Biome Tiers ──┬──> M5 Hazards ──> M3 Sample Risk ──> Economy K4
                 ├──> M1 Scan Quality ──> Economy S1
                 └──> M8 Field Log ──> Economy S3
M4 Splices ──┬──> M1 (bonus)
             ├──> M5 (counters)
             └──> M2 (stability)
M7 Research Rank ──> M4 (capacity) + M9 (blueprints)
M9 Beacons ──> M3 (bank) + M6 (tier origin)
M10 Creature AI ──> M1 + M3
M11 Time ──> M5 + M8
M12 Stamina ──> M2 + M10
```

**Minimum viable complexity note:** M2 (stability) and M11 (time modifiers) are the two
mechanics most likely to be cut if scope tightens — they add polish, not structure. M3, M5, M6,
M7, M9 are **load-bearing** and must ship together for the loop to close.
