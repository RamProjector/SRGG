extends CanvasLayer
## Presentation-only HUD for the first Seedrift expedition loop.

var prompt_label: Label
var progress_label: Label
var status_label: Label
var notification_label: Label
var objective_label: Label
var mode_label: Label
var reticle: Label
var stamina_bar: ColorRect
var stamina_fill: ColorRect
var stamina_label: Label
var xp_label: Label
var player: Node
var expedition: SeedriftExpeditionController
var inventory: SeedriftInventory
var splice_manager: SeedriftSpliceManager
var _last_prompt := ""
var _last_progress := ""
var _last_status := ""
var _last_objective := ""
var _notification_serial := 0

const ICON_SAMPLE := preload("res://assets/ui/icons/icon_sample.svg")
const ICON_MOTH := preload("res://assets/ui/icons/icon_moth.svg")
const ICON_FUNGUS := preload("res://assets/ui/icons/icon_fungus.svg")
const ICON_BEACON := preload("res://assets/ui/icons/icon_beacon.svg")
const ICON_SHARD := preload("res://assets/ui/icons/icon_shard.svg")
const ICON_WEAVE := preload("res://assets/ui/icons/icon_weave.svg")
const ICON_SCAN := preload("res://assets/ui/icons/icon_scan.svg")
const ICON_WARNING := preload("res://assets/ui/icons/icon_warning.svg")
const HUD_PANEL_ART := preload("res://assets/ui/hud_panel_art.png")
const SPECIMEN_CARD_ART := preload("res://assets/ui/specimen_card_art.png")
var _notification_icon: TextureRect
var _animated_icons: Array[TextureRect] = []
var _notification_visible := false
var _pulse_time := 0.0
var _map_panel: Control
var _map_viewport: SubViewport
var _map_player_marker: MeshInstance3D
var _map_globe: MeshInstance3D
var _map_label: Label
var _planetary_world: SeedriftPlanetaryWorld
var _map_cube_sphere: SeedriftCubeSphereTerrain
var _event_bus: Node
var _game_state: Node

func _ready() -> void:
    _planetary_world = get_parent() as SeedriftPlanetaryWorld
    _event_bus = get_node_or_null("/root/EventBus")
    _game_state = get_node_or_null("/root/GameState")
    _build_hud()
    player = get_tree().get_first_node_in_group("player")
    if player == null:
        return
    expedition = player.get_node("ExpeditionController") as SeedriftExpeditionController
    inventory = player.get_node("Inventory") as SeedriftInventory
    splice_manager = player.get_node("SpliceManager") as SeedriftSpliceManager
    expedition.target_changed.connect(_on_target_changed)
    expedition.progress_changed.connect(_on_progress_changed)
    expedition.scan_completed_with_quality.connect(_on_scan_quality)
    inventory.changed.connect(_on_inventory_changed)
    splice_manager.changed.connect(_on_splice_changed)
    if _game_state != null:
        _game_state.connect("xp_changed", Callable(self, "_on_xp_changed"))
        _game_state.connect("time_of_day_changed", Callable(self, "_on_time_changed"))
    if _event_bus != null:
        _event_bus.connect("notification_requested", Callable(self, "_on_notification"))
        _event_bus.connect("sample_completed", Callable(self, "_on_sample_completed"))
        _event_bus.connect("target_scan_completed", Callable(self, "_on_scan_completed"))
    _on_target_changed(expedition.current_target)
    _on_progress_changed(0.0, "")
    _refresh_status()
    _refresh_objective()
    _refresh_camera_mode()

func _build_hud() -> void:
    var art := TextureRect.new()
    art.position = Vector2(8, 8)
    art.size = Vector2(450, 194)
    art.texture = HUD_PANEL_ART
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    art.modulate = Color(0.35, 0.72, 0.9, 0.72)
    add_child(art)
    var panel := ColorRect.new()
    panel.position = Vector2(18, 18)
    panel.size = Vector2(430, 184)
    panel.color = Color(0.015, 0.055, 0.075, 0.86)
    add_child(panel)

    var specimen_card := TextureRect.new()
    specimen_card.position = Vector2(1070, 96)
    specimen_card.size = Vector2(170, 255)
    specimen_card.texture = SPECIMEN_CARD_ART
    specimen_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    specimen_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    specimen_card.modulate = Color(0.55, 0.85, 0.95, 0.62)
    add_child(specimen_card)

    var title := _make_label(Vector2(36, 28), Vector2(350, 28), 22)
    title.text = "SEEDRIFT  /  BLOOMFIELDS"
    title.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86, 1))
    _make_icon(ICON_BEACON, Vector2(10, 62), Vector2(22, 22))
    objective_label = _make_label(Vector2(40, 62), Vector2(390, 42), 18)
    objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _make_icon(ICON_SAMPLE, Vector2(36, 112), Vector2(22, 22))
    _make_icon(ICON_MOTH, Vector2(112, 112), Vector2(22, 22))
    _make_icon(ICON_FUNGUS, Vector2(188, 112), Vector2(22, 22))
    _make_icon(ICON_SHARD, Vector2(264, 112), Vector2(22, 22))
    _make_icon(ICON_WEAVE, Vector2(340, 112), Vector2(22, 22))
    status_label = _make_label(Vector2(36, 142), Vector2(390, 28), 14)
    mode_label = _make_label(Vector2(1030, 22), Vector2(220, 52), 15)
    mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _make_icon(ICON_SCAN, Vector2(624, 336), Vector2(32, 32))
    reticle = _make_label(Vector2(632, 343), Vector2(16, 28), 24)
    reticle.text = ""
    # Stamina bar (bottom center, above prompt).
    stamina_bar = ColorRect.new()
    stamina_bar.position = Vector2(520, 560)
    stamina_bar.size = Vector2(240, 10)
    stamina_bar.color = Color(0.02, 0.06, 0.08, 0.7)
    add_child(stamina_bar)
    stamina_fill = ColorRect.new()
    stamina_fill.position = Vector2(2, 2)
    stamina_fill.size = Vector2(236, 6)
    stamina_fill.color = Color(0.35, 0.95, 0.8, 0.9)
    stamina_bar.add_child(stamina_fill)
    stamina_label = _make_label(Vector2(520, 572), Vector2(240, 18), 12)
    stamina_label.text = "STAMINA"
    xp_label = _make_label(Vector2(770, 572), Vector2(220, 18), 14)
    xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    prompt_label = _make_label(Vector2(470, 606), Vector2(340, 34), 20)
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    progress_label = _make_label(Vector2(430, 644), Vector2(420, 34), 18)
    progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _notification_icon = _make_icon(ICON_WARNING, Vector2(18, 560), Vector2(26, 26))
    notification_label = _make_label(Vector2(54, 560), Vector2(700, 36), 18)
    _build_terrain_map()

func _build_terrain_map() -> void:
    _map_panel = Control.new()
    _map_panel.position = Vector2(760, 286)
    _map_panel.size = Vector2(500, 354)
    add_child(_map_panel)
    var map_frame := TextureRect.new()
    map_frame.position = Vector2.ZERO
    map_frame.size = _map_panel.size
    map_frame.texture = HUD_PANEL_ART
    map_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    map_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    map_frame.modulate = Color(0.32, 0.78, 0.95, 0.84)
    _map_panel.add_child(map_frame)
    var container := SubViewportContainer.new()
    container.position = Vector2(18, 30)
    container.size = Vector2(464, 300)
    container.stretch = true
    _map_panel.add_child(container)
    _map_viewport = SubViewport.new()
    _map_viewport.size = Vector2i(464, 300)
    _map_viewport.transparent_bg = false
    _map_viewport.world_3d = World3D.new()
    container.add_child(_map_viewport)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.5, 18)
    camera.rotation_degrees = Vector3(-4, 0, 0)
    camera.fov = 48.0
    _map_viewport.add_child(camera)
    camera.current = true
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, -25, 0)
    light.light_energy = 1.4
    _map_viewport.add_child(light)
    _map_globe = MeshInstance3D.new()
    var globe_mesh := SphereMesh.new()
    globe_mesh.radius = 6.2
    globe_mesh.height = 12.4
    globe_mesh.radial_segments = 48
    globe_mesh.rings = 24
    _map_globe.mesh = globe_mesh
    var globe_material := ShaderMaterial.new()
    var globe_shader := Shader.new()
    globe_shader.code = "shader_type spatial; render_mode diffuse_burley, specular_schlick_ggx; uniform float coverage = 0.0; void fragment(){ float band = fract(UV.x * 12.0); vec3 a = vec3(0.04,0.22,0.22); vec3 b = vec3(0.05,0.30,0.36); vec3 c = vec3(0.14,0.16,0.34); vec3 d = vec3(0.25,0.12,0.18); vec3 col = a; if (band < 0.25) { col = mix(a,b,smoothstep(0.0,0.25,band)); } else if (band < 0.5) { col = mix(b,c,smoothstep(0.25,0.5,band)); } else if (band < 0.75) { col = mix(c,d,smoothstep(0.5,0.75,band)); } else { col = mix(d,a,smoothstep(0.75,1.0,band)); } float ocean = smoothstep(0.48,0.52,abs(NORMAL.y)); col = mix(col, vec3(0.02,0.12,0.24), ocean * 0.35); ALBEDO = col; ROUGHNESS = 0.78; EMISSION = col * 0.22; }"
    globe_material.shader = globe_shader
    _map_globe.material_override = globe_material
    _map_viewport.add_child(_map_globe)
    _map_cube_sphere = SeedriftCubeSphereTerrain.new()
    _map_cube_sphere.planet_radius = 6.22
    _map_cube_sphere.max_level = 2
    _map_cube_sphere.tile_resolution = 8
    _map_viewport.add_child(_map_cube_sphere)
    var beacon_marker := MeshInstance3D.new()
    var beacon_mesh := SphereMesh.new()
    beacon_mesh.radius = 0.28
    beacon_mesh.height = 0.56
    beacon_marker.mesh = beacon_mesh
    beacon_marker.position = Vector3(0, 0, 6.45)
    var beacon_material := StandardMaterial3D.new()
    beacon_material.albedo_color = Color(1, 0.58, 0.16, 1)
    beacon_material.emission_enabled = true
    beacon_material.emission = Color(1, 0.28, 0.04, 1)
    beacon_material.emission_energy_multiplier = 2.0
    beacon_marker.material_override = beacon_material
    _map_viewport.add_child(beacon_marker)
    _map_player_marker = MeshInstance3D.new()
    var player_mesh := SphereMesh.new()
    player_mesh.radius = 0.22
    player_mesh.height = 0.44
    _map_player_marker.mesh = player_mesh
    var player_material := StandardMaterial3D.new()
    player_material.albedo_color = Color(0.35, 1, 0.86, 1)
    player_material.emission_enabled = true
    player_material.emission = Color(0.1, 0.9, 0.62, 1)
    player_material.emission_energy_multiplier = 2.4
    _map_player_marker.material_override = player_material
    _map_viewport.add_child(_map_player_marker)
    var title := _make_label(Vector2(22, 4), Vector2(260, 24), 16)
    title.text = "3D PLANET GLOBE  [M]"
    title.reparent(_map_panel)
    _map_label = _make_label(Vector2(300, 4), Vector2(176, 24), 14)
    _map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _map_label.reparent(_map_panel)
    _map_panel.visible = false
    _map_cube_sphere.process_mode = Node.PROCESS_MODE_DISABLED

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"map_toggle"):
        _map_panel.visible = not _map_panel.visible
        if _map_cube_sphere != null:
            _map_cube_sphere.process_mode = Node.PROCESS_MODE_INHERIT if _map_panel.visible else Node.PROCESS_MODE_DISABLED
        if _event_bus != null:
            _event_bus.emit_signal("ui_sound_requested", &"UI/Map_Open" if _map_panel.visible else &"UI/Click")
        if _map_panel.visible:
            if _event_bus != null:
                _event_bus.call("notify", "Terrain map opened  •  M to close")

func _make_icon(texture: Texture2D, position: Vector2, size: Vector2) -> TextureRect:
    var icon := TextureRect.new()
    icon.position = position
    icon.size = size
    icon.texture = texture
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    add_child(icon)
    _animated_icons.append(icon)
    return icon

func _make_label(position: Vector2, size: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.position = position
    label.size = size
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", Color(0.72, 0.98, 0.94, 1))
    add_child(label)
    return label

func _process(delta: float) -> void:
    _pulse_time += delta
    for index in _animated_icons.size():
        var icon := _animated_icons[index]
        if is_instance_valid(icon):
            var pulse := 0.82 + sin(_pulse_time * 2.2 + float(index) * 0.7) * 0.12
            icon.modulate = Color(pulse, pulse, pulse, 1.0)
    if notification_label != null:
        var notification_target := 54.0 if _notification_visible else -720.0
        notification_label.position.x = move_toward(notification_label.position.x, notification_target, delta * 1100.0)
        _notification_icon.position.x = move_toward(_notification_icon.position.x, notification_target - 36.0, delta * 1100.0)
    if _map_player_marker != null and player != null:
        var coordinates := _planetary_world.world_to_planetary(player.global_position) if _planetary_world != null else Vector2(player.global_position.x / 18.0 * PI, player.global_position.z / 18.0 * (PI * 0.5))
        var longitude := coordinates.x
        var latitude := coordinates.y
        var radius := 6.45
        _map_player_marker.position = Vector3(cos(latitude) * sin(longitude) * radius, sin(latitude) * radius, cos(latitude) * cos(longitude) * radius)
        if _map_cube_sphere != null and _map_panel != null and _map_panel.visible:
            var direction := Vector3(cos(latitude) * sin(longitude), sin(latitude), cos(latitude) * cos(longitude))
            _map_cube_sphere.stream_at(direction)
    if _map_label != null:
            _map_label.text = "CHARTED  %03d%%" % int(_state_value("map_coverage", 0.0))
    _refresh_stamina()
    _refresh_xp_label()
    _refresh_camera_mode()
    _refresh_objective()

func _on_target_changed(target: Node) -> void:
    var next_prompt := "E  %s" % target.get_interaction_prompt() if target != null else ""
    if next_prompt == _last_prompt:
        return
    _last_prompt = next_prompt
    prompt_label.text = next_prompt

func _on_progress_changed(progress: float, label: String) -> void:
    var bonus := "  • LUMEN SENSE" if label == "Scanning" and splice_manager != null and splice_manager.has_equipped(&"lumen_sense") else ""
    if label == "Scanning" and splice_manager != null and splice_manager.has_equipped(&"resonance_map"):
        bonus += "  • RESONANCE MAP"
    var next_progress := "%s%s  %d%%" % [label, bonus, int(progress * 100.0)] if not label.is_empty() else ""
    if next_progress == _last_progress:
        return
    _last_progress = next_progress
    progress_label.text = next_progress

func _on_inventory_changed(_snapshot: Dictionary) -> void:
    _refresh_status()

func _on_splice_changed(_unlocked: Array[StringName], _equipped: Array[StringName]) -> void:
    _refresh_status()
    _refresh_objective()

func _refresh_status() -> void:
    if inventory == null or splice_manager == null:
        return
    var organic := inventory.count(&"organic_unit")
    var lumen := inventory.count(&"lumen_dust")
    var spores := inventory.count(&"spore_cluster")
    var shards := inventory.count(&"signal_shard")
    var map_status := "MAP %03d%%" % int(_state_value("map_coverage", 0.0)) if bool(_state_value("resonance_map_crafted", false)) else "MAP --"
    var next_status := "SAMPLES %02d   LUMEN %02d   SPORES %02d   SHARDS %02d   %s" % [organic, lumen, spores, shards, map_status]
    if next_status == _last_status:
        return
    _last_status = next_status
    status_label.text = next_status

func _refresh_objective() -> void:
    if objective_label == null:
        return
    var next_step: String = str(_game_state.call("get_expedition_objective")) if _game_state != null else "Scan the Bloomfields grazer"
    if not bool(_state_value("resonance_map_crafted", false)) and inventory != null and inventory.count(&"signal_shard") >= 2:
        next_step = "Return to a field beacon to craft the Resonance Map"
    elif bool(_state_value("resonance_map_crafted", false)) and float(_state_value("map_coverage", 0.0)) < 100.0:
        next_step = "Traverse the field to chart the Resonance Map  (%d%%)" % int(_state_value("map_coverage", 0.0))
    if inventory != null and inventory.count(&"organic_unit") > 0:
        next_step = "Return to the field beacon and press E"
    var objective: String = "OBJECTIVE  •  " + next_step
    if objective == _last_objective:
        return
    _last_objective = objective
    objective_label.text = objective

func _refresh_camera_mode() -> void:
    if mode_label != null:
        var biome := str(_state_value("current_biome", &"bloomfields")).replace("_", " ").to_upper()
        var camera_mode := str(_state_value("camera_mode", &"first_person")).to_upper()
        mode_label.text = "VIEW  %s\nBIOME  %s" % [camera_mode, biome]

func _state_value(property_name: String, fallback: Variant) -> Variant:
    if _game_state == null:
        return fallback
    var value = _game_state.get(property_name)
    return fallback if value == null else value

func _refresh_stamina() -> void:
    if player == null or stamina_fill == null:
        return
    var value: float = float(player.get("stamina"))
    var ratio: float = clamp(value / 100.0, 0.0, 1.0)
    stamina_fill.size = Vector2(236.0 * ratio, 6.0)
    # Color shifts from cyan to amber to red as stamina drains.
    if ratio > 0.5:
        stamina_fill.color = Color(0.35, 0.95, 0.8, 0.9)
    elif ratio > 0.2:
        stamina_fill.color = Color(0.95, 0.75, 0.3, 0.9)
    else:
        stamina_fill.color = Color(0.95, 0.3, 0.25, 0.95)

func _refresh_xp_label() -> void:
    if xp_label == null or _game_state == null:
        return
    var xp: int = int(_game_state.get("xp_total"))
    var time_label: String = str(_game_state.call("get_time_label")) if _game_state.has_method("get_time_label") else ""
    xp_label.text = "XP %d   %s" % [xp, time_label]

func _on_xp_changed(total: int, _gained: int) -> void:
    if xp_label == null:
        return
    xp_label.text = "XP %d" % total

func _on_time_changed(_normalized: float, label: String) -> void:
    if xp_label != null:
        var xp: int = int(_game_state.get("xp_total"))
        xp_label.text = "XP %d   %s" % [xp, label]

func _on_scan_quality(_target_id: StringName, quality: float, xp_amount: int) -> void:
    _on_notification("Scan quality %d%%  •  +%d XP" % [int(round(quality * 100.0)), xp_amount], &"success")

func _on_notification(message: String, _severity: StringName) -> void:
    _notification_serial += 1
    var serial := _notification_serial
    notification_label.text = message
    _notification_visible = not message.is_empty()
    _notification_icon.visible = _notification_visible
    get_tree().create_timer(3.0).timeout.connect(func() -> void:
        if serial == _notification_serial:
            notification_label.text = ""
            _notification_visible = false
    )

func _on_scan_completed(_target_id: StringName, _quality: float) -> void:
    _refresh_objective()
    _on_notification("Field log updated  •  sample route unlocked", &"success")

func _on_sample_completed(_target_id: StringName, item_id: StringName, _quality: float) -> void:
    _on_notification("Sample acquired  •  %s" % item_id, &"success")
    _refresh_objective()
