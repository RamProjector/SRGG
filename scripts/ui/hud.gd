extends CanvasLayer
## Presentation-only HUD for the Seedrift expedition loop.
##
## Shows the closed core loop at a glance: objective, carried samples, Research
## Data + Rank, health, hazard pressure, and the upgrade menu (U). A win panel
## appears when the Relay Obelisk comes online.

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
var research_label: Label
var health_bar: ColorRect
var health_fill: ColorRect
var hazard_bar: ColorRect
var hazard_fill: ColorRect
var hazard_label: Label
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
var _ledger: Node
var _upgrade_panel: Control
var _upgrade_rows: VBoxContainer
var _win_panel: Control

func _ready() -> void:
    _planetary_world = get_parent() as SeedriftPlanetaryWorld
    _event_bus = get_node_or_null("/root/EventBus")
    _game_state = get_node_or_null("/root/GameState")
    _ledger = get_node_or_null("/root/ResearchLedger")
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
        _game_state.connect("health_changed", Callable(self, "_on_health_changed"))
    if _ledger != null:
        _ledger.connect("rd_changed", Callable(self, "_on_rd_changed"))
        _ledger.connect("rank_changed", Callable(self, "_on_rank_changed"))
        _ledger.connect("upgrades_changed", Callable(self, "_refresh_upgrade_panel"))
    if _event_bus != null:
        _event_bus.connect("notification_requested", Callable(self, "_on_notification"))
        _event_bus.connect("sample_completed", Callable(self, "_on_sample_completed"))
        _event_bus.connect("target_scan_completed", Callable(self, "_on_scan_completed"))
        _event_bus.connect("game_won", Callable(self, "_on_game_won"))
    _on_target_changed(expedition.current_target)
    _on_progress_changed(0.0, "")
    _refresh_status()
    _refresh_objective()
    _refresh_camera_mode()
    _refresh_research()
    _refresh_health()
    _refresh_upgrade_panel()

func _build_hud() -> void:
    var art := TextureRect.new()
    art.position = Vector2(8, 8)
    art.size = Vector2(450, 194)
    art.texture = HUD_PANEL_ART
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    art.modulate = Color(0.35, 0.72, 0.9, 0.72)
    add_child(art)
    _register_animated(art)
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
    _register_animated(specimen_card)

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
    # Health + hazard bars (top right, under the mode label).
    health_bar = ColorRect.new()
    health_bar.position = Vector2(1000, 84)
    health_bar.size = Vector2(240, 10)
    health_bar.color = Color(0.06, 0.02, 0.03, 0.7)
    add_child(health_bar)
    health_fill = ColorRect.new()
    health_fill.position = Vector2(2, 2)
    health_fill.size = Vector2(236, 6)
    health_fill.color = Color(0.95, 0.35, 0.4, 0.95)
    health_bar.add_child(health_fill)
    hazard_bar = ColorRect.new()
    hazard_bar.position = Vector2(1000, 100)
    hazard_bar.size = Vector2(240, 10)
    hazard_bar.color = Color(0.06, 0.05, 0.02, 0.7)
    add_child(hazard_bar)
    hazard_fill = ColorRect.new()
    hazard_fill.position = Vector2(2, 2)
    hazard_fill.size = Vector2(0, 6)
    hazard_fill.color = Color(0.95, 0.7, 0.25, 0.95)
    hazard_bar.add_child(hazard_fill)
    hazard_label = _make_label(Vector2(1000, 112), Vector2(240, 18), 12)
    hazard_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    research_label = _make_label(Vector2(1000, 130), Vector2(240, 20), 15)
    research_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    prompt_label = _make_label(Vector2(470, 606), Vector2(340, 34), 20)
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    progress_label = _make_label(Vector2(430, 644), Vector2(420, 34), 18)
    progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _notification_icon = _make_icon(ICON_WARNING, Vector2(18, 560), Vector2(26, 26))
    notification_label = _make_label(Vector2(54, 560), Vector2(700, 36), 18)
    _build_terrain_map()
    _build_upgrade_panel()
    _build_win_panel()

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

func _build_upgrade_panel() -> void:
    _upgrade_panel = Control.new()
    _upgrade_panel.position = Vector2(300, 120)
    _upgrade_panel.size = Vector2(680, 480)
    add_child(_upgrade_panel)
    var background := ColorRect.new()
    background.position = Vector2.ZERO
    background.size = _upgrade_panel.size
    background.color = Color(0.012, 0.045, 0.06, 0.94)
    _upgrade_panel.add_child(background)
    var title := Label.new()
    title.position = Vector2(24, 16)
    title.size = Vector2(600, 30)
    title.text = "RESEARCH  •  SPLICE & TOOL UPGRADES  [U to close]"
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86, 1))
    _upgrade_panel.add_child(title)
    _upgrade_rows = VBoxContainer.new()
    _upgrade_rows.position = Vector2(24, 60)
    _upgrade_rows.size = Vector2(632, 400)
    _upgrade_rows.add_theme_constant_override("separation", 8)
    _upgrade_panel.add_child(_upgrade_rows)
    _upgrade_panel.visible = false

func _build_win_panel() -> void:
    _win_panel = Control.new()
    _win_panel.size = Vector2(1280, 720)
    add_child(_win_panel)
    var background := ColorRect.new()
    background.size = Vector2(1280, 720)
    background.color = Color(0.01, 0.05, 0.07, 0.9)
    _win_panel.add_child(background)
    var title := Label.new()
    title.position = Vector2(0, 250)
    title.size = Vector2(1280, 60)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.text = "RELAY ONLINE"
    title.add_theme_font_size_override("font_size", 52)
    title.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86, 1))
    _win_panel.add_child(title)
    var subtitle := Label.new()
    subtitle.position = Vector2(0, 330)
    subtitle.size = Vector2(1280, 40)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.text = "The Seedrift is charted. Expedition complete."
    subtitle.add_theme_font_size_override("font_size", 22)
    subtitle.add_theme_color_override("font_color", Color(0.75, 0.98, 0.94, 1))
    _win_panel.add_child(subtitle)
    var hint := Label.new()
    hint.position = Vector2(0, 400)
    hint.size = Vector2(1280, 30)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.text = "Keep exploring, or press F9 to save your expedition."
    hint.add_theme_font_size_override("font_size", 16)
    hint.add_theme_color_override("font_color", Color(0.6, 0.85, 0.85, 1))
    _win_panel.add_child(hint)
    _win_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"map_toggle"):
        _map_panel.visible = not _map_panel.visible
        if _map_cube_sphere != null:
            _map_cube_sphere.process_mode = Node.PROCESS_MODE_INHERIT if _map_panel.visible else Node.PROCESS_MODE_DISABLED
        if _map_panel.visible:
            if _event_bus != null:
                _event_bus.call("notify", "Terrain map opened  •  M to close")
    elif event.is_action_pressed(&"upgrade_menu"):
        _upgrade_panel.visible = not _upgrade_panel.visible
        if _upgrade_panel.visible:
            _refresh_upgrade_panel()

func _make_icon(texture: Texture2D, position: Vector2, size: Vector2) -> TextureRect:
    var icon := TextureRect.new()
    icon.position = position
    icon.size = size
    icon.texture = texture
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    add_child(icon)
    _register_animated(icon)
    return icon

func _register_animated(icon: TextureRect) -> void:
    ## Every textured HUD layer breathes. Record the authored tint first, because
    ## the pulse modulates brightness and must not flatten the artwork's colour.
    icon.set_meta("base_modulate", icon.modulate)
    _animated_icons.append(icon)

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
            var base: Color = icon.get_meta("base_modulate", Color.WHITE)
            # Scale brightness around the authored tint so the artwork layers keep
            # their colour and alpha while still reading as "alive".
            icon.modulate = Color(base.r * pulse, base.g * pulse, base.b * pulse, base.a)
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
    _refresh_hazard()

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
    _refresh_objective()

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
    var cores := inventory.count(&"predator_core")
    var weight := inventory.get_total_weight()
    var next_status := "SAMPLES %02d  LUMEN %02d  SPORES %02d  SHARDS %02d  CORES %02d   CARRY %.1f/%.1f" % [organic, lumen, spores, shards, cores, weight, inventory.max_weight]
    if next_status == _last_status:
        return
    _last_status = next_status
    status_label.text = next_status

func _refresh_objective() -> void:
    if objective_label == null:
        return
    var next_step: String = str(_game_state.call("get_expedition_objective")) if _game_state != null else "Scan the Bloomfields grazer"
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
    var maximum: float = maxf(float(player.get("max_stamina")), 1.0)
    var value: float = float(player.get("stamina"))
    var ratio: float = clamp(value / maximum, 0.0, 1.0)
    stamina_fill.size = Vector2(236.0 * ratio, 6.0)
    # Color shifts from cyan to amber to red as stamina drains.
    if ratio > 0.5:
        stamina_fill.color = Color(0.35, 0.95, 0.8, 0.9)
    elif ratio > 0.2:
        stamina_fill.color = Color(0.95, 0.75, 0.3, 0.9)
    else:
        stamina_fill.color = Color(0.95, 0.3, 0.25, 0.95)

func _refresh_health() -> void:
    if health_fill == null or _game_state == null:
        return
    var maximum: float = maxf(float(_game_state.get("max_health")), 1.0)
    var value: float = float(_game_state.get("health"))
    health_fill.size = Vector2(236.0 * clamp(value / maximum, 0.0, 1.0), 6.0)

func _refresh_hazard() -> void:
    if hazard_fill == null:
        return
    var field := get_tree().get_first_node_in_group("hazard_fields")
    if field == null:
        hazard_fill.size = Vector2(0, 6)
        hazard_label.text = ""
        return
    var ratio: float = float(field.call("hazard_ratio"))
    hazard_fill.size = Vector2(236.0 * ratio, 6.0)
    var label: String = str(field.call("hazard_label"))
    hazard_label.text = ("HAZARD  %s  %d%%" % [label, int(ratio * 100.0)]) if not label.is_empty() else ""

func _refresh_research() -> void:
    if research_label == null or _ledger == null:
        return
    research_label.text = "RD %d   RANK %d" % [int(_ledger.get("research_data")), int(_ledger.get("rank"))]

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

func _on_health_changed(_current: float, _maximum: float) -> void:
    _refresh_health()

func _on_rd_changed(_current: int, _lifetime: int) -> void:
    _refresh_research()
    _refresh_upgrade_panel()

func _on_rank_changed(_rank: int, _reward: String) -> void:
    _refresh_research()
    _refresh_upgrade_panel()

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

func _on_game_won() -> void:
    if _win_panel != null:
        _win_panel.visible = true

# ---------------------------------------------------------------------------
# Upgrade menu
# ---------------------------------------------------------------------------

func _refresh_upgrade_panel() -> void:
    if _upgrade_rows == null or _ledger == null:
        return
    for child in _upgrade_rows.get_children():
        child.queue_free()
    var splices := [
        {"id": &"carry_weave", "name": "Carry Weave", "desc": "+5 carry weight per tier"},
        {"id": &"stamina_core", "name": "Stamina Core", "desc": "+15 max stamina per tier"},
        {"id": &"scan_array", "name": "Scan Array", "desc": "faster, higher-quality scans"},
        {"id": &"sample_rig", "name": "Sample Rig", "desc": "faster sampling"},
    ]
    for entry in splices:
        _add_upgrade_row(entry["id"], entry["name"], entry["desc"], false)
    for tool_id in [&"signal_array", &"thermal_weave", &"pressure_shell"]:
        _add_upgrade_row(tool_id, String(tool_id).replace("_", " ").capitalize(), "tool blueprint", true)

func _add_upgrade_row(id: StringName, display: String, description: String, is_tool: bool) -> void:
    var button := Button.new()
    button.custom_minimum_size = Vector2(632, 44)
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    var text := ""
    if is_tool:
        var owned := bool(_ledger.call("has_tool", id))
        text = "%s  —  %s  •  %s" % [display, description, "OWNED" if owned else "%d RD" % int(_ledger.call("tool_cost", id))]
        button.disabled = owned
        button.pressed.connect(func() -> void:
            _ledger.call("unlock_tool", id)
            _refresh_upgrade_panel()
        )
    else:
        var tier := int(_ledger.call("splice_tier", id))
        var cost := int(_ledger.call("upgrade_cost", id))
        text = "%s  —  %s  •  T%d/3  •  %s" % [display, description, tier, "MAX" if cost < 0 else "%d RD" % cost]
        button.disabled = cost < 0
        button.pressed.connect(func() -> void:
            _ledger.call("upgrade_splice", id)
            _refresh_upgrade_panel()
        )
    button.text = text
    _upgrade_rows.add_child(button)
