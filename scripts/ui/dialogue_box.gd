extends CanvasLayer
## Seedrift DialogueBox — presentation layer for DialogueManager.
##
## Builds its own UI in code so it can be dropped into any scene without .tscn surgery.
## It is a pure observer: it listens to DialogueManager signals and calls back into
## advance()/choose(). It never owns narrative state.
##
## Add as a child of the HUD (or any CanvasLayer) — it sets its own layer above the HUD.

const PANEL_BG := Color(0.03, 0.06, 0.09, 0.94)
const ACCENT := Color(0.35, 0.85, 0.85)
const ACCENT_VIOLET := Color(0.62, 0.45, 0.95)
const TEXT_COLOR := Color(0.88, 0.95, 0.96)
const DIM := Color(0.55, 0.68, 0.72)

## Speaker -> accent colour. The Chorus gets violet (memory); humans get cyan.
const SPEAKER_COLORS := {
    "MIRA": Color(0.95, 0.72, 0.35),
    "SABLE": Color(0.45, 0.9, 0.75),
    "CHORUS": ACCENT_VIOLET,
    "WARDEN": ACCENT,
    "ACCORD": Color(0.6, 0.75, 0.95),
}

var _root: Control
var _panel: PanelContainer
var _speaker_label: Label
var _text_label: RichTextLabel
var _choices_box: VBoxContainer
var _continue_hint: Label
var _typewriter: float = 0.0
var _full_text: String = ""
var _typing := false
const CHARS_PER_SECOND := 55.0

func _ready() -> void:
    layer = 90
    _build_ui()
    _root.visible = false
    var dm := get_node_or_null("/root/DialogueManager")
    if dm == null:
        push_warning("DialogueBox: DialogueManager autoload not found")
        return
    dm.dialogue_started.connect(_on_dialogue_started)
    dm.line_shown.connect(_on_line_shown)
    dm.choices_shown.connect(_on_choices_shown)
    dm.dialogue_ended.connect(_on_dialogue_ended)

func _build_ui() -> void:
    _root = Control.new()
    _root.set_anchors_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)

    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    margin.offset_left = 48
    margin.offset_right = -48
    margin.offset_top = -320
    margin.offset_bottom = -40
    margin.mouse_filter = Control.MOUSE_FILTER_STOP
    _root.add_child(margin)

    _panel = PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = PANEL_BG
    style.border_color = ACCENT
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    style.content_margin_left = 28
    style.content_margin_right = 28
    style.content_margin_top = 20
    style.content_margin_bottom = 20
    _panel.add_theme_stylebox_override("panel", style)
    margin.add_child(_panel)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 12)
    _panel.add_child(vbox)

    _speaker_label = Label.new()
    _speaker_label.add_theme_font_size_override("font_size", 20)
    _speaker_label.add_theme_color_override("font_color", ACCENT)
    vbox.add_child(_speaker_label)

    _text_label = RichTextLabel.new()
    _text_label.bbcode_enabled = true
    _text_label.fit_content = true
    _text_label.scroll_active = false
    _text_label.custom_minimum_size = Vector2(0, 96)
    _text_label.add_theme_font_size_override("normal_font_size", 18)
    _text_label.add_theme_color_override("default_color", TEXT_COLOR)
    vbox.add_child(_text_label)

    _choices_box = VBoxContainer.new()
    _choices_box.add_theme_constant_override("separation", 6)
    vbox.add_child(_choices_box)

    _continue_hint = Label.new()
    _continue_hint.text = "[space] continue"
    _continue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _continue_hint.add_theme_font_size_override("font_size", 13)
    _continue_hint.add_theme_color_override("font_color", DIM)
    vbox.add_child(_continue_hint)

func _unhandled_input(event: InputEvent) -> void:
    if not _root.visible:
        return
    var dm := get_node_or_null("/root/DialogueManager")
    if dm == null:
        return
    if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_SPACE):
        if _typing:
            _finish_typing()
        elif _choices_box.get_child_count() == 0:
            dm.advance()
        get_viewport().set_input_as_handled()
    elif event is InputEventKey and event.pressed and not _typing:
        # Number keys 1-4 select a choice.
        var idx := -1
        match event.keycode:
            KEY_1: idx = 0
            KEY_2: idx = 1
            KEY_3: idx = 2
            KEY_4: idx = 3
        if idx >= 0 and idx < _choices_box.get_child_count():
            dm.choose(idx)
            get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    if not _typing:
        return
    _typewriter += delta * CHARS_PER_SECOND
    var shown := int(_typewriter)
    if shown >= _full_text.length():
        _finish_typing()
        return
    _text_label.text = _full_text.substr(0, shown)

func _on_dialogue_started(_graph_id: StringName) -> void:
    _root.visible = true
    _clear_choices()

func _on_line_shown(speaker: String, text: String, _portrait: String) -> void:
    _root.visible = true
    _speaker_label.text = speaker
    _speaker_label.add_theme_color_override("font_color", SPEAKER_COLORS.get(speaker, ACCENT))
    _full_text = text
    _typewriter = 0.0
    _typing = true
    _text_label.text = ""
    _continue_hint.visible = true

func _on_choices_shown(choices: Array) -> void:
    _clear_choices()
    if choices.is_empty():
        return
    _continue_hint.visible = false
    for i in choices.size():
        var choice: Dictionary = choices[i]
        var button := Button.new()
        button.text = "%d.  %s" % [i + 1, String(choice.get("text", "..."))]
        button.alignment = HORIZONTAL_ALIGNMENT_LEFT
        button.add_theme_font_size_override("font_size", 16)
        button.pressed.connect(_on_choice_pressed.bind(i))
        _choices_box.add_child(button)

func _on_choice_pressed(index: int) -> void:
    var dm := get_node_or_null("/root/DialogueManager")
    if dm != null:
        dm.choose(index)

func _on_dialogue_ended(_graph_id: StringName, _ending_id: StringName) -> void:
    _root.visible = false
    _clear_choices()
    _typing = false

func _finish_typing() -> void:
    _typing = false
    _text_label.text = _full_text

func _clear_choices() -> void:
    for child in _choices_box.get_children():
        child.queue_free()
