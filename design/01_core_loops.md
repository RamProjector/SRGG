# 01 — Core Loops

## The fun hypothesis (the one thing that must feel good)

> **"Spotting something new in the distance, deciding whether to risk the trip to it, and
> bringing back data that makes me permanently more capable."**

If that sentence is not true in a playtest, nothing else in this document matters. Every
system below exists to make that sentence true more often.

---

## Moment-to-Moment (0–30 seconds)

| Beat | Action | Feedback | Reward |
|------|--------|----------|--------|
| 1 | Player spots a creature/prop and aims | Reticle locks, prompt appears, subtle audio ping | *Anticipation* |
| 2 | Player holds `E` to **scan** | Progress ring fills; creature reacts (calm = clean) | Scan quality % + Research Data |
| 3 | Player holds `E` to **sample** | Longer hold; creature may flee if spooked | Physical sample enters inventory |
| 4 | Player moves on | Stamina drains if sprinting; hazard meter ticks in deep biomes | *Tension* |

**Design intent:** the 30-second loop is *observe → act → read feedback*. It must be legible
without a tutorial after the first two repetitions.

**Key lever:** scan quality. Distance, target calmness, and equipped splices all move it. A
clean scan should *feel* different from a sloppy one (audio, colour, XP pop).

---

## Session Loop (5–30 minutes) — "The Expedition"

```
        ┌──────────────────────────────────────────────────────────┐
        │  1. PREP at beacon: spend Research Data, equip splices,   │
        │     choose a target biome / rumour                        │
        └───────────────────────────┬──────────────────────────────┘
                                    ▼
        ┌──────────────────────────────────────────────────────────┐
        │  2. TRAVERSE outward: biome tiers rise with distance;     │
        │     hazards intensify; stamina + hazard meters pressure   │
        └───────────────────────────┬──────────────────────────────┘
                                    ▼
        ┌──────────────────────────────────────────────────────────┐
        │  3. GATHER: scan (Research Data) + sample (physical,      │
        │     weight-limited, AT RISK)                              │
        └───────────────────────────┬──────────────────────────────┘
                                    ▼
        ┌──────────────────────────────────────────────────────────┐
        │  4. DECIDE: bank now (return) or push one more biome?     │
        │     ← the core tension of the game                        │
        └───────────────────────────┬──────────────────────────────┘
                                    ▼
        ┌──────────────────────────────────────────────────────────┐
        │  5. RETURN to beacon: ANALYZE samples → Research Data,    │
        │     log discoveries, unlock/upgrade splices & tools       │
        └──────────────────────────────────────────────────────────┘
```

**Goal:** complete one *expedition* — leave the beacon, gather, and return alive with data.
**Tension:** carried samples are lost if the player faints (hazard/stamina collapse) or is
forced to retreat; the further out, the more is at stake.
**Resolution:** banking converts risk into permanent capability. A failed expedition still
teaches (partial Research Data is kept — see P2, we punish *greed*, not *curiosity*).

**Session length target:** 8–15 min for a shallow run, 20–30 min for a deep run. `[PLACEHOLDER]`

---

## Long-Term Loop (hours–weeks) — "The Survey"

| Layer | Progression | Retention hook |
|-------|-------------|----------------|
| **Research Rank** | Total Research Data → rank → +Weave capacity, tool blueprints | "One more rank unlocks a 4th splice slot" |
| **Splice tiers** | Spend RD to upgrade a splice I→II→III | "My Glide Weave is one upgrade from crossing the chasm" |
| **Field log** | Discover every species per biome | Completionist trophy case; rare spawns |
| **Planet survey** | Chart coverage % of the globe | "I've only mapped 40% of the planet" |
| **Beacon network** | Build/upgrade beacons to extend safe range | "A new beacon lets me reach the Deepsea Shelf" |

**No terminal state:** sinks escalate super-linearly (see [Economy](02_economy_model.md)), so
there is always a next upgrade. The field log can be *completed* per biome but the planet is
large enough that full completion is a long-tail goal, not a wall.

---

## Loop health checks (define "broken" before playtesting)

| Symptom | Diagnosis | Fix lever |
|---------|-----------|-----------|
| Player never leaves the first biome | Tier-1 rewards too generous, or no pull outward | Raise tier-1 diminishing returns; add a visible rumour/signal |
| Player never returns to the beacon | Return trip too punishing / no sink | Reduce hazard ramp; make analysis rewards legible |
| Player hoards and never banks | Loss aversion too weak | Increase sample-loss stakes; add a "carry weight slows you" pressure |
| Player equips the same 3 splices forever | Capacity too generous / splices not situational | Keep capacity scarce; add biome-specific splice value |
| Session ends with no hook | No forward signal | Always surface one "unresolved signal" at session end |

**Success criteria for the first playtest of this overhaul:**
- ≥ 80% of testers leave the starting biome within 10 minutes.
- ≥ 70% of testers return to the beacon at least twice per session.
- Testers can articulate the bank-vs-push decision unprompted.
- No tester reports "I ran out of things to do" within a 30-minute session.
