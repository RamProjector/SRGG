class_name SeedriftAtmosphericEmitter
extends Node3D
## Authored owner for persistent fire, vent, or leak gas sources.
## The atmosphere controller leases each source so stale registrations expire
## if this node is removed or its scene unloads unexpectedly.

@export var emitter_id: StringName = &""
@export_range(0.5, 128.0, 0.5) var influence_radius := 8.0
@export_range(0.25, 10.0, 0.25) var refresh_interval := 1.0
@export var emissions: Dictionary = {}
@export var active := true

var _refresh_timer := 0.0
var _registered := false

func _ready() -> void:
    add_to_group("atmospheric_emitters")
    _refresh_timer = 0.0
    _refresh_source()

func _process(delta: float) -> void:
    if not active:
        if _registered:
            _remove_source()
        return
    _refresh_timer -= maxf(delta, 0.0)
    if _refresh_timer <= 0.0:
        _refresh_source()

func set_active(enabled: bool) -> void:
    if active == enabled:
        return
    active = enabled
    if not active:
        _remove_source()
    else:
        _refresh_timer = 0.0
        _refresh_source()

func set_emissions(next_emissions: Dictionary) -> bool:
    var atmosphere := get_node_or_null("/root/AtmosphereController")
    if atmosphere == null:
        return false
    var probe_id := _source_id() + ":probe"
    if not bool(atmosphere.call("set_local_source", probe_id, global_position, influence_radius, next_emissions, 0.5)):
        return false
    atmosphere.call("remove_local_source", probe_id)
    emissions = next_emissions.duplicate(true)
    _refresh_timer = 0.0
    _refresh_source()
    return true

func _refresh_source() -> void:
    _refresh_timer = clampf(refresh_interval, 0.25, 10.0)
    if not active:
        return
    var atmosphere := get_node_or_null("/root/AtmosphereController")
    if atmosphere == null or not atmosphere.has_method("set_local_source"):
        return
    _registered = bool(atmosphere.call(
        "set_local_source",
        _source_id(),
        global_position,
        clampf(influence_radius, 0.5, 128.0),
        emissions,
        maxf(refresh_interval * 3.0, 2.0)
    ))

func _remove_source() -> void:
    var atmosphere := get_node_or_null("/root/AtmosphereController")
    if atmosphere != null and atmosphere.has_method("remove_local_source"):
        atmosphere.call("remove_local_source", _source_id())
    _registered = false

func _source_id() -> String:
    if emitter_id != &"":
        return String(emitter_id)
    return "authored:" + str(get_path())

func _exit_tree() -> void:
    _remove_source()
