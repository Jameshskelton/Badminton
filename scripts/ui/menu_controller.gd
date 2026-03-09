extends Control
class_name MenuController

@onready var start_button: Button = $CenterPanel/Content/StartButton
@onready var quit_button: Button = $CenterPanel/Content/QuitButton


func _ready() -> void:
	InputConfig.ensure_actions()
	start_button.pressed.connect(_start_game)
	quit_button.pressed.connect(_quit_game)
	start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("swing"):
		_start_game()


func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/Match.tscn")


func _quit_game() -> void:
	get_tree().quit()
