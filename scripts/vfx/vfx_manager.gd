class_name SeedriftVfxManager
extends Node
## Pooled, budget-capped VFX manager for Seedrift.
##
## Design goals:
## - Never allocate a particle system at spawn time: emitters are pooled per
##   effect id and reused.
## - Enforce a hard particle + overdraw budget per platform tier so a burst of
##   effects can never blow the frame budget.
## - Degrade gracefully: when the budget is exhausted, low-priority effects are
##   dropped instead of stalling the frame.
##
## Uses CPUParticles3D (not GPUParticles3D) because the project renders with the
## GL Compatibility backend, where CPU particles are the guaranteed-safe path on
## low-end and mobile targets.

signal effect_spawned(effect_id: StringName, active_particles: int)
signal effect_dropped(effect_id: StringName, reason: StringName)
signal budget_changed(active_particles: int, overdraw_layers: int)

enum Tier { MOBILE, DESKTOP, HIGH }

## Per-tier hard caps. Overdraw is the silent killer on mobile, so it is capped
## separately from raw particle count.
const TIER_BUDGETS := {
	Tier.MOBILE: {"max_particles": 500, "max_overdraw": 3, "max_emitters": 24},
	Tier.DESKTOP: {"max_particles": 2000, "max_overdraw": 6, "max_emitters": 64},
	Tier.HIGH: {"max_particles": 4000, "max_overdraw": 8, "max_emitters": 96},
}

## Effect definitions. `overdraw` is the number of transparent layers the effect
## stacks; `priority` decides who survives when the budget is full.
const EFFECTS := {
	&"scan_pulse": {"amount": 24, "lifetime": 0.9, "overdraw": 2, "priority": 3, "color": Color(0.35, 1.0, 0.86, 1.0), "speed": 2.4, "spread": 180.0, "scale": 0.10},
	&"sample_collect": {"amount": 32, "lifetime": 1.1, "overdraw": 2, "priority": 3, "color": Color(0.18, 0.95, 0.76, 1.0), "speed": 1.8, "spread": 180.0, "scale": 0.12},
	&"ambient_spore": {"amount": 12, "lifetime": 4.0, "overdraw": 1, "priority": 1, "color": Color(0.25, 0.08, 0.85, 1.0), "speed": 0.25, "spread": 60.0, "scale": 0.09},
	&"footstep_dust": {"amount": 8, "lifetime": 0.6, "overdraw": 1, "priority": 2, "color": Color(0.30, 0.42, 0.40, 1.0), "speed": 0.9, "spread": 45.0, "scale": 0.08},
	&"biome_transition": {"amount": 40, "lifetime": 1.6, "overdraw": 3, "priority": 2, "color": Color(0.20, 0.60, 0.90, 1.0), "speed": 1.2, "spread": 180.0, "scale": 0.14},
}

@export var tier: Tier = Tier.DESKTOP
## Global multiplier applied to every effect's particle count (quality scaling).
@export_range(0.1, 2.0, 0.05) var density_scale := 1.0
@export var enabled := true

var _pools: Dictionary = {}
var _active: Array[CPUParticles3D] = []
var _active_particles := 0
var _active_overdraw := 0

func _ready() -> void:
	add_to_group("vfx_manager")

func set_tier(new_tier: Tier) -> void:
	if new_tier == tier:
		return
	tier = new_tier
	_trim_to_budget()

func get_budget() -> Dictionary:
	return TIER_BUDGETS[tier]

func get_active_particle_count() -> int:
	return _active_particles

func get_active_overdraw() -> int:
	return _active_overdraw

## Spawns an effect at a world position. Returns true when it was accepted.
func spawn(effect_id: StringName, position: Vector3, normal: Vector3 = Vector3.UP) -> bool:
	if not enabled:
		return false
	if not EFFECTS.has(effect_id):
		push_warning("SeedriftVfxManager: unknown effect id '%s'" % effect_id)
		return false
	var definition: Dictionary = EFFECTS[effect_id]
	var budget: Dictionary = TIER_BUDGETS[tier]
	var amount: int = max(1, int(round(float(definition["amount"]) * density_scale)))
	var overdraw: int = int(definition["overdraw"])
	if _active_particles + amount > int(budget["max_particles"]):
		if not _evict_for(amount, int(definition["priority"])):
			effect_dropped.emit(effect_id, &"particle_budget")
			return false
	if _active_overdraw + overdraw > int(budget["max_overdraw"]):
		if not _evict_for(amount, int(definition["priority"])):
			effect_dropped.emit(effect_id, &"overdraw_budget")
			return false
	var emitter := _acquire(effect_id)
	if emitter == null:
		effect_dropped.emit(effect_id, &"emitter_budget")
		return false
	_configure(emitter, definition, amount)
	emitter.global_position = position
	if normal.length_squared() > 0.0001:
		emitter.look_at(position + normal, Vector3.UP)
	emitter.emitting = true
	_active.append(emitter)
	_active_particles += amount
	_active_overdraw += overdraw
	effect_spawned.emit(effect_id, _active_particles)
	budget_changed.emit(_active_particles, _active_overdraw)
	return true

func _acquire(effect_id: StringName) -> CPUParticles3D:
	var pool: Array = _pools.get(effect_id, [])
	for emitter in pool:
		if is_instance_valid(emitter) and not emitter.emitting and not _active.has(emitter):
			return emitter
	var budget: Dictionary = TIER_BUDGETS[tier]
	if _pools.size() >= int(budget["max_emitters"]):
		return null
	var created := CPUParticles3D.new()
	created.name = "Vfx_%s" % effect_id
	created.one_shot = true
	created.explosiveness = 0.9
	created.local_coords = false
	created.draw_order = CPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	add_child(created)
	pool.append(created)
	_pools[effect_id] = pool
	return created

func _configure(emitter: CPUParticles3D, definition: Dictionary, amount: int) -> void:
	emitter.amount = amount
	emitter.lifetime = float(definition["lifetime"])
	emitter.mesh = _mote_mesh()
	emitter.material_override = SeedriftShaderLibrary.spore_material(Color(definition["color"]), 1.4)
	emitter.direction = Vector3.UP
	emitter.spread = float(definition["spread"])
	emitter.initial_velocity_min = float(definition["speed"]) * 0.5
	emitter.initial_velocity_max = float(definition["speed"])
	emitter.gravity = Vector3(0.0, -0.4, 0.0)
	emitter.scale_amount_min = float(definition["scale"]) * 0.6
	emitter.scale_amount_max = float(definition["scale"])
	emitter.color = Color(definition["color"])

func _mote_mesh() -> QuadMesh:
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE
	return mesh

## Evicts the lowest-priority active emitters until `amount` particles fit.
func _evict_for(amount: int, incoming_priority: int) -> bool:
	var budget: Dictionary = TIER_BUDGETS[tier]
	var candidates := _active.duplicate()
	candidates.sort_custom(func(a: CPUParticles3D, b: CPUParticles3D) -> bool:
		return _priority_of(a) < _priority_of(b))
	for emitter in candidates:
		if _active_particles + amount <= int(budget["max_particles"]):
			return true
		if _priority_of(emitter) > incoming_priority:
			return false
		_release(emitter)
	return _active_particles + amount <= int(budget["max_particles"])

func _priority_of(emitter: CPUParticles3D) -> int:
	for effect_id in EFFECTS:
		if String(emitter.name).ends_with(String(effect_id)):
			return int(EFFECTS[effect_id]["priority"])
	return 0

func _release(emitter: CPUParticles3D) -> void:
	if not is_instance_valid(emitter):
		return
	emitter.emitting = false
	_active.erase(emitter)
	_recount()

func _process(_delta: float) -> void:
	var still_active: Array[CPUParticles3D] = []
	for emitter in _active:
		if is_instance_valid(emitter) and emitter.emitting:
			still_active.append(emitter)
	_active = still_active
	_recount()

func _recount() -> void:
	var particles := 0
	var overdraw := 0
	for emitter in _active:
		if not is_instance_valid(emitter):
			continue
		particles += emitter.amount
		for effect_id in EFFECTS:
			if String(emitter.name).ends_with(String(effect_id)):
				overdraw += int(EFFECTS[effect_id]["overdraw"])
				break
	_active_particles = particles
	_active_overdraw = overdraw

func _trim_to_budget() -> void:
	var budget: Dictionary = TIER_BUDGETS[tier]
	while _active_particles > int(budget["max_particles"]) and not _active.is_empty():
		_release(_active[0])
	budget_changed.emit(_active_particles, _active_overdraw)
