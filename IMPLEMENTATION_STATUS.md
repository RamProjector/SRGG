# Seedrift Godot Vertical Slice — Implementation Status

## What is implemented

The project is now a **complete, playable end-to-end experience**: spawn → scan →
sample → analyze → upgrade → push outward → activate the Relay Obelisk (win).

### Core loop (closed)
- **Scan** a lifeform to earn **Research Data (RD)** immediately (faucet S1).
- **Sample** it to carry a physical, weight-limited, at-risk item.
- **Analyze** carried samples at a **field beacon** — samples are a **consumed
  input**: they are destroyed and converted to RD (the sink that closes the loop).
- **Spend** RD on splice tiers and tool blueprints (sink S3).
- **Push outward**: rewards, hazards and species rarity scale with the frontier
  **tier** (distance to the nearest beacon). The **Relay Obelisk** sits in T3+,
  so the win requires leaving the starting biome.
- **Win**: activate the Relay Obelisk once Research Rank ≥ 3 and ≥ 6 samples
  have been analyzed.

### Player systems
- Movement, sprint, stamina (with exhaustion penalty), jump, glide weave.
- Health + non-lethal **fainting**: at 0 health (or 100 hazard) the player drops
  every carried sample and recovers at the last beacon.
- Scanning / sampling with distance- and state-based quality.
- Weight-limited inventory with per-item stacks and per-sample quality.
- Splice loadout with Weave capacity, unlock-by-processing, equip/unequip.
- Progression: Research Rank from lifetime RD, with rank rewards (capacity,
  tool blueprints).
- Upgrades: Carry Weave (+carry weight), Stamina Core (+max stamina), Scan
  Array, Sample Rig, plus tool blueprints (Signal Array, Thermal Weave,
  Pressure Shell).
- Save/load (F9/F10) persists position, inventory, splices, field log, RD,
  rank, upgrades, health, time of day and map coverage.

### Environment systems
- **Ecosystem** autoload: biome tier from beacon distance, creature spawning and
  despawning around the player, nocturnal species gating.
- **Creature AI**: grazer (forage/alert/flee), lumen moth (nocturnal orbit), and
  a **predator** — the Rift stalker (patrol/investigate/hunt/attack/retreat)
  that hunts by player noise and deals non-lethal damage.
- **Resource regrowth**: harvestable nodes deplete after a few samples and
  regrow after a timer.
- **Day/night + biome effects**: a 240 s cycle drives lighting, biome naming,
  nocturnal spawns and hazard intensity.
- **Environmental hazards**: spore / thermal / pressure pressure by tier, with
  matching counter splices cutting the fill rate to 25%.
- **Beacon network + Relay Obelisk** end-state structure.

## Controls

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| Space | Jump (hold in air with Glide Weave to slow-fall) |
| Shift | Sprint |
| V | Toggle first-person/third-person |
| E | Scan / sample / use beacon / activate relay |
| U | Upgrade menu (splices + tool blueprints) |
| M | Terrain map |
| F9 | Save |
| F10 | Load |
| Esc | Release mouse |

## Runtime validation

Godot 4.3 headless is used for validation:

```bash
godot --headless --path . --import          # import assets
godot --headless --path . --quit-after 300  # boot the project, no script errors
godot --headless --path . --script res://tests/loop_test.gd  # core-loop test
```

`tests/loop_test.gd` asserts the economy closes: scanning pays RD, samples are
consumed by analysis, analysis pays RD, lifetime RD raises rank, the relay is
gated then activates, upgrades spend RD, and save/restore round-trips.

## Important limitations

The supplied package contained no skeletal Warden mesh or authored animation
clips; animation libraries and trees remain rig-ready placeholders. The scene is
an compact greybox route, not a finished open world. Vehicles, full procedural
terrain, advanced lab UI, farming and weather remain deferred.

## Audio system

The slice ships a complete interactive audio layer with no imported audio files;
every sound is synthesised procedurally at runtime. The predator adds growl,
roar and snap events; the relay adds an online sting. See the audio section of
the original notes for the full bus/voice/occlusion design.
