class_name SeedriftArtPipelineBootstrap
extends Node
## One-node installer for the Seedrift art pipeline.
##
## Add this node to the main scene (or as an autoload) and it will:
##   - create the pooled VFX manager, LOD manager, adaptive performance director
##     and the F3 performance probe,
##   - apply the shared terrain shader to any registered clipmap / terrain node,
##   - decorate the environment prop field with the reed, pool and crystal shaders,
##   - register prop LOD groups,
##   - forward gameplay events to the VFX manager when the event bus exposes them.
##
## Everything is additive: existing systems keep working if this node is absent.

@export var install_vfx := true
@export var install_lod := true
@export var install_performance_director := true
@export var install_perf_probe := true
@export var decorate_prop_field := true
@export var starting_quality: SeedriftPerformanceDirector.Quality = SeedriftPerformanceDirector.Quality.HIGH

var vfx_manager: SeedriftVfxManager
var lod_manager: SeedriftLodManager
var performance_director: SeedriftPerformanceDirector
var perf_probe: SeedriftPerfProbe

func _ready() -> void:
	add_to_group("art_pipeline_bootstrap")
	if install_vfx:
		vfx_manager = SeedriftVfxManager.new()
		vfx_manager.name = "VfxManager"
		add_child(vfx_manager)
	if install_lod:
		lod_manager = SeedriftLodManager.new()
		lod_manager.name = "LodManager"
		add_child(lod_manager)
	if install_performance_director:
		performance_director = SeedriftPerformanceDirector.new()
		performance_director.name = "PerformanceDirector"
		performance_director.starting_tier = starting_quality
		add_child(performance_director)
	if install_perf_probe:
		perf_probe = SeedriftPerfProbe.new()
		perf_probe.name = "PerfProbe"
		add_child(perf_probe)
	call_deferred("_wire_scene")

func _wire_scene() -> void:
	_apply_terrain_shaders()
	if decorate_prop_field:
		_decorate_prop_fields()
	_register_prop_lod_groups()
	_connect_event_bus()

## Applies the shared terrain biome shader to every clipmap / terrain node.
func _apply_terrain_shaders() -> void:
	for node in get_tree().get_nodes_in_group("terrain"):
		if node is SeedriftPlanetaryClipmap:
			_apply_clipmap_shader(node)

func _apply_clipmap_shader(clipmap: SeedriftPlanetaryClipmap) -> void:
	# The clipmap already builds shader materials per ring; just make sure the
	# night glow matches the current time-of-day if a world node is present.
	var world := get_tree().get_first_node_in_group("planetary_world")
	if world != null and world.has_method("get_night_factor"):
		clipmap.set_night_glow(float(world.get_night_factor()))

## Swaps the prop field's flat materials for the shared shader materials.
func _decorate_prop_fields() -> void:
	for field in get_tree().get_nodes_in_group("environment_prop_field"):
		_decorate_prop_field(field)

func _decorate_prop_field(field: Node3D) -> void:
	var reed_material := SeedriftShaderLibrary.reed_material()
	var pool_material := SeedriftShaderLibrary.water_material()
	var crystal_material := SeedriftShaderLibrary.creature_material(
		Color(0.05, 0.68, 0.78, 1.0), Color(0.02, 0.55, 0.9, 1.0), 2.4
	)
	for child in field.get_children():
		var prefix := String(child.name)
		if prefix.begins_with("VeilReed_"):
			_swap_materials(child, reed_material)
		elif prefix.begins_with("LuminousPool_"):
			_swap_materials(child, pool_material)
		elif prefix.begins_with("TideglassCluster_"):
			_swap_materials(child, crystal_material)

func _swap_materials(root: Node, material: Material) -> void:
	for node in root.get_children():
		if node is MeshInstance3D:
			node.material_override = material
		_swap_materials(node, material)

## Registers distance LOD groups for the prop field's large props.
func _register_prop_lod_groups() -> void:
	if lod_manager == null:
		return
	for field in get_tree().get_nodes_in_group("environment_prop_field"):
		for child in field.get_children():
			if not (child is Node3D):
				continue
			var prefix := String(child.name)
			if prefix.begins_with("RelayObelisk_") or prefix.begins_with("GiantFungus_") or prefix.begins_with("RootArch_"):
				# Single-mesh props: register a two-level group (full / hidden) so
				# far props stop drawing without a per-frame visibility check.
				var group_id := StringName("%s_%d" % [prefix.get_slice("_", 0), child.get_index()])
				lod_manager.register_group(group_id, [child], [0.0, 55.0])

## Forwards gameplay events to the VFX manager when the event bus exposes them.
func _connect_event_bus() -> void:
	if vfx_manager == null:
		return
	var bus := get_tree().get_first_node_in_group("event_bus")
	if bus == null:
		return
	if bus.has_signal("scan_completed"):
		bus.scan_completed.connect(_on_scan_completed)
	if bus.has_signal("sample_collected"):
		bus.sample_collected.connect(_on_sample_collected)

func _on_scan_completed(target_position: Vector3) -> void:
	vfx_manager.spawn(&"scan_pulse", target_position)

func _on_sample_collected(target_position: Vector3) -> void:
	vfx_manager.spawn(&"sample_collect", target_position)

## Convenience accessor used by gameplay code.
func play_effect(effect_id: StringName, position: Vector3) -> bool:
	if vfx_manager == null:
		return false
	return vfx_manager.spawn(effect_id, position)
