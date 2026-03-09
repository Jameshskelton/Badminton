extends RefCounted
class_name InputConfig

const DEFAULT_ACTIONS := {
	"move_left": KEY_A,
	"move_right": KEY_D,
	"move_in": KEY_W,
	"move_out": KEY_S,
	"swing": KEY_SPACE,
	"lob_modifier": KEY_SHIFT,
	"pause_match": KEY_ESCAPE,
}


static func ensure_actions() -> void:
	for action_name in DEFAULT_ACTIONS.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if InputMap.action_get_events(action_name).is_empty():
			var event := InputEventKey.new()
			event.physical_keycode = DEFAULT_ACTIONS[action_name]
			event.keycode = DEFAULT_ACTIONS[action_name]
			InputMap.action_add_event(action_name, event)
