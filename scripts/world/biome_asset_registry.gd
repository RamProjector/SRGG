class_name SeedriftBiomeAssetRegistry
extends RefCounted
## Data-only bridge between climate biomes and environment asset categories.
## Procedural categories are available now; imported GLB variants can replace them later.

const BIOME_ASSETS := {
    &"bloomfields": {"small": [&"reed", &"rock", &"spore_motes"], "formations": [&"root_arch", &"pool"], "resource": &"organic_unit"},
    &"fungal_wetland": {"small": [&"fungus", &"reed", &"spore_motes"], "formations": [&"fungus", &"pool", &"root_arch"], "resource": &"spore_cluster"},
    &"relay_scar": {"small": [&"rock", &"crystal", &"relay"], "formations": [&"relay", &"crystal"], "resource": &"signal_shard"},
    &"twilight_ridge": {"small": [&"rock", &"crystal"], "formations": [&"rock", &"relay"], "resource": &"signal_shard"},
    &"crystal_canopy": {"small": [&"crystal", &"spore_motes"], "formations": [&"crystal", &"root_arch"], "resource": &"lumen_dust"},
    &"ember_mire": {"small": [&"rock", &"fungus"], "formations": [&"fungus", &"relay"], "resource": &"spore_cluster"},
    &"saltwind_dunes": {"small": [&"rock", &"crystal"], "formations": [&"rock", &"relay"], "resource": &"signal_shard"},
    &"aurora_tundra": {"small": [&"rock", &"crystal"], "formations": [&"crystal", &"relay"], "resource": &"lumen_dust"},
    &"tidewater_expanse": {"small": [&"pool", &"reed"], "formations": [&"pool", &"crystal"], "resource": &"lumen_dust"},
    &"deepsea_shelf": {"small": [&"pool", &"crystal"], "formations": [&"pool", &"relay"], "resource": &"signal_shard"},
    &"hollowroot_caverns": {"small": [&"root_arch", &"fungus", &"spore_motes"], "formations": [&"root_arch", &"fungus"], "resource": &"spore_cluster"},
    &"crystal_grotto": {"small": [&"crystal", &"fungus", &"spore_motes"], "formations": [&"crystal", &"root_arch"], "resource": &"lumen_dust"},
}

const BIOME_PROFILES := {
    &"bloomfields": {"display": "Bloomfields", "tagline": "Warm meadow / organic frontier", "ground": Color(0.16, 0.34, 0.20, 1.0), "glow": Color(0.35, 0.95, 0.52, 1.0)},
    &"fungal_wetland": {"display": "Fungal Wetland", "tagline": "Humid lowland / spore ecology", "ground": Color(0.14, 0.25, 0.24, 1.0), "glow": Color(0.55, 0.22, 0.86, 1.0)},
    &"relay_scar": {"display": "Relay Scar", "tagline": "Dry signal basin / machine relics", "ground": Color(0.20, 0.18, 0.16, 1.0), "glow": Color(1.0, 0.32, 0.08, 1.0)},
    &"twilight_ridge": {"display": "Twilight Ridge", "tagline": "Cool upland / wind-carved stone", "ground": Color(0.20, 0.18, 0.30, 1.0), "glow": Color(0.56, 0.34, 0.95, 1.0)},
    &"crystal_canopy": {"display": "Crystal Canopy", "tagline": "Temperate highland / luminous growth", "ground": Color(0.11, 0.28, 0.30, 1.0), "glow": Color(0.18, 0.85, 0.78, 1.0)},
    &"ember_mire": {"display": "Ember Mire", "tagline": "Hot wetland / thermal spores", "ground": Color(0.30, 0.14, 0.12, 1.0), "glow": Color(0.96, 0.20, 0.06, 1.0)},
    &"saltwind_dunes": {"display": "Saltwind Dunes", "tagline": "Hot arid basin / mineral drift", "ground": Color(0.42, 0.30, 0.12, 1.0), "glow": Color(0.95, 0.48, 0.12, 1.0)},
    &"aurora_tundra": {"display": "Aurora Tundra", "tagline": "Cold upland / charged frost", "ground": Color(0.16, 0.34, 0.52, 1.0), "glow": Color(0.35, 0.82, 1.0, 1.0)},
    &"tidewater_expanse": {"display": "Tidewater Expanse", "tagline": "Shallow coast / tidal glow", "ground": Color(0.04, 0.24, 0.34, 1.0), "glow": Color(0.12, 0.72, 0.94, 1.0)},
    &"deepsea_shelf": {"display": "Deepsea Shelf", "tagline": "Cold ocean floor / pressure light", "ground": Color(0.03, 0.13, 0.24, 1.0), "glow": Color(0.10, 0.48, 0.98, 1.0)},
    &"hollowroot_caverns": {"display": "Hollowroot Caverns", "tagline": "Shadowed underworld / root network", "ground": Color(0.10, 0.08, 0.16, 1.0), "glow": Color(0.56, 0.18, 0.88, 1.0)},
    &"crystal_grotto": {"display": "Crystal Grotto", "tagline": "Cave pocket / refracted mineral light", "ground": Color(0.12, 0.10, 0.24, 1.0), "glow": Color(0.42, 0.20, 1.0, 1.0)},
}

static func categories_for(biome: StringName) -> Dictionary:
    return BIOME_ASSETS.get(biome, BIOME_ASSETS[&"bloomfields"])

static func profile_for(biome: StringName) -> Dictionary:
    return BIOME_PROFILES.get(biome, BIOME_PROFILES[&"bloomfields"])

static func choose_category(biome: StringName, random_value: float, formation: bool = false) -> StringName:
    var definition: Dictionary = categories_for(biome)
    var key: StringName = &"formations" if formation else &"small"
    var choices: Array = definition[key]
    if choices.is_empty():
        return &"rock"
    return StringName(choices[mini(int(random_value * choices.size()), choices.size() - 1)])
