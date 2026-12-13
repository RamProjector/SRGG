# 04 — Progression & Onboarding

## Progression spine

```
Research Rank (lifetime RD)  ──> Weave capacity + tool blueprints
        │
        ├── Splice tiers (RD sink)      ──> behavioural power
        ├── Tool blueprints (RD sink)   ──> biome access
        └── Beacon network (RD sink)    ──> safe range / frontier
Field Log (discoveries)      ──> completionist track + milestone RD
Planet Survey (coverage %)   ──> long-tail exploration goal
```

**Design intent:** three parallel tracks (power, access, space) so different archetypes always
have a goal, and no single track can be "finished" quickly.

---

## Research Rank curve

```
rank_threshold(n) = round( 100 × n^1.6 )
```

| Rank | Lifetime RD | Cumulative expeditions (est.) | Reward |
|------|-------------|-------------------------------|--------|
| 1 | 100 | ~2 | +1 Weave capacity (→4) |
| 2 | 303 | ~4 | Signal Array blueprint |
| 3 | 600 | ~7 | +1 Weave capacity (→5) |
| 4 | 1,000 | ~10 | Thermal Weave blueprint |
| 5 | 1,500 | ~14 | Rare-spawn tracking |
| 6 | 2,100 | ~18 | +1 Weave capacity (→6) |
| 8 | 3,400 | ~26 | Beacon radius upgrade discount |
| 10 | 5,000 | ~36 | Pressure Shell blueprint |

`[PLACEHOLDER]` — tune so early ranks land every 2–3 expeditions and late ranks every 5.

**Why `n^1.6`:** sub-quadratic so it never becomes a wall, super-linear so it never saturates.
Matches the sink growth philosophy (Economy K1).

---

## Splice tier progression

| Splice | Unlock source | Tier I cost | Tier II | Tier III |
|--------|---------------|-------------|---------|----------|
| Glide Weave | organic_unit sample | free (unlock) | 120 RD | 312 RD |
| Spore Filter | spore_cluster sample | free | 120 RD | 312 RD |
| Lumen Sense | lumen_dust sample | free | 120 RD | 312 RD |
| Resonance Map | signal_shard sample | free | 120 RD | 312 RD |
| Thermal Weave | Rank 4 blueprint | 200 RD | 400 RD | 1,040 RD |
| Pressure Shell | Rank 10 blueprint | 350 RD | 700 RD | 1,820 RD |
| Signal Array | Rank 2 blueprint | 150 RD | 300 RD | 780 RD |

`[PLACEHOLDER]` — `cost(tier) = round(base × 2.6^(tier-1))`.

**Design intent:** the four starter splices are *earned by playing* (sample → unlock), then
*invested in* (RD → tier). Tools are *earned by ranking* (RD → blueprint), then invested in.
This gives both a "discover" and a "master" phase to every ability.

---

## Onboarding flow (first 10 minutes)

### Beat 1 — Core verb in 30 seconds (guaranteed success)
- Player spawns at the beacon. Objective: "Scan the Bloomfields grazer."
- The grazer is placed **calm and close** (forage state, ~6 m). No failure possible.
- First scan is **scripted to succeed** at quality ≥ 0.8 regardless of distance (tutorial grace).
- Reward: +20 RD, "Clean scan" feedback, field-log entry.

### Beat 2 — Sample and the weight lesson (2–4 min)
- Objective: "Collect a biological sample."
- Player samples the grazer → `organic_unit` enters inventory → **Glide Weave unlocks**.
- HUD shows weight (0.8 / 25.0). A second sample is offered to teach stacking/weight.

### Beat 3 — The first sink (4–6 min)
- Objective: "Return to the beacon and analyze your sample."
- Analysis consumes the sample → +15 RD → **first splice upgrade available** (Glide Weave II).
- Player spends RD → feels the loop close for the first time.

### Beat 4 — The first risk (6–8 min)
- Objective: "Follow the signal to the Relay Scar." (T2 biome, 45 m out)
- Player crosses into T2 → hazard meter appears (spore density) → learns pressure exists.
- A signal shard is visible; sampling it is the first *optional* risk (heavier, farther).

### Beat 5 — The hook (8–10 min)
- On returning, a **rumour** surfaces: "Unusual resonance detected 120 m east — beyond safe range."
- This is the session-end hook: a visible, unresolved goal that requires a beacon or a tool.
- Player ends session wanting "one more trip."

### Onboarding checklist
- [x] Core verb (scan) introduced within 30 seconds of first control
- [x] First success guaranteed — no failure possible in tutorial beat 1
- [x] Each new mechanic introduced in a safe, low-stakes context (sample → sink → risk)
- [x] Player discovers at least one mechanic through exploration (the T2 hazard)
- [x] First session ends on a hook (the rumour)

---

## Difficulty curve (target)

| Session | Player state | Intended experience |
|---------|--------------|---------------------|
| 1 | T1 only, 1 splice | Learn verbs, close the loop once |
| 2–3 | T1–T2, 2 splices | First risk, first tool, first beacon decision |
| 4–6 | T2–T3, 3–4 splices | Build identity, push frontier, first faint |
| 7–12 | T3–T4, 5–6 splices | Mastery, beacon network, rare species |
| 13+ | T4, all tools | Completionist long tail, planet survey |

**Failure definition (know what "broken" looks like):**
- Player stuck in T1 after 3 sessions → tier pull too weak.
- Player never faints → hazard too weak.
- Player faints constantly → hazard too strong / counters too expensive.
- Player has all splices by session 6 → sinks too cheap.

---

## Retention hooks

| Hook | Type | Cadence |
|------|------|---------|
| Rumour signals | Curiosity | Every session end |
| Rank-up | Progression | Every 2–5 expeditions |
| Biome log completion | Completion | Per biome |
| Rare nocturnal spawns | Novelty | Night cycle |
| Beacon network | Empire | Long-term |
| Planet survey % | Long tail | Continuous |

**No daily-login streak** — Seedrift is a session-based exploration game, not a live-service
game. Commitment devices here are *spatial* (beacons) and *knowledge* (field log), not
time-gated. This is a deliberate ethical choice: we do not manufacture obligation.
