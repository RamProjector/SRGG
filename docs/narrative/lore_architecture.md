# SEEDRIFT — Lore Architecture Map

> Lore is always optional. The critical path must be fully comprehensible with **zero**
> Tier 2 or Tier 3 content. Tier 2 and Tier 3 reward curiosity; they never gate progress.

---

## Tier 1: Surface (All Players)

Content on the critical path — every player receives this, whether they want it or not.

- **Opening briefing** (MIRA's final log + Accord mission statement) — establishes the
  Warden role, the Harvest schedule, and the scan/sample loop's *stated* purpose.
- **The first scan** — the grazer. The Chorus's first line: *"We remember the shape of
  your ship."* The player does not yet know who is speaking.
- **The first sample** — the player takes a piece of the grazer. The Chorus's second line:
  *"You carry what you take of us. It is not heavy. That is the trouble."*
- **The Resonance Map craft** — the player builds a translator for the Relay. The Chorus
  becomes legible. This is the Act I → Act II hinge.
- **SABLE's introduction** at the Relay Scar — the reveal that samples are memory.
- **The final choice** — three endings, each with a distinct Chorus epilogue line.

**Tier 1 must answer:** Who am I? What am I doing? Why does it matter? What did I choose?

---

## Tier 2: Engaged (Explorers)

Found by players who read logs, talk to SABLE fully, and explore off the critical path.

- **Recovered Logs** (8 collectibles) — MIRA's field logs, scattered across biomes. They
  trace her growing doubt and her final, unlogged decision.
- **SABLE's full conversation tree** — 4 branches, each revealing a different facet of the
  lost expedition. Only reachable if the player asks the right questions.
- **The Lost Expedition roster** — a data slate at the Relay Scar listing the team by role.
  SABLE never says their names; the slate does. (The player can choose to read it aloud to
  her, or not.)
- **Biome field notes** — one per biome, unlocked by scanning the biome's signature species.
- **The Vess Incident** — a Tier 2 lore entry unlocked by reading all 8 MIRA logs.

**Tier 2 must answer:** What happened here before me? Who was MIRA, really? What is SABLE
hiding? Why does the Accord want this world?

---

## Tier 3: Deep (Lore Hunters)

For players who seek hidden rooms, secret items, and meta-narrative threads.

- **The Relay's origin** — a hidden obelisk in Hollowroot Caverns whose signal, when
  decoded with a fully-charted Resonance Map, reveals the Relay was built by a civilisation
  that *also* harvested worlds — and then stopped. The Chorus is their descendant.
- **The Chorus's "first memory"** — a hidden sequence triggered by scanning all 12 biome
  signatures at night. The Chorus remembers being a *person*, once, before it became a
  world. It does not explain how.
- **The Accord's true charter** — a hidden document in the opening briefing's data slate
  (only visible if the player re-reads it after Act II). It reveals the Accord knew about
  the Chorus twelve years ago and buried it.
- **The fourth ending (THE SEED, extended)** — if the player has unlocked all Tier 3 lore
  before the final choice, THE SEED ending gains an additional epilogue: the seed is not
  a Kharon seed. It is a *Chorus* seed. The player is not saving a world — they are
  giving one a child.

**Tier 3 must answer:** What is the Chorus, really? Who built the Relay? What does the
Accord actually know? What does it mean to *continue* a world?

---

## World Bible Quick Reference

- **Timeline:** Relay built ~4,000y ago → Accord founded ~300y ago (after Vess) → Harvest
  chartered ~40y ago → first Kharon expedition ~12y ago (lost) → Kharon classified viable
  ~3y ago → **NOW**.
- **Factions:** Accord of Wardens (record), Harvest Consortium (convert), the Chorus
  (remember), the Relay (carry).
- **Rules of the World:** No sun; closed sphere; bioluminescence is communication; samples
  are memory; splices are borrowed senses; the Relay cannot be destroyed; the Chorus does
  not lie and does not fully explain.
- **Banned Retcons:** See `world_bible.md` §6. Never contradict them.

---

# Narrative–Gameplay Integration Matrix

Every major story beat must connect to a gameplay consequence or mechanical shift. If a
beat has no mechanical consequence, it is not a story beat — it is a cutscene.

| Story Beat | Gameplay Consequence | Player Feels |
|---|---|---|
| Opening briefing (MIRA's log) | Objective tracker set; scan prompt tutorialised *in-fiction* | Oriented, trusted |
| First scan (grazer) | `target_scan_completed` fires; Chorus line 1 surfaces | Wonder, curiosity |
| First sample | `sample_completed` fires; `glide_weave` splice unlocks | Competence, reward |
| Resonance Map crafted | `resonance_map_crafted = true`; map coverage begins; Relay legible | Realisation, unease |
| Map coverage crosses 25% | Chorus line 2 surfaces; ambient glow shifts violet | Complicity |
| SABLE met at Relay Scar | Dialogue tree unlocks; `sable_met` flag; new objective | Dread, connection |
| All 8 MIRA logs read | Vess Incident lore unlocks; Accord's charter becomes re-readable | Betrayal, clarity |
| All 12 biome signatures scanned | Chorus's "first memory" (Tier 3) unlocks | Awe, grief |
| Final choice: THE RECORD | Harvest proceeds; epilogue = archive; ambient NPCs go silent | Loss, completion |
| Final choice: THE ANSWER | Harvest refused; epilogue = living world; ambient NPCs sing | Agency, cost |
| Final choice: THE SEED | Neither; epilogue = departure; Chorus line differs | Hope, gamble |
| World event: night falls | Lumen Moth active; grazer sleeps; Chorus lines change register | World is alive |

## Consequence Visibility Ratio (deliberate)

- **Immediate & visible (60%):** notifications, HUD objective changes, splice unlocks.
- **Delayed & subtle (30%):** ambient glow colour, Chorus line register, biome field notes.
- **Long-term & structural (10%):** the final choice's epilogue, Tier 3 unlocks.

The player must *feel* every choice within two beats. The final choice's consequences are
deliberately delayed to Act III — but the *setup* for them is visible from Act I.
