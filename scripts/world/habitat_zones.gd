class_name SeedriftHabitatZones
extends Node3D
## Authored level content for the three core Seedrift habitats.
##
## This node turns the procedural planetary surface into a designed space. It
## Shows three things the finished systems need in order to have a home:
##
##   1. Habitat zones  - Bloomfields, Fungal Wetland and Relay Scar, each with a
##      biome band, a playable footprint, a pacing role and a landmark.
##   2. Spawn / resource points - creature spawn points and resource nodes that
##      match the implemented scan -> sample -> splice loop.
##   3. A traversal route graph - the critical path plus optional reward spurs,
##      validated so the level has no dead ends and every node is reachable.
##
## The node is presentation-light: it builds small emissive markers so the
## authored content is visible in the greybox, and it exposes the full data set
## through getters so gameplay, the HUD and tests can consume it. It never
## mutates the existing scene nodes, so the current vertical slice keeps working.
##
## Coordinate space: the playable clipmap surface is a 36 m x 36 m wrapped tile
## (x and z in [-18, 18]). Longitude maps to x, latitude maps to z. The biome
## band is a function of x only, so a habitat is a north-south strip.

## Biome band index for each habitat, matching SeedriftPlanetaryWorld.BIOME_NAMES.
const BLOOMFIELDS_INDEX := 0
const FUNGAL_WETLAND_INDEX := 1
const RELAY_SCAR_INDEX := 2

## The biome cycle offset that places the player spawn (x = 0) and the field
## beacon (x = -2) inside the Bloomfields band. Applied to the world controller
## so the authored zones line up with the rendered biome colours.
const BIOME_CYCLE_OFFSET := 10.0 * PI / 9.0

## Half extent of the playable surface, mirrored from the clipmap.
const PLAYABLE_HALF_EXTENT := 18.0

## The player spawn and the protected clearance the prop field reserves.
const PLAYER_SPAWN := Vector3(0.0, 1.2, 6.0)
const PROTECTED_SPAWN_RADIUS := 3.0

## The field beacon that anchors the Bloomfields hub.
const FIELD_BEACON_POSITION := Vector3(-2.0, 0.7, 2.0)

## The grazer's authored home, kept clear of the beacon so the first scan is a
## short, readable walk rather than a point-blank encounter.
const GRAZER_HOME := Vector3(2.0, 0.9, 1.0)

## The scan raycast reaches 8 m (12 m with the Resonance Map equipped). Every
## creature spawn point is authored inside this corridor from a route node.
const SCAN_RANGE := 8.0

## Habitat zone definitions. `x_min`/`x_max` are the biome band edges for the
## authored cycle offset; `z_min`/`z_max` are the playable footprint.
const ZONES := [
	{
		"id": &"bloomfields",
		"display_name": "Bloomfields",
		"biome_index": BLOOMFIELDS_INDEX,
		"x_min": -2.0,
		"x_max": 1.0,
		"z_min": -18.0,
		"z_max": 18.0,
		"role": "hub",
		"pacing": "release",
		"landmark": "Field beacon",
		"landmark_position": FIELD_BEACON_POSITION,
		"description": "Open teal flats. The expedition hub: the field beacon, the first grazer scan and the safe spawn all live here.",
	},
	{
		"id": &"fungal_wetland",
		"display_name": "Fungal Wetland",
		"biome_index": FUNGAL_WETLAND_INDEX,
		"x_min": 1.0,
		"x_max": 4.0,
		"z_min": -18.0,
		"z_max": 18.0,
		"role": "resource",
		"pacing": "tension",
		"landmark": "Giant fungus grove",
		"landmark_position": Vector3(2.5, 0.0, -6.0),
		"description": "Dense cyan marsh. Spore clusters and the Spore Filter splice; the fog is thick until the filter is equipped.",
	},
	{
		"id": &"relay_scar",
		"display_name": "Relay Scar",
		"biome_index": RELAY_SCAR_INDEX,
		"x_min": 4.0,
		"x_max": 7.0,
		"z_min": -18.0,
		"z_max": 18.0,
		"role": "objective",
		"pacing": "escalation",
		"landmark": "Collapsed relay obelisk",
		"landmark_position": Vector3(5.5, 0.0, -4.0),
		"description": "Broken relay ground. Signal shards for the Resonance Map and the long-range scan reward.",
	},
]

## Creature spawn points. Each entry is a designed encounter: it names the
## creature, the habitat it belongs to, the route node the player reads it from,
## and the tactical options the space offers.
const CREATURE_SPAWNS := [
	{
		"id": &"grazer_hub",
		"creature": &"bloomfields_grazer",
		"display_name": "Bloomfields grazer",
		"zone": &"bloomfields",
		"position": GRAZER_HOME,
		"read_from": &"hub_beacon",
		"tactical_options": ["walk approach for a calm high-quality scan", "sprint to force a flee and a low-quality scan", "circle behind the beacon for a flank read"],
		"fallback": &"hub_beacon",
		"sample_item_id": &"organic_unit",
		"unlocks": &"glide_weave",
	},
	{
		"id": &"grazer_flat_north",
		"creature": &"bloomfields_grazer",
		"display_name": "Bloomfields grazer (north flat)",
		"zone": &"bloomfields",
		"position": Vector3(0.0, 0.9, -9.0),
		"read_from": &"bloom_north_fork",
		"tactical_options": ["scan from the fork at range", "use the beacon as a fallback", "glide from the ridge spur to close distance"],
		"fallback": &"bloom_north_fork",
		"sample_item_id": &"organic_unit",
		"unlocks": &"glide_weave",
	},
	{
		"id": &"moth_beacon",
		"creature": &"lumen_moth",
		"display_name": "Lumen moth",
		"zone": &"bloomfields",
		"position": Vector3(-2.0, 2.5, 2.0),
		"read_from": &"hub_beacon",
		"tactical_options": ["scan the orbiting moth from the beacon", "wait for the orbit to bring it into the reticle", "equip Lumen Sense to shorten the scan"],
		"fallback": &"hub_beacon",
		"sample_item_id": &"lumen_dust",
		"unlocks": &"lumen_sense",
	},
	{
		"id": &"fungus_wetland",
		"creature": &"low_cyan_fungus",
		"display_name": "Low-cyan fungus",
		"zone": &"fungal_wetland",
		"position": Vector3(2.5, 0.35, -6.0),
		"read_from": &"wetland_grove",
		"tactical_options": ["sample from the grove edge", "equip Spore Filter to read through the fog", "retreat to the hub beacon if spores rise"],
		"fallback": &"wetland_grove",
		"sample_item_id": &"spore_cluster",
		"unlocks": &"spore_filter",
	},
	{
		"id": &"fungus_wetland_south",
		"creature": &"low_cyan_fungus",
		"display_name": "Low-cyan fungus (south pool)",
		"zone": &"fungal_wetland",
		"position": Vector3(2.5, 0.35, 7.0),
		"read_from": &"wetland_south_pool",
		"tactical_options": ["sample beside the luminous pool", "use the pool light to read the target", "fall back to the wetland grove"],
		"fallback": &"wetland_south_pool",
		"sample_item_id": &"spore_cluster",
		"unlocks": &"spore_filter",
	},
	{
		"id": &"shard_relay",
		"creature": &"resonant_signal_shard",
		"display_name": "Resonant signal shard",
		"zone": &"relay_scar",
		"position": Vector3(5.5, 0.6, -4.0),
		"read_from": &"relay_obelisk",
		"tactical_options": ["scan the shard from the obelisk", "approach from the south to avoid the pulse", "equip Resonance Map for the long-range read"],
		"fallback": &"relay_obelisk",
		"sample_item_id": &"signal_shard",
		"unlocks": &"resonance_map",
	},
	{
		"id": &"shard_relay_south",
		"creature": &"resonant_signal_shard",
		"display_name": "Resonant signal shard (south edge)",
		"zone": &"relay_scar",
		"position": Vector3(5.5, 0.6, 6.0),
		"read_from": &"relay_south_edge",
		"tactical_options": ["scan from the south edge", "use the obelisk as a fallback", "glide down from the ridge spur"],
		"fallback": &"relay_south_edge",
		"sample_item_id": &"signal_shard",
		"unlocks": &"resonance_map",
	},
]

## Resource nodes. These are the harvestable props the environment prop field
## already generates; the zone system records where they are authored to sit so
## the loop has a predictable supply of every sample item.
const RESOURCE_NODES := [
	{"id": &"tideglass_hub", "kind": &"tideglass_cluster", "zone": &"bloomfields", "position": Vector3(-1.0, 0.0, 4.0), "yields": &"signal_shard", "amount": 1},
	{"id": &"tideglass_north", "kind": &"tideglass_cluster", "zone": &"bloomfields", "position": Vector3(0.0, 0.0, -12.0), "yields": &"signal_shard", "amount": 1},
	{"id": &"veil_reed_wetland", "kind": &"veil_reed", "zone": &"fungal_wetland", "position": Vector3(2.5, 0.0, -2.0), "yields": &"spore_cluster", "amount": 1},
	{"id": &"veil_reed_pool", "kind": &"veil_reed", "zone": &"fungal_wetland", "position": Vector3(2.5, 0.0, 10.0), "yields": &"spore_cluster", "amount": 1},
	{"id": &"relay_obelisk_node", "kind": &"relay_obelisk", "zone": &"relay_scar", "position": Vector3(5.5, 0.0, -4.0), "yields": &"signal_shard", "amount": 1},
	{"id": &"relay_obelisk_south", "kind": &"relay_obelisk", "zone": &"relay_scar", "position": Vector3(5.5, 0.0, 8.0), "yields": &"signal_shard", "amount": 1},
]

## Traversal route graph. `kind` is "critical" for the main path and "optional"
## for reward spurs. `links` are the node ids reachable in one traversal leg.
## The graph is validated at runtime: every node must be reachable from the hub
## and no node may be a dead end (a node with a single link that is not the hub).
const ROUTE_NODES := [
	{"id": &"hub_beacon", "zone": &"bloomfields", "position": FIELD_BEACON_POSITION, "kind": "critical", "links": [&"bloom_south_fork", &"bloom_north_fork", &"wetland_grove"]},
	{"id": &"bloom_south_fork", "zone": &"bloomfields", "position": Vector3(0.0, 0.0, 10.0), "kind": "critical", "links": [&"hub_beacon", &"wetland_south_pool"]},
	{"id": &"bloom_north_fork", "zone": &"bloomfields", "position": Vector3(0.0, 0.0, -6.0), "kind": "critical", "links": [&"hub_beacon", &"wetland_grove", &"ridge_spur"]},
	{"id": &"wetland_grove", "zone": &"fungal_wetland", "position": Vector3(2.5, 0.0, -6.0), "kind": "critical", "links": [&"hub_beacon", &"bloom_north_fork", &"relay_obelisk"]},
	{"id": &"wetland_south_pool", "zone": &"fungal_wetland", "position": Vector3(2.5, 0.0, 7.0), "kind": "critical", "links": [&"bloom_south_fork", &"relay_south_edge"]},
	{"id": &"relay_obelisk", "zone": &"relay_scar", "position": Vector3(5.5, 0.0, -4.0), "kind": "critical", "links": [&"wetland_grove", &"relay_south_edge", &"ridge_spur"]},
	{"id": &"relay_south_edge", "zone": &"relay_scar", "position": Vector3(5.5, 0.0, 6.0), "kind": "critical", "links": [&"wetland_south_pool", &"relay_obelisk"]},
	{"id": &"ridge_spur", "zone": &"relay_scar", "position": Vector3(6.5, 0.0, -14.0), "kind": "optional", "links": [&"bloom_north_fork", &"relay_obelisk"]},
]

## Marker colours per zone, used for the greybox landmark markers.
const ZONE_MARKER_COLORS := {
	&"bloomfields": Color(0.25, 0.95, 0.78, 1.0),
	&"fungal_wetland": Color(0.35, 0.55, 1.0, 1.0),
	&"relay_scar": Color(1.0, 0.45, 0.12, 1.0),
}

@export var build_markers := true
@export var marker_radius := 0.35

var _markers: Array[Node3D] = []
var _validation_errors: Array[String] = []

func _ready() -> void:
	_apply_biome_offset()
	_validate_route_graph()
	if build_markers:
		_build_markers()

## Pushes the authored biome cycle offset onto the world controller so the
## rendered biome bands line up with the zone definitions. Safe to call when the
## world controller is absent (e.g. in an isolated test scene).
func _apply_biome_offset() -> void:
	var world := get_parent()
	if world != null and world.has_method("set") and "biome_cycle_offset" in world:
		world.set("biome_cycle_offset", BIOME_CYCLE_OFFSET)

# ---------------------------------------------------------------------------
# Public data accessors
# ---------------------------------------------------------------------------

func get_zone(zone_id: StringName) -> Dictionary:
	for zone in ZONES:
		if zone["id"] == zone_id:
			return zone
	return {}

func get_zone_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for zone in ZONES:
		ids.append(zone["id"])
	return ids

func get_creature_spawns(zone_id: StringName = &"") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for spawn in CREATURE_SPAWNS:
		if zone_id == &"" or spawn["zone"] == zone_id:
			result.append(spawn)
	return result

func get_resource_nodes(zone_id: StringName = &"") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node in RESOURCE_NODES:
		if zone_id == &"" or node["zone"] == zone_id:
			result.append(node)
	return result

func get_route_nodes() -> Array[Dictionary]:
	return ROUTE_NODES.duplicate(true)

func get_critical_path() -> Array[StringName]:
	var path: Array[StringName] = []
	for node in ROUTE_NODES:
		if node["kind"] == "critical":
			path.append(node["id"])
	return path

func get_optional_spurs() -> Array[StringName]:
	var spurs: Array[StringName] = []
	for node in ROUTE_NODES:
		if node["kind"] == "optional":
			spurs.append(node["id"])
	return spurs

func get_zone_for_position(position: Vector3) -> StringName:
	for zone in ZONES:
		if position.x >= float(zone["x_min"]) and position.x < float(zone["x_max"]):
			return zone["id"]
	return &""

func get_validation_errors() -> Array[String]:
	return _validation_errors.duplicate()

func is_valid() -> bool:
	return _validation_errors.is_empty()

# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------

## Confirms the level supports the full loop without dead ends:
##   - every route node is reachable from the hub,
##   - no non-hub node has fewer than two links (no dead ends),
##   - every creature spawn sits inside its zone band,
##   - every creature spawn is within scan range of the node it is read from.
func _validate_route_graph() -> void:
	_validation_errors.clear()
	var node_by_id := {}
	for node in ROUTE_NODES:
		node_by_id[node["id"]] = node

	# Reachability from the hub.
	var reachable := {&"hub_beacon": true}
	var frontier: Array[StringName] = [&"hub_beacon"]
	while not frontier.is_empty():
		var current: StringName = frontier.pop_back()
		var current_node: Dictionary = node_by_id.get(current, {})
		for link in current_node.get("links", []):
			if not reachable.has(link):
				reachable[link] = true
				frontier.append(link)
	for node in ROUTE_NODES:
		if not reachable.has(node["id"]):
			_validation_errors.append("Route node '%s' is unreachable from the hub" % node["id"])

	# Dead-end check: a non-hub node must have at least two links.
	for node in ROUTE_NODES:
		var links: Array = node.get("links", [])
		if node["id"] != &"hub_beacon" and links.size() < 2:
			_validation_errors.append("Route node '%s' is a dead end (%d link)" % [node["id"], links.size()])

	# Spawn placement checks.
	for spawn in CREATURE_SPAWNS:
		var zone := get_zone(spawn["zone"])
		if zone.is_empty():
			_validation_errors.append("Spawn '%s' references unknown zone '%s'" % [spawn["id"], spawn["zone"]])
			continue
		var position: Vector3 = spawn["position"]
		if position.x < float(zone["x_min"]) or position.x >= float(zone["x_max"]):
			_validation_errors.append("Spawn '%s' is outside the %s band" % [spawn["id"], spawn["zone"]])
		var read_node: Dictionary = node_by_id.get(spawn["read_from"], {})
		if read_node.is_empty():
			_validation_errors.append("Spawn '%s' reads from unknown node '%s'" % [spawn["id"], spawn["read_from"]])
			continue
		var distance: float = position.distance_to(read_node["position"])
		if distance > SCAN_RANGE:
			_validation_errors.append("Spawn '%s' is %.1f m from its read node (scan range %.1f m)" % [spawn["id"], distance, SCAN_RANGE])

	# Resource placement checks.
	for node in RESOURCE_NODES:
		var zone := get_zone(node["zone"])
		if zone.is_empty():
			_validation_errors.append("Resource '%s' references unknown zone '%s'" % [node["id"], node["zone"]])
			continue
		var position: Vector3 = node["position"]
		if position.x < float(zone["x_min"]) or position.x >= float(zone["x_max"]):
			_validation_errors.append("Resource '%s' is outside the %s band" % [node["id"], node["zone"]])

# ---------------------------------------------------------------------------
# Greybox markers
# ---------------------------------------------------------------------------

func _build_markers() -> void:
	for child in _markers:
		if is_instance_valid(child):
			child.queue_free()
	_markers.clear()
	for zone in ZONES:
		_add_marker(zone["landmark_position"], ZONE_MARKER_COLORS.get(zone["id"], Color.WHITE), "Zone_%s" % zone["id"])
	for spawn in CREATURE_SPAWNS:
		_add_marker(spawn["position"], Color(1.0, 0.85, 0.3, 1.0), "Spawn_%s" % spawn["id"])
	for node in RESOURCE_NODES:
		_add_marker(node["position"], Color(0.4, 0.9, 1.0, 1.0), "Resource_%s" % node["id"])

func _add_marker(position: Vector3, color: Color, marker_name: String) -> void:
	var marker := MeshInstance3D.new()
	marker.name = marker_name
	var mesh := SphereMesh.new()
	mesh.radius = marker_radius
	mesh.height = marker_radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	marker.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.6
	marker.material_override = material
	marker.position = position + Vector3.UP * 0.6
	add_child(marker)
	_markers.append(marker)

func get_marker_count() -> int:
	return _markers.size()
