# Kharon Fauna Roster and Candidate Body-System Designs

**Status:** Mixed. Three entries have runtime scripts; the rest are registry concepts. All new anatomy/physiology below is CANON-CANDIDATE and must be reviewed before becoming world canon.

## 1. Taxonomy policy
No approved complete tree of life currently establishes whether all Kharon fauna share one multicellular ancestor. Until that is decided, use provisional functional clades (grazer-like, moth-like, crawler-like, aquatic glider, relay-associated) rather than asserting Earth animal phyla. Similar body plans may be convergent.

## 2. Shared body-system vocabulary
For each organism, specify support, locomotion, exchange/respiration, transport, digestion/acquisition, excretion, coordination, sensory systems, regulation, defense/immune, reproduction, and repair. “Unknown” is acceptable; invented precision is not.

## 3. Existing runtime organisms

### Bloomfields grazer — IMPLEMENTED-UNVERIFIED behavior; physiology proposed
**Current script:** scripts/creatures/grazer.gd.  
**Candidate role:** primary-consumer grazer of microbial/root mats and seedgrass-like structures.  
**Candidate body plan:** low quadrupedal or six-limbed support body with broad feet and a low center of mass.  
**Candidate systems:** grinding/filtering oral apparatus; fermentative gut chamber hosting microbial symbionts; counter-current respiratory exchange suited to Kharon's atmospheric chemistry; distributed sensory whiskers for ground vibration and chemical gradients; reserve-storage tissue for low-productivity intervals; immune barrier for spore-rich habitats.  
**Candidate behavior:** selective grazing, shelter seeking, alert/flee responses, pulse-synchronized group signaling, seasonal/phase movement.  
**Adaptation trade-offs:** broad feet reduce sinkage but reduce sprint speed; fermentation expands diet but slows digestion; bright alarm flashes improve group warning but reveal position.  
**Actual code boundary:** current script wanders around a home point and alerts/flees from the player. It does not consume food, reproduce, or interact with predator AI.

### Lumen moth — IMPLEMENTED-UNVERIFIED orbit/visual behavior; pollination ecology proposed
**Current script:** scripts/creatures/lumen_moth.gd.  
**Candidate role:** nocturnal signal pollinator or propagule vector; this role is metadata/world-bible language, not a working pollination simulation.  
**Candidate body plan:** lightweight six-appendage flyer with paired membranous wings, large signal-sensitive eyes/photoreceptors, and antennae/chemical receptors.  
**Candidate systems:** high-throughput flight musculature; tracheal or equivalent gas-exchange network; nectar/exudate feeding proboscis; compound visual system for bioluminescent pattern recognition; balance organs; rapid energy reserve; reproductive structures adapted to attaching propagules.  
**Candidate behavior:** approach specific signal patterns, transfer pollen/spores between compatible structures, avoid predators by signal masking and erratic flight.  
**Adaptation trade-offs:** high maneuverability costs energy; large eyes improve signal detection but require neural/optical investment; strong glow aids mating but increases eavesdropping risk.  
**Actual code boundary:** current script orbits FieldBeacon and animates wings. It does not navigate between flowers or transfer propagules.

### Rift Stalker — IMPLEMENTED-UNVERIFIED player-threat AI; natural predation proposed
**Current script:** scripts/creatures/predator.gd.  
**Candidate role:** mid-sized ambush/pressure predator associated with Relay Scar edge.  
**Candidate body plan:** low, elongated quadruped with reinforced forelimbs, flexible spine, gripping pads, and a protected sensory crest.  
**Candidate systems:** forward chemical/vibration sensing; rapid anaerobic burst reserve; robust respiratory exchange; muscular strike apparatus; retractable protective plates; wound-clotting/repair tissue; gut capable of digesting grazer-like prey.  
**Candidate behavior:** patrol, investigate, stalk, short pursuit, strike, retreat; use prey movement/noise and terrain cover.  
**Adaptation trade-offs:** burst speed consumes stored energy; armor protects the head but reduces heat exchange; high sensitivity improves hunting but makes it vulnerable to signal noise.  
**Actual code boundary:** current AI targets the player and reacts to player movement noise. It does not hunt the grazer or simulate prey consumption. The player attack is designed as non-lethal pressure.

## 4. Registry-only fauna concepts

The following entries exist as biome registry labels but were not found as dedicated creature scripts in the inspected source inventory. Each body plan is a candidate design, not implemented content.

### Sporeback grazer — Fungal Wetland
- Role: filter-feeding detritivore/primary consumer.
- Body plan: broad low body with dorsal spore-resistant plates and ventral filtering mouth.
- Systems: mucus/chemical barrier; ciliated or muscular filter apparatus; fermentative gut; water/ion regulation; pressure/vibration sensing.
- Behavior/adaptation: grazes fungal films and detritus; shelters during spore release; dorsal plates reduce irritation but increase mass.

### Signal scavenger — Relay Scar
- Role: scavenger of organic residue and mineralized signal debris.
- Body plan: compact quadruped with conductive sensory appendages.
- Systems: electrochemical sensing; broad-spectrum digestive enzymes; detoxification organs; insulating outer cuticle.
- Behavior/adaptation: follows residual signal gradients; avoids strong pulses; conductive appendages improve detection but risk electrical injury.

### Relay mite — Relay Scar
- Role: tiny detritivore/parasite or mutualist; exact niche undecided.
- Body plan: small segmented crawler with multiple gripping limbs.
- Systems: cuticle, tracheal/diffusive exchange, chemosensory palps, high reproductive rate.
- Behavior/adaptation: lives in cracks and relay biofilms; pulse-timed dispersal; small size improves refuge access but limits energy storage.

### Ridge grazer — Twilight Ridge
- Role: exposed-rock microbial mat grazer.
- Body plan: flattened, wide-footed climber.
- Systems: adhesive locomotor pads, low-profile respiratory openings, vibration sensing, slow fermentation.
- Behavior/adaptation: uses lee-side feeding patches; low profile resists wind but limits maneuverability.

### Thermal moth — Twilight Ridge
- Role: pollinator/propagule vector around warm rock seams.
- Body plan: narrow-wing glider with thermal gradient receptors.
- Systems: wing musculature, gas exchange, thermosensory antennae, chemical receptor array.
- Behavior/adaptation: rides warm updrafts; thermal sensitivity saves energy but can mislead near false heat sources.

### Canopy grazer — Crystal Canopy
- Role: browser of root-arch biofilms and canopy growth.
- Body plan: climbing six-limbed body with gripping toes and counterbalance tail.
- Systems: adhesive pads, flexible spine, specialized scraping mouth, balance organs, vibration sense.
- Behavior/adaptation: feeds along stable crystal-root junctions; climbing specialization restricts ground movement.

### Ember grazer — Ember Mire
- Role: thermotolerant grazer of warm microbial/fungal mats.
- Body plan: stocky body with heat-shielded underside and ventral gripping feet.
- Systems: heat-shock response, thermal gradient sensors, water conservation, symbiotic fermentation.
- Behavior/adaptation: short feeding bouts near vents; heat tolerance costs water and repair energy.

### Cinder moth — Ember Mire
- Role: night/pulse-phase pollinator of thermal fungal structures.
- Body plan: broad-winged flyer with heat-resistant scales.
- Systems: heat-resistant wing membranes, rapid cooling circulation, thermal/chemical antennae.
- Behavior/adaptation: visits vent margins during cooler phases; heat tolerance reduces sensitivity to cold habitats.

### Dune crawler — Saltwind Dunes
- Role: detritivore and buried microbial-film grazer.
- Body plan: low segmented crawler with broad lateral feet.
- Systems: water-conserving excretion, salt-exclusion surface, sand-sensing palps, burrowing musculature.
- Behavior/adaptation: tracks buried moisture and moves below abrasive surface; burrowing reduces exposure but raises locomotion cost.

### Saltwing moth — Saltwind Dunes
- Role: disperser of drought-reed propagules.
- Body plan: narrow gliding wings, salt-resistant outer coating.
- Systems: water-retentive cuticle, chemical sensing, low-energy gliding metabolism.
- Behavior/adaptation: flies during low-wind windows; salt resistance reduces water loss but may impair gas exchange.

### Frost grazer — Aurora Tundra
- Role: cold-adapted mat grazer around geothermal fractures.
- Body plan: insulated compact body with broad gripping feet.
- Systems: antifreeze-like solutes, heat-conserving circulation, slow digestive fermentation, temperature sensing.
- Behavior/adaptation: moves between cold feeding areas and warm refuges; insulation increases overheating risk near vents.

### Aurora moth — Aurora Tundra
- Role: propagule vector and signal relay in cold low-light habitat.
- Body plan: compact flyer with large photoreceptive surfaces.
- Systems: low-temperature wing muscles, light-pattern perception, chemical energy reserves.
- Behavior/adaptation: follows weak biological signals; large sensory surfaces increase exposure to cold and damage.

### Tide grazer — Tidewater Expanse
- Role: benthic grazer of tidal microbial mats.
- Body plan: semi-aquatic broad-footed body with anchoring appendages.
- Systems: osmotic regulation, pressure-tolerant exchange surfaces, current sensing, filter/scrape feeding.
- Behavior/adaptation: moves with water-level changes; attachment reduces washout but limits mobility.

### Glow skimmer — Tidewater Expanse
- Role: surface/subsurface signal follower and small consumer.
- Body plan: streamlined buoyant body with lateral fins or membrane paddles.
- Systems: pressure sensing, buoyancy regulation, light reception, rapid escape musculature.
- Behavior/adaptation: tracks luminous microbial blooms; high speed costs energy and increases oxygen/oxidant demand.

### Shelf crawler — Deepsea Shelf
- Role: benthic scavenger or grazer.
- Body plan: low armored crawler with multiple load-bearing limbs.
- Systems: pressure-resistant membranes, chemosensory palps, slow metabolism, broad digestive capacity.
- Behavior/adaptation: follows vent-derived food patches; slow metabolism reduces demand but limits rapid escape.

### Pressure ray — Deepsea Shelf
- Role: larger mobile predator or filter feeder; choose one after food-web review.
- Body plan: flattened wing-like body with undulating locomotor margins.
- Systems: pressure-tolerant tissues, electro/chemical sensing, gill-like exchange surfaces, buoyancy control.
- Behavior/adaptation: glides along shelf gradients; broad body improves lift but increases drag and structural demands.

### Root grazer — Hollowroot Caverns
- Role: consumer of root-associated microbial/fungal biomass.
- Body plan: compact cave crawler with grasping limbs and flexible sensory tendrils.
- Systems: tactile/chemical sensing, low-light perception, fermentation, water conservation.
- Behavior/adaptation: follows nutrient gradients through root corridors; sensory specialization reduces reliance on visual cues.

### Cave moth — Hollowroot Caverns
- Role: spore/propagule vector within cave chambers.
- Body plan: low-light flyer with broad antennae and folding wings.
- Systems: echo/vibration sensing, chemical navigation, low-light photoreception, energy storage.
- Behavior/adaptation: roosts in stable chambers and disperses during pulse cues; specialized cave senses reduce surface performance.

### Crystal crawler — Crystal Grotto
- Role: mineral-biofilm grazer.
- Body plan: low, multi-limbed crawler with abrasion-resistant plates.
- Systems: mineral-resistant cuticle, chemical taste organs, vibration sensing, scraping mouthparts.
- Behavior/adaptation: feeds on thin films on crystal surfaces; armor protects from abrasion but increases mass.

### Prism moth — Crystal Grotto
- Role: signal pollinator/propagule vector in reflective chambers.
- Body plan: compact flyer with polarized-light-sensitive eyes.
- Systems: light polarization detection, wing stabilization, chemical sensing, short-burst energy reserve.
- Behavior/adaptation: uses reflected signal patterns; specialized vision is vulnerable to confusing reflections.

## 5. Species completion warning
Do not promote these concepts to canon or implementation without a shared lineage model, life history, viable energy budget, habitat envelope, ecological interaction network, and validation plan. Each species should receive a full dossier based on the template in 07_SPECIES_CATALOG_AND_DOSSIER.md.
