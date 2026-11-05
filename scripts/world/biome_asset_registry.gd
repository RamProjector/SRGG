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

static func categories_for(biome: StringName) -> Dictionary:
    return BIOME_ASSETS.get(biome, BIOME_ASSETS[&"bloomfields"])

static func choose_category(biome: StringName, random_value: float, formation: bool = false) -> StringName:
    var definition: Dictionary = categories_for(biome)
    var key: StringName = &"formations" if formation else &"small"
    var choices: Array = definition[key]
    if choices.is_empty():
        return &"rock"
    return StringName(choices[mini(int(random_value * choices.size()), choices.size() - 1)])
