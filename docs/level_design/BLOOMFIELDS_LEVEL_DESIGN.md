# Level: Bloomfields Landing (SRGG / Seedrift) — Level Design Document

**Author:** LevelDesigner (spatial architect pass)
**Repo:** `RamProjector/SRGG` @ `main`
**Scope:** The playable Bloomfields vertical slice (`scenes/main/main.tscn` + `scripts/world/*`)
**Status:** Blockout revision — design decisions lock here, before any art pass.

---

## 1. Intent

**Player Fantasy**
You are a lone field xenobiologist dropped onto an alien world that is *alive and luminous*. You are not a soldier. Your power is **attention** — you read a creature's behaviour, approach it on its terms, and record it. The planet is the antagonist, not a monster.

**Pacing Arc**
`Arrival (awe) → Orientation (teach) → Approach (tension) → Discovery (release) → Escalation (pressure) → Resolution (mastery)`

**New Mechanic Introduced**
The **scan → sample loop** (hold `E`). It is taught *spatially*, not with text:
1. The player spawns facing a **lit landmark** (the Field Beacon) so the first thing they do is walk toward a goal.
2. The **Lumen Moth** orbits the beacon — a moving, harmless, high-contrast target that teaches "aim at a thing and hold E" with zero risk.
3. The **Grazer** is placed *beyond* the moth, so the player has already learned the verb before meeting the creature that can flee.

**Narrative Beat**
The Bloomfields are a **survey site that was abandoned mid-work**. The Relay Obelisk network is broken; the Field Beacon is the last working node. The player is re-establishing a survey that someone else started and did not finish. This is told entirely through prop placement (see §6).

**The One Moment To Remember**
Standing in the luminous pool basin at dusk, watching the Lumen Moth circle the beacon while the Grazer grazes 12 m away — the moment the player realises the world is *readable* and they are safe enough to be curious.

---

## 2. Layout Specification

| Property | Value |
|---|---|
| **Shape Language** | Hub-and-spoke (beacon hub → three radial discovery spokes) |
| **Estimated Playtime** | 4–6 minutes for the full loop |
| **Critical Path Length** | ~34 m (spawn → beacon → moth → grazer → shard → return) |
| **Optional Areas** | 2 — the Luminous Pool basin (story reward) and the Relay Scar edge (resource reward) |
| **Playable Extent** | 18 m radius (clipmap `playable_extent = 18.0`) |
| **Prop Budget** | 40 authored props across 8 categories |

### Shape rationale
The current build is a **flat 40×40 m box with a random prop scatter**. That is a *sandbox*, not a *level*: it has no legible path, no pacing, and no reason to move in any direction. This revision converts it to a **hub-and-spoke** layout:

- The **Field Beacon** is the hub — the only tall, warm-lit, man-made silhouette. It is visible from spawn and from every spoke.
- Three **spokes** radiate from the hub, each with a distinct *read* (colour + silhouette + light temperature) so the player can tell them apart at a glance:
  - **North spoke — "The Approach"** (cool cyan, low reeds): the Grazer's grazing ground. Teaches stealth.
  - **East spoke — "The Scar"** (amber/violet, broken obelisks): the Relay Scar edge. Resource reward.
  - **West spoke — "The Basin"** (deep teal, luminous pools): the story reward. Environmental narrative.
- The **spawn** sits on the south edge of the hub, facing north toward the beacon, so the critical path is a straight read on frame one.

---

## 3. Pacing Chart

| Time | Activity | Tension | Spatial Beat | Notes |
|---|---|---|---|---|
| 0:00 | Arrival | Low | Spawn plateau, beacon lit ahead | Awe; no threat; beacon is the only bright vertical |
| 0:30 | Orientation | Low | Walk the hub apron | Moth crosses the view — first moving target |
| 1:00 | Teach (safe) | Low | Scan the Lumen Moth | Zero-risk scan; teaches hold-`E` |
| 1:45 | Approach | Medium | North spoke, reed cover | Grazer alert range 6 m; sprint noise extends it |
| 2:30 | Discovery | Low→High | Scan the Grazer | Quality scales with distance + calm state |
| 3:15 | Escalation | High | Sample the Grazer | 5 s hold; grazer may flee; sprint slows the hold |
| 4:00 | Release | Low | Return to beacon | Craft Resonance Map (2 shards) |
| 4:30 | Exploration | Low | East spoke → shard | Optional resource; obelisk landmark |
| 5:15 | Resolution | Low | West spoke → basin | Story payoff; safe vantage; loop closes |

**Target:** pacing chart matches actual playtest timing within 20%.

---

## 4. Encounter List

| ID | Type | Actor | Count | Tactical Options | Fallback Position |
|---|---|---|---|---|---|
| E01 | Tutorial (non-combat) | Lumen Moth | 1 | Scan from any distance; it orbits, so lead the reticle | Beacon base (moth returns to it) |
| E02 | Stealth approach | Bloomfields Grazer | 1 | (a) Walk slowly from reed cover; (b) circle wide and scan at range; (c) sprint-bait it away, then scan the calm return | Root Arch at north spoke mouth |
| E03 | Timed hold | Bloomfields Grazer (sampling) | 1 | (a) Sample while it forages; (b) sample while it is *alert* (it stops and faces you — best window); (c) deter it, then sample on the return | Reed cluster / root arch |
| E04 | Resource pickup | Resonant Signal Shard | 1 | Scan from the obelisk line; no threat | Relay Obelisk (east spoke) |
| E05 | Story beat (no combat) | Luminous Pool basin | 1 | Observe; safe vantage | Basin rim |

**Encounter rules enforced by this layout:**
- Every encounter has **entry read time** — the player sees the actor before entering its engagement range (reed cover is placed *between* the spoke mouth and the grazer, not on top of it).
- Every encounter has **≥2 tactical approaches** (see table).
- Every encounter has a **spatially obvious fallback** (a landmark the player can retreat to).
- **No enemy can damage the player from outside their view** — the Grazer is non-lethal by design, and its alert state *stops and faces the player*, which is a telegraph, not an ambush.

---

## 5. Flow Diagram

```
                        [SPAWN  (0, 0, 14)]
                                │  facing north, beacon lit ahead
                                ▼
                    ┌───────[ HUB: FIELD BEACON  (0, 0, 0) ]───────┐
                    │                                              │
        (west)      │              (north)              (east)     │
   [ BASIN SPOKE ]  │        [ APPROACH SPOKE ]      [ SCAR SPOKE ]│
   luminous pools   │         reed cover + grazer     broken obelisks
   story reward     │         E02 / E03               E04 shard
        │           │                │                     │
        │           │                ▼                     │
        │           │        [ GRAZER  (0, 0, -9) ]         │
        │           │                │                     │
        └───────────┴───────► [ MERGE: return to beacon ] ◄─┘
                                │
                                ▼
                    [ CRAFT RESONANCE MAP  →  EXIT / LOOP ]
```

**Junction rule:** at every junction the **primary path is lit brighter** than the optional path. The beacon's warm light is the primary; the spokes are lit by their own accent colours at lower energy.

---

## 6. Environmental Storytelling

The Bloomfields tell one story: **a survey was abandoned mid-work.**

| Cluster | Placement | What it says |
|---|---|---|
| **Abandoned survey camp** | Hub apron, 4 m south-east of beacon | Two crates, a fallen tripod, a dropped sample vial. Someone packed in a hurry and left gear behind. |
| **The broken relay line** | East spoke, 3 obelisks in a receding line | The obelisks are *tilted at increasing angles* the further they get from the hub — the network failed progressively, not all at once. |
| **The overgrown basin** | West spoke | Luminous pools with reeds growing *through* a half-buried equipment plate. Nature is reclaiming the site. |
| **The grazing ground** | North spoke | Trampled reed beds in a ring — the grazer has been here a long time, undisturbed. The site is *old*. |
| **The beacon itself** | Hub | Still lit, still warm. The one thing that still works. It is the player's anchor and the story's last heartbeat. |

**Consistency rule:** every prop must be consistent with "abandoned survey site, reclaimed by a bioluminescent biosphere." No prop is placed as filler.

---

## 7. Blockout Specification

### Room: HUB — Field Beacon Apron
**Dimensions:** ~14 m × 14 m (open)
**Primary Function:** Orientation / hub / safe zone

**Cover Objects:**
- 1× Field Beacon (tall, warm amber emissive) — the landmark
- 2× survey crates (waist height) — SE of beacon, story cluster
- 1× fallen tripod (low) — beside crates
- 1× dropped sample vial (tiny, emissive) — beside crates

**Lighting:**
- Primary: warm amber OmniLight on the beacon (energy 0.7, range 4.0) — guides the eye from spawn
- Secondary: cool cyan fill from the moth's orbit
- Accent: the beacon's emissive material (energy 1.7) reads against the dark teal ground

**Entry/Exit:**
- Entry: spawn plateau to the south, beacon visible on frame one
- Exit: three spoke mouths, each marked by a distinct accent colour

**Environmental Story Beat:** The camp is packed but not cleared — the survey left in a hurry.

---

### Room: NORTH SPOKE — The Approach
**Dimensions:** ~10 m × 16 m corridor of reeds
**Primary Function:** Stealth encounter (E02/E03)

**Cover Objects:**
- 6× Veil Reed clusters (waist-to-chest height) — staggered along the spoke, *between* the spoke mouth and the grazer
- 1× Root Arch (2 m tall) — at the spoke mouth, the fallback landmark
- 1× Giant Fungus (1.5 m) — mid-spoke, breaks the sightline

**Lighting:**
- Primary: cool cyan from reeds (energy 1.0)
- Secondary: violet from the giant fungus (energy 0.75)
- Accent: the grazer's own emissive spine crystals

**Entry/Exit:**
- Entry: hub, north side — the grazer is visible at ~9 m, outside its 6 m alert range
- Exit: dead-ends at the grazing ground (intentional — the reward is the scan, not a path)

**Environmental Story Beat:** Trampled reed ring — the grazer has grazed here undisturbed for a long time.

---

### Room: EAST SPOKE — The Scar
**Dimensions:** ~8 m × 14 m
**Primary Function:** Resource reward (E04)

**Cover Objects:**
- 3× Relay Obelisks in a receding line, tilted 5° / 12° / 22° — the broken relay network
- 2× Tideglass crystal clusters (emissive cyan)
- 1× Resonant Signal Shard (the reward, at the far obelisk)

**Lighting:**
- Primary: amber relay glow (energy 0.7) on each obelisk
- Secondary: cyan crystal glow
- Accent: the shard's blue emissive (energy 3.0) — the brightest single point in the level

**Entry/Exit:**
- Entry: hub, east side — the obelisk line is visible as a receding silhouette
- Exit: dead-ends at the shard

**Environmental Story Beat:** Progressive tilt = progressive failure. The network died from the outside in.

---

### Room: WEST SPOKE — The Basin
**Dimensions:** ~12 m × 12 m
**Primary Function:** Story reward / safe vantage

**Cover Objects:**
- 3× Luminous Pools (emissive teal, low)
- 4× Veil Reed clusters growing *through* a half-buried equipment plate
- 1× Root Arch on the basin rim — the vantage point

**Lighting:**
- Primary: deep teal pool glow (energy 0.45)
- Secondary: cool ambient from the sky
- Accent: the half-buried plate catches a faint specular

**Entry/Exit:**
- Entry: hub, west side — the pools read as a low teal glow
- Exit: dead-ends at the basin rim (the vantage looks back at the hub)

**Environmental Story Beat:** Nature reclaiming the site — reeds through equipment.

---

## 8. Readability Review

### Critical Path
- [x] Exit visible within 3 seconds of entering the hub (beacon is the only tall warm silhouette)
- [x] Critical path lit brighter than optional paths (beacon energy 0.7 vs spoke accents 0.45–0.7)
- [x] No dead ends that look like exits (all three spokes dead-end *visibly* — the reward is at the end)

### Combat / Encounter
- [x] All actors visible before the player enters engagement range (grazer at 9 m, alert range 6 m)
- [x] At least 2 tactical options from the entry position (see §4)
- [x] Fallback position exists and is spatially obvious (root arch at the spoke mouth)

### Exploration
- [x] Optional areas marked by distinct lighting or colour (amber = scar, teal = basin)
- [x] Reward visible from the choice point (the shard's blue emissive is the brightest point in the level)
- [x] No navigation ambiguity at junctions (three spokes, three colours, one hub)

---

## 9. Blockout Discipline Notes

- This is a **grey-box revision**. All geometry is untextured primitives; the layout is validated for readability *before* any art pass.
- **Gameplay-critical geometry (must not be reshaped by art):** the beacon position, the three spoke mouths, the reed cover line, the root arch fallback, the obelisk line, the pool basin rim.
- **Dressable geometry (art may reshape):** individual rock silhouettes, reed density, crystal shard counts, spore mote counts.
- **Intended lighting direction per zone:** hub = warm amber key from above; north = cool cyan; east = amber/violet; west = deep teal. Colour temperature is the navigation language.

---

## 10. Playtest Validation Plan

| Metric | Target | Method |
|---|---|---|
| Critical-path navigation without asking | 100% of testers | Fresh-player run, no map |
| Pacing chart vs actual timing | within 20% | Timestamped run |
| Successful tactical approaches per encounter | ≥2 observed | Encounter isolation test |
| Environmental story inferred correctly | >70% of testers | Post-run question: "what happened here?" |
| Grey-box sign-off before art | required | This document is the sign-off artifact |

---

## 11. Implementation Mapping

| Design element | Implementation |
|---|---|
| Authored layout data | `data/levels/bloomfields_layout.json` |
| Layout engine | `scripts/world/level_layout.gd` |
| Prop placement | `scripts/world/environment_prop_field.gd` (consumes layout, legacy fallback) |
| Gameplay node positions | `scenes/main/main.tscn` |
| Pacing / progression | `scripts/core/game_state.gd`, `scripts/systems/expedition_controller.gd` |
| Encounter AI | `scripts/creatures/grazer.gd` |
