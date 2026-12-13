extends Node
## Centralized semantic input setup. Gameplay scripts should query actions, not raw keys.

const ACTIONS := {
    "move_forward": [KEY_W],
    "move_back": [KEY_S],
    "move_left": [KEY_A],
    "move_right": [KEY_D],
    "jump": [KEY_SPACE],
    "sprint": [KEY_SHIFT],
    "interact": [KEY_E],
    "toggle_camera": [KEY_V],
}

func _ready() -> void:
    _ensure_keyboard_actions()

func _ensure_keyboard_actions() -> void:
    for action_name in ACTIONS:
        if not InputMap.has_action(action_name):
            InputMap.add_action(action_name)
        for keycode in ACTIONS[action_name]:
            if _has_key_binding(action_name, keycode):
                continue
            var event := InputEventKey.new()
            event.physical_keycode = keycode
            InputMap.action_add_event(action_name, event)

func _has_key_binding(action_name: StringName, keycode: Key) -> bool:
    for event in InputMap.action_get_events(action_name):
        if event is InputEventKey and event.physical_keycode == keycode:
            return true
    return false
