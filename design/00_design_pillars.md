# 00 — Design Pillars

Five non-negotiable player experiences. Every future design decision is measured against these.
If a feature does not serve at least one pillar, it does not ship.

---

## P1 — "I am a careful observer, not a conqueror"
**Player fantasy:** You are a lone field researcher on a living world. You do not kill; you
*understand*. The grazer is not an enemy — it is a subject, and a spooked subject yields worse
data.

**Design consequences**
- No lethal combat. Pressure comes from *hazards and scarcity*, never from killing.
- Creature behaviour (calm / alert / flee) is a **data-quality lever**, not a threat.
- The best play is patient play: approach slowly, scan from the right distance, sample cleanly.

**Anti-patterns to reject:** weapons, damage numbers on creatures, "kill 10 grazers" quests.

---

## P2 — "Every trip out is a bet I choose to make"
**Player fantasy:** Leaving the beacon costs something and risks something. Going deeper pays
more but can cost you the samples you are carrying.

**Design consequences**
- Carried samples are **at risk** (lost on a faint/forced retreat) — loss aversion is the
  tension engine.
- Deeper biomes are gated by *tools*, not by invisible walls.
- The player always chooses: bank now (safe, low reward) or push one more biome (risky, high reward).

**Anti-patterns to reject:** free fast-travel that removes the return trip; no-fail exploration.

---

## P3 — "The planet is one continuous place"
**Player fantasy:** The world is a seamless sphere; walking far enough brings you home. Biomes
blend, not cut.

**Design consequences**
- The cyclic wrap and blended biome bands are **load-bearing**, not decoration.
- Progression is expressed as *distance from the beacon* (a ring of biome tiers), so the
  seamless world and the difficulty curve are the same object.
- No loading screens between biomes.

**Anti-patterns to reject:** discrete level-select; hard biome seams; teleport-only traversal.

---

## P4 — "My loadout is a sentence I write"
**Player fantasy:** Splices (bio-abilities) are a small, meaningful build. Choosing three of
many is a real decision with real trade-offs.

**Design consequences**
- Weave capacity is **scarce** (starts at 3, grows slowly). Every equip is an opportunity cost.
- Splices have **tiers** (I/II/III) so a favourite can be invested in rather than replaced.
- Splices change *how you play* (glide, see through fog, scan faster), not just *numbers*.

**Anti-patterns to reject:** equipping everything; +5% stat splices with no behavioural change.

---

## P5 — "There is always one more thing to find"
**Player fantasy:** The field log is never full. There is always an undiscovered species, an
unmapped region, an un-upgraded splice.

**Design consequences**
- Discovery is the primary reward; the field log is the trophy case.
- The economy has **no terminal state** — sinks escalate so there is always a next goal.
- Session ends on a hook (a signal, a rumour, a partially-charted region).

**Anti-patterns to reject:** a "you have unlocked everything" screen; content that runs out
before the player's curiosity does.

---

## Pillar conflict resolution

When two pillars pull against each other, resolve in this order:

1. **P1 (non-lethal observation)** beats everything — never add a mechanic that requires harm.
2. **P2 (risk)** beats **P5 (more content)** — do not remove tension to add breadth.
3. **P3 (seamless world)** beats convenience — prefer a longer walk over a loading screen.
4. **P4 (meaningful loadout)** beats power fantasy — keep capacity scarce even if it frustrates.

## How to test a new idea against the pillars

Ask, in order:
1. What does the player **feel**? (P1/P2)
2. What **decision** does it create? (P2/P4)
3. Does it respect the **seamless world**? (P3)
4. Does it add a **new goal** without adding a terminal state? (P5)
5. If it fails any of the above, **cut it** — complexity without meaningful choice is a bug.
