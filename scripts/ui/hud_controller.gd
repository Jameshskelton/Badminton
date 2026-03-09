extends CanvasLayer
class_name HUDController

signal play_again_requested
signal exit_to_menu_requested

@onready var player_score_label: Label = $Overlay/PlayerScoreValue
@onready var ai_score_label: Label = $Overlay/AIScoreValue
@onready var message_label: Label = $Overlay/MessageLabel
@onready var pause_overlay: ColorRect = $Overlay/PauseOverlay
@onready var end_screen: Control = $Overlay/EndScreen
@onready var end_title: Label = $Overlay/EndScreen/Panel/Content/Title
@onready var end_body: Label = $Overlay/EndScreen/Panel/Content/Body
@onready var play_again_button: Button = $Overlay/EndScreen/Panel/Content/Buttons/PlayAgainButton
@onready var menu_button: Button = $Overlay/EndScreen/Panel/Content/Buttons/MenuButton


func _ready() -> void:
	play_again_button.pressed.connect(_on_play_again_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	hide_end_screen()


func update_score(score_state: ScoreState) -> void:
	player_score_label.text = str(score_state.player_points)
	ai_score_label.text = str(score_state.ai_points)


func show_message(text: String) -> void:
	message_label.text = text


func show_pause(visible: bool) -> void:
	pause_overlay.visible = visible


func show_end_screen(summary: String, player_won: bool) -> void:
	end_screen.visible = true
	end_title.text = "You Win" if player_won else "Match Over"
	end_body.text = summary
	play_again_button.grab_focus()


func hide_end_screen() -> void:
	end_screen.visible = false
	pause_overlay.visible = false


func _on_play_again_pressed() -> void:
	play_again_requested.emit()


func _on_menu_pressed() -> void:
	exit_to_menu_requested.emit()
