extends CanvasLayer
## Presentation-only HUD for the legacy planetary visualization prototype; not the scientific authority.

var prompt_label: Label
var progress_label: Label
var status_label: Label
var oxygen_label: Label
var splice_panel: PanelContainer
var splice_list: VBoxContainer
var splice_hint: Label
var _splice_buttons: Dictionary = {}
var notification_label: Label
var objective_label: Label
var mode_label: Label
var reticle: Label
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
var _oxygen_refresh_timer := 0.0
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
    inventory.changed.connect(_on_inventory_changed)
    splice_manager.changed.connect(_on_splice_changed)
    if _event_bus != null:
        _event_bus.connect("notification_requested", Callable(self, "_on_notification"))
        _event_bus.connect("sample_completed", Callable(self, "_on_sample_completed"))
        _event_bus.connect("target_scan_completed", Callable(self, "_on_scan_completed"))
    if _game_state != null and _game_state.has_signal("expedition_progress_changed"):
        _game_state.expedition_progress_changed.connect(_on_expedition_progress_changed)
    _on_target_changed(expedition.current_target)
    _on_progress_changed(0.0, "")
    _refresh_status()
    _refresh_objective()
    _refresh_splice_loadout()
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
    title.text = "ISOVYRA  /  FIELD PROTOTYPE"
    title.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86, 1))
    _make_icon(ICON_BEACON, Vector2(10, 62), Vector2(22, 22))
    objective_label = _make_label(Vector2(40, 62), Vector2(390, 42), 18)
    objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _make_icon(ICON_SAMPLE, Vector2(36, 112), Vector2(22, 22))
    _make_icon(ICON_MOTH, Vector2(112, 112), Vector2(22, 22))
    _make_icon(ICON_FUNGUS, Vector2(188, 112), Vector2(22, 22))
    _make_icon(ICON_SHARD, Vector2(264, 112), Vector2(22, 22))
    _make_icon(ICON_WEAVE, Vector2(340, 112), Vector2(22, 22))
    status_label = _make_label(Vector2(36, 142), Vector2(390, 24), 13)
    oxygen_label = _make_label(Vector2(36, 166), Vector2(390, 22), 13)
    mode_label = _make_label(Vector2(1030, 22), Vector2(220, 86), 15)
    mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _make_icon(ICON_SCAN, Vector2(624, 336), Vector2(32, 32))
    reticle = _make_label(Vector2(632, 343), Vector2(16, 28), 24)
    reticle.text = ""
    prompt_label = _make_label(Vector2(470, 606), Vector2(340, 34), 20)
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    progress_label = _make_label(Vector2(430, 644), Vector2(420, 34), 18)
    progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _notification_icon = _make_icon(ICON_WARNING, Vector2(18, 560), Vector2(26, 26))
    notification_label = _make_label(Vector2(54, 560), Vector2(700, 36), 18)
    _build_terrain_map()
    _build_splice_loadout()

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
    if event is InputEventKey and event.pressed and not event.echo:
        var slot := _splice_slot_for_key(event.keycode)
        if slot >= 0:
            _toggle_splice_slot(slot)
    if event.is_action_pressed(&"map_toggle"):
        _map_panel.visible = not _map_panel.visible
        if _map_cube_sphere != null:
            _map_cube_sphere.process_mode = Node.PROCESS_MODE_INHERIT if _map_panel.visible else Node.PROCESS_MODE_DISABLED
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
            _map_label.text = "CHARTED  " + str(int(_state_value("map_coverage", 0.0))).pad_zeros(3) + "%"
    _refresh_camera_mode()
    _refresh_objective()
    _oxygen_refresh_timer -= delta
    if _oxygen_refresh_timer <= 0.0:
        _oxygen_refresh_timer = 0.25
        _refresh_oxygen_status()

func _on_target_changed(target: Node) -> void:
    var next_prompt: String = "E  " + target.get_interaction_prompt() if target != null else ""
    if next_prompt == _last_prompt:
        return
    _last_prompt = next_prompt
    prompt_label.text = next_prompt

func _on_progress_changed(progress: float, label: String) -> void:
    var bonus := "  • LUMEN SENSE" if label == "Scanning" and splice_manager != null and splice_manager.has_equipped(&"lumen_sense") else ""
    if label == "Scanning" and splice_manager != null and splice_manager.has_equipped(&"resonance_map"):
        bonus += "  • RESONANCE MAP"
    var next_progress := label + bonus + "  " + str(int(progress * 100.0)) + "%" if not label.is_empty() else ""
    if next_progress == _last_progress:
        return
    _last_progress = next_progress
    progress_label.text = next_progress

func _on_inventory_changed(_snapshot: Dictionary) -> void:
    _refresh_status()

func _on_splice_changed(_unlocked: Array[StringName], _equipped: Array[StringName]) -> void:
    _refresh_status()
    _refresh_objective()
    _refresh_splice_loadout()

func _refresh_status() -> void:
    if inventory == null or splice_manager == null:
        return
    var organic := inventory.count(&"organic_unit")
    var lumen := inventory.count(&"lumen_dust")
    var spores := inventory.count(&"spore_cluster")
    var shards := inventory.count(&"signal_shard")
    var map_status := "MAP " + str(int(_state_value("map_coverage", 0.0))).pad_zeros(3) + "%" if bool(_state_value("resonance_map_crafted", false)) else "MAP --"
    var next_status := "SAMPLES " + str(organic).pad_zeros(2) + "   LUMEN " + str(lumen).pad_zeros(2) + "   SPORES " + str(spores).pad_zeros(2) + "   SHARDS " + str(shards).pad_zeros(2) + "   " + map_status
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
        next_step = "Traverse the field to chart the Resonance Map  (" + str(int(_state_value("map_coverage", 0.0))) + "%)"
    if inventory != null and inventory.count(&"organic_unit") > 0:
        next_step = "Return to the field beacon and press E"
    var objective: String = "FIELD STUDY  •  " + next_step
    if objective == _last_objective:
        return
    _last_objective = objective
    objective_label.text = objective


## A compact, directly usable splice loadout. Number keys and buttons share
## the same validated equip/unequip path; locked entries explain their source.
func _build_splice_loadout() -> void:
    splice_panel = PanelContainer.new()
    splice_panel.position = Vector2(18, 210)
    splice_panel.size = Vector2(360, 250)
    add_child(splice_panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 4)
    splice_panel.add_child(column)
    var heading := Label.new()
    heading.text = "WEAVE LOADOUT  •  1–7 TO TOGGLE"
    heading.add_theme_font_size_override("font_size", 15)
    heading.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86, 1))
    column.add_child(heading)
    splice_list = VBoxContainer.new()
    splice_list.add_theme_constant_override("separation", 2)
    column.add_child(splice_list)
    splice_hint = Label.new()
    splice_hint.text = "Capacity 0 / 3"
    splice_hint.add_theme_font_size_override("font_size", 12)
    column.add_child(splice_hint)
    _refresh_splice_loadout()

func _refresh_splice_loadout() -> void:
    if splice_list == null or splice_manager == null:
        return
    for child in splice_list.get_children():
        child.queue_free()
    _splice_buttons.clear()
    var splice_ids: Array[StringName] = [
        &"glide_weave", &"spore_filter", &"lumen_sense", &"thermal_weave",
        &"pressure_shell", &"toxin_scrubber", &"resonance_map"
    ]
    var definitions: Dictionary = splice_manager.get("definitions")
    var unlocked: Array = splice_manager.get("unlocked")
    var equipped: Array = splice_manager.get("equipped")
    for index in range(splice_ids.size()):
        var splice_id := splice_ids[index]
        var definition: Dictionary = definitions.get(splice_id, {})
        var is_unlocked := unlocked.has(splice_id)
        var is_equipped := equipped.has(splice_id)
        var button := Button.new()
        button.custom_minimum_size = Vector2(320, 25)
        button.alignment = HORIZONTAL_ALIGNMENT_LEFT
        var display_name := str(definition.get("display_name", splice_id))
        var cost := int(definition.get("cost", 0))
        var state := "EQUIPPED" if is_equipped else ("READY" if is_unlocked else "LOCKED")
        var source := str(definition.get("source", "unknown")).replace("_", " ")
        button.text = "[%d] %s  •  %s  •  %d" % [index + 1, display_name, state, cost]
        button.tooltip_text = str(definition.get("effect", "")) + ("\nUnlock source: " + source if not is_unlocked else "")
        button.disabled = not is_unlocked
        button.pressed.connect(_on_splice_button_pressed.bind(splice_id))
        splice_list.add_child(button)
        _splice_buttons[splice_id] = button
    if splice_hint != null:
        splice_hint.text = "Capacity %d / %d   •   Click or press 1–7" % [splice_manager.get_equipped_capacity(), int(splice_manager.get("capacity"))]

func _on_splice_button_pressed(splice_id: StringName) -> void:
    _toggle_splice(splice_id)

func _splice_slot_for_key(keycode: Key) -> int:
    match keycode:
        KEY_1: return 0
        KEY_2: return 1
        KEY_3: return 2
        KEY_4: return 3
        KEY_5: return 4
        KEY_6: return 5
        KEY_7: return 6
    return -1

func _toggle_splice_slot(slot: int) -> void:
    var splice_ids: Array[StringName] = [
        &"glide_weave", &"spore_filter", &"lumen_sense", &"thermal_weave",
        &"pressure_shell", &"toxin_scrubber", &"resonance_map"
    ]
    if slot >= 0 and slot < splice_ids.size():
        _toggle_splice(splice_ids[slot])

func _toggle_splice(splice_id: StringName) -> void:
    if splice_manager == null or not splice_manager.get("unlocked").has(splice_id):
        return
    if splice_manager.has_equipped(splice_id):
        splice_manager.unequip(splice_id)
    else:
        splice_manager.equip(splice_id)

func _refresh_oxygen_status() -> void:
    if oxygen_label == null or player == null or not is_instance_valid(player):
        return
    var survival: Dictionary = player.call("get_survival_snapshot") if player.has_method("get_survival_snapshot") else {}
    var reserve := maxf(float(survival.get("oxygen_reserve_seconds", 0.0)), 0.0)
    var canisters := inventory.count(&"oxygen_canister") if inventory != null else 0
    var partial_pressure := float(survival.get("oxygen_partial_pressure_kpa", 21.2))
    if partial_pressure < 16.0 and reserve <= 0.0:
        oxygen_label.text = "OXYGEN CRITICAL  •  NO RESERVE  •  CANISTERS " + str(canisters).pad_zeros(2)
        oxygen_label.add_theme_color_override("font_color", Color(1.0, 0.38, 0.28, 1.0))
    elif reserve > 0.0:
        var seconds := int(ceil(reserve))
        var time_text := "%02d:%02d" % [int(seconds / 60), seconds % 60]
        oxygen_label.text = "O2 RESERVE  " + time_text + "   •   CANISTERS " + str(canisters).pad_zeros(2)
        oxygen_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.86, 1.0))
    else:
        oxygen_label.text = "O2 STABLE  •  CANISTERS " + str(canisters).pad_zeros(2)
        oxygen_label.add_theme_color_override("font_color", Color(0.72, 0.98, 0.94, 1.0))

func _refresh_camera_mode() -> void:
    if mode_label != null:
        var biome := str(_state_value("current_biome", &"bloomfields")).replace("_", " ").to_upper()
        var camera_mode := str(_state_value("camera_mode", &"first_person")).to_upper()
        var status: Dictionary = _game_state.call("get_expedition_status") if _game_state != null and _game_state.has_method("get_expedition_status") else {}
        var rank := int(status.get("rank", 1))
        var biomes := int(status.get("biomes", 0))
        var coverage := int(status.get("coverage", 0.0))
        mode_label.text = "VIEW  " + camera_mode + "\nBIOME  " + biome + "\nRANK  " + str(rank) + "   BIOMES  " + str(biomes) + "\nCHARTED  " + str(coverage) + "%"

func _state_value(property_name: String, fallback: Variant) -> Variant:
    if _game_state == null:
        return fallback
    var value = _game_state.get(property_name)
    return fallback if value == null else value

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
    _on_notification("Sample acquired  •  " + str(item_id), &"success")
    _refresh_objective()

func _on_expedition_progress_changed(_stage: StringName, _rank: int) -> void:
    _refresh_camera_mode()
    _refresh_objective()
