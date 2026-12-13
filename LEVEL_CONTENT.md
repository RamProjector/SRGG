# Level Content: Seedrift Habitat Zones

**Level ID**: `seedrift_habitat_zones`
**Scene**: `res://scenes/main/main.tscn` (node `HabitatZones`, script `res://scripts/world/habitat_zones.gd`)
**Status**: Blockout locked — greybox markers only, no art pass yet.

---

## Intent

**Player Fantasy**: You are a lone field warden reading a living, wrapped planet. Every
creature you scan and every node you sample is a sentence in a survey you are writing by
walking. The land should feel legible at a glance and worth crossing.

**Pacing Arc**: Release (Bloomfields hub) → Tension (Fungal Wetland) → Escalation (Relay
Scar) → Resolution (return to the beacon with a full splice set).

**New Mechanic Introduced**: The scan → sample → splice loop. It is taught spatially: the
player spawns facing the field beacon, the first grazer sits a short readable walk away,
and the beacon itself is the fallback position for every early encounter.

**Narrative Beat**: The Bloomfields are calm and alive; the Fungal Wetland is choking on
its own bloom; the Relay Scar is a wound where a signal tower fell. The three habitats
read as before / during / after a single event, told only through space and props.

**The one moment to remember**: cresting the north fork and seeing the collapsed relay
obelisk burning orange across the fog of the wetland.

---

## Layout Specification

**Shape Language**: Linear-with-forks (a north-south critical path with two optional spurs).
**Estimated Playtime**: 6–9 minutes for the full loop.
**Critical Path Length**: 8 route nodes, ~46 m of traversal legs.
**Optional Areas**: `ridge_spur` (north relay ridge) — rewards a long-range scan read.

The playable surface is the 36 m × 36 m wrapped clipmap tile (`x`, `z` ∈ [-18, 18]).
Longitude maps to `x`, latitude to `z`. Biome bands are a function of `x` only, so each
habitat is a north-south strip. The authored `biome_cycle_offset` of `10π/9` places the
player spawn (`x = 0`) and the field beacon (`x = -2`) inside the Bloomfields band.

| Zone | Biome band (x) | Role | Pacing | Landmark |
|------|----------------|------|--------|----------|
| Bloomfields | [-2, 1) | Hub | Release | Field beacon |
| Fungal Wetland | [1, 4) | Resource | Tension | Giant fungus grove |
| Relay Scar | [4, 7) | Objective | Escalation | Collapsed relay obelisk |

---

## Encounter List

Every encounter has entry read time, at least two tactical approaches, and a spatially
obvious fallback. No enemy can damage the player before it is visible.

| ID | Creature | Zone | Read from | Tactical options | Fallback |
|----|----------|------|-----------|------------------|----------|
| `grazer_hub` | Bloomfields grazer | Bloomfields | `hub_beacon` | walk approach / sprint-flee / flank behind beacon | `hub_beacon` |
| `grazer_flat_north` | Bloomfields grazer | Bloomfields | `bloom_north_fork` | ranged scan / beacon fallback / glide from ridge | `bloom_north_fork` |
| `moth_beacon` | Lumen moth | Bloomfields | `hub_beacon` | scan orbit / wait for reticle / Lumen Sense | `hub_beacon` |
| `fungus_wetland` | Low-cyan fungus | Fungal Wetland | `wetland_grove` | grove-edge sample / Spore Filter / retreat to hub | `wetland_grove` |
| `fungus_wetland_south` | Low-cyan fungus | Fungal Wetland | `wetland_south_pool` | pool-side sample / pool light read / fall back to grove | `wetland_south_pool` |
| `shard_relay` | Resonant signal shard | Relay Scar | `relay_obelisk` | obelisk scan / south approach / Resonance Map | `relay_obelisk` |
| `shard_relay_south` | Resonant signal shard | Relay Scar | `relay_south_edge` | south-edge scan / obelisk fallback / glide from ridge | `relay_south_edge` |

**Scan corridor rule**: the scan raycast reaches 8 m (12 m with the Resonance Map). Every
spawn point is authored within 8 m of the route node it is read from, so the loop is
always solvable with the base kit.

---

## Resource Nodes

| ID | Kind | Zone | Yields | Amount |
|----|------|------|--------|--------|
| `tideglass_hub` | tideglass cluster | Bloomfields | `signal_shard` | 1 |
| `tideglass_north` | tideglass cluster | Bloomfields | `signal_shard` | 1 |
| `veil_reed_wetland` | veil reed | Fungal Wetland | `spore_cluster` | 1 |
| `veil_reed_pool` | veil reed | Fungal Wetland | `spore_cluster` | 1 |
| `relay_obelisk_node` | relay obelisk | Relay Scar | `signal_shard` | 1 |
| `relay_obelisk_south` | relay obelisk | Relay Scar | `signal_shard` | 1 |

Each sample item the splice system consumes has at least two authored sources, so no
single node is a hard gate on progression.

---

## Flow Diagram

```
                    [Player spawn  (0, 6)]
                              |
                       [hub_beacon]  <-- Field beacon, safe hub, fallback for all early reads
                        /    |    \
        [bloom_south_fork] [bloom_north_fork] [wetland_grove]
              |                  |    \             |
   [wetland_south_pool]   [ridge_spur] \      [relay_obelisk]
              |            (optional)   \           |    \
              |                 |        \          |     \
              +-----------------+---------+---------+   [relay_south_edge]
                                        \                    |
                                         +--------------------+
```

- **Critical path**: `hub_beacon → bloom_north_fork → wetland_grove → relay_obelisk →
  relay_south_edge → wetland_south_pool → bloom_south_fork → hub_beacon` (a closed loop).
- **Optional spur**: `ridge_spur` (north relay ridge) — a reward detour, not a dead end.

---

## Pacing Chart

```
Time    | Activity Type   | Tension | Notes
--------|-----------------|---------|------------------------------------------
0:00    | Exploration     | Low     | Spawn facing the beacon; read the hub
0:45    | Scan (small)    | Low     | First grazer — teaches scan at safe range
1:30    | Sample + splice | Low     | Organic unit → Glide Weave unlocked
2:15    | Traversal       | Medium  | North fork into the wetland fog
3:00    | Scan (hazard)   | Medium  | Low-cyan fungus; Spore Filter reward
4:00    | Traversal       | High    | Relay Scar approach, obelisk landmark
4:45    | Scan (unstable) | High    | Signal shard; Resonance Map reward
5:30    | Optional spur   | Medium  | Ridge spur long-range read
6:15    | Resolution      | Low     | Loop closes back at the beacon
```

---

## Readability Review

**Critical Path**
- [x] Exit visible within 3 s of entering a zone (beacon and obelisk are emissive landmarks)
- [x] Critical path lit brighter than optional paths (beacon glow + obelisk glow)
- [x] No dead ends that look like exits (every non-hub node has ≥ 2 links)

**Combat / Encounter**
- [x] All creatures visible before the player enters engagement range
- [x] At least 2 tactical options from every entry position
- [x] Fallback position exists and is spatially obvious (the hub beacon)

**Exploration**
- [x] Optional areas marked by distinct lighting (ridge spur sits above the fog line)
- [x] Reward visible from the choice point (obelisk glow seen from the north fork)
- [x] No navigation ambiguity at junctions (forks are 2-way, never 3-way dead ends)

---

## No-Dead-End Validation

`SeedriftHabitatZones._validate_route_graph()` runs on `_ready()` and asserts:

1. **Reachability** — every route node is reachable from `hub_beacon` (BFS).
2. **No dead ends** — every non-hub node has at least two links.
3. **Spawn containment** — every creature spawn sits inside its zone's biome band.
4. **Scan corridor** — every creature spawn is within `SCAN_RANGE` (8 m) of its read node.
5. **Resource containment** — every resource node sits inside its zone's biome band.

`is_valid()` returns `false` and `get_validation_errors()` lists the exact failures if any
check regresses, so the level can be asserted in CI without a human reading the map.

---

## Blockout Notes (Art Pass Handoff)

- **Gameplay-critical geometry (do not reshape)**: the beacon position, the three zone
  bands, and the eight route-node positions. These are the level's skeleton.
- **Dressable**: the greybox markers (`Zone_*`, `Spawn_*`, `Resource_*`) are placeholders
  and should be replaced by real props in the art pass.
- **Intended lighting**: Bloomfields warm teal key; Fungal Wetland cool cyan fill with
  dense fog; Relay Scar orange emissive accent on the obelisk.
- **Audio intent**: calm ambient pad in the hub, wet spore texture in the wetland, a low
  electrical hum that rises as the player nears the relay scar.
