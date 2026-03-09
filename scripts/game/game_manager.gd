extends Node3D
class_name GameManager

const COURT_HALF_X := 8.5
const COURT_HALF_Z := 3.5
const COURT_MARGIN_Z := 0.4
const NET_MARGIN_X := 0.9
const GROUND_HEIGHT := 0.18
const NET_HEIGHT := 1.45
const PLAYER_START := Vector3(-6.2, 0.0, 0.0)
const AI_START := Vector3(6.2, 0.0, 0.0)
const PLAYER_SERVE_POS := Vector3(-5.4, 1.1, 0.0)
const AI_SERVE_POS := Vector3(5.4, 1.1, 0.0)

@onready var camera: Camera3D = $Camera3D
@onready var player: PlayerController = $Player
@onready var opponent: AIController = $Opponent
@onready var shuttle: ShuttleController = $Shuttlecock
@onready var hud: HUDController = $HUD

var match_state := MatchState.new()
var score_state := ScoreState.new()
var paused_phase: int = MatchState.MatchPhase.SERVE
var paused_simulation_active := false
var point_reset_timer := 0.0
var ai_serve_delay := 0.0


func _ready() -> void:
	randomize()
	InputConfig.ensure_actions()
	_configure_camera()
	_configure_match_space()
	_connect_signals()
	_start_new_match()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause_match"):
		_toggle_pause()
	if match_state.phase == MatchState.MatchPhase.PAUSED:
		return
	if point_reset_timer > 0.0:
		point_reset_timer = max(0.0, point_reset_timer - delta)
		if point_reset_timer == 0.0 and match_state.phase == MatchState.MatchPhase.POINT_OVER:
			_prepare_serve(score_state.server)
	if ai_serve_delay > 0.0 and match_state.phase == MatchState.MatchPhase.SERVE and score_state.server == ScoreState.Side.AI:
		ai_serve_delay = max(0.0, ai_serve_delay - delta)
		if ai_serve_delay == 0.0:
			_ai_serve()


func _physics_process(_delta: float) -> void:
	if match_state.phase != MatchState.MatchPhase.RALLY:
		return
	var shuttle_state := shuttle.get_state_snapshot()
	if shuttle_state.owner_side != ScoreState.Side.AI:
		return
	var ai_shot_type := opponent.poll_swing_request(shuttle_state, player.global_position)
	if ai_shot_type != -1:
		_launch_for_side(ScoreState.Side.AI, ai_shot_type, false)


func _configure_camera() -> void:
	camera.position = Vector3(0.0, 8.2, 18.0)
	camera.look_at(Vector3(0.0, 1.4, 0.0), Vector3.UP)


func _configure_match_space() -> void:
	player.set_bounds(-COURT_HALF_X + 0.9, -NET_MARGIN_X, -COURT_HALF_Z + COURT_MARGIN_Z, COURT_HALF_Z - COURT_MARGIN_Z)
	opponent.set_bounds(NET_MARGIN_X, COURT_HALF_X - 0.9, -COURT_HALF_Z + COURT_MARGIN_Z, COURT_HALF_Z - COURT_MARGIN_Z)
	opponent.set_home_position(AI_START)
	shuttle.configure_playfield(COURT_HALF_X, COURT_HALF_Z, GROUND_HEIGHT, NET_HEIGHT, COURT_HALF_Z)


func _connect_signals() -> void:
	player.swing_requested.connect(_on_player_swing_requested)
	shuttle.ground_contact.connect(_on_shuttle_ground_contact)
	shuttle.net_contact.connect(_on_shuttle_net_contact)
	hud.play_again_requested.connect(_start_new_match)
	hud.exit_to_menu_requested.connect(_return_to_menu)


func _start_new_match() -> void:
	score_state = ScoreState.new()
	match_state = MatchState.new()
	point_reset_timer = 0.0
	ai_serve_delay = 0.0
	hud.hide_end_screen()
	hud.show_pause(false)
	hud.update_score(score_state)
	hud.show_message("First to 11. Win by 2. Space serves, Shift lobs.")
	_prepare_serve(ScoreState.Side.PLAYER)


func _prepare_serve(server_side: int) -> void:
	score_state.server = server_side
	player.reset_to(PLAYER_START)
	opponent.reset_to(AI_START)
	player.set_controls_enabled(true)
	player.set_frozen(false)
	opponent.set_ai_enabled(true)
	opponent.set_frozen(false)
	opponent.return_home()
	var serve_position := PLAYER_SERVE_POS if server_side == ScoreState.Side.PLAYER else AI_SERVE_POS
	shuttle.reset_for_serve(serve_position, ScoreState.opponent(server_side), server_side)
	_set_phase(MatchState.MatchPhase.SERVE)
	if server_side == ScoreState.Side.PLAYER:
		hud.show_message("Your serve. Press Space to start the rally.")
		ai_serve_delay = 0.0
	else:
		hud.show_message("Opponent serving...")
		ai_serve_delay = 0.8


func _on_player_swing_requested(shot_type: int) -> void:
	if match_state.phase == MatchState.MatchPhase.PAUSED or match_state.phase == MatchState.MatchPhase.POINT_OVER or match_state.phase == MatchState.MatchPhase.MATCH_OVER:
		return
	if match_state.phase == MatchState.MatchPhase.SERVE:
		if score_state.server == ScoreState.Side.PLAYER:
			_launch_for_side(ScoreState.Side.PLAYER, shot_type, true)
		return
	if match_state.phase != MatchState.MatchPhase.RALLY:
		return
	if shuttle.get_state_snapshot().owner_side != ScoreState.Side.PLAYER:
		return
	if not player.can_hit_shuttle(shuttle.global_position):
		return
	_launch_for_side(ScoreState.Side.PLAYER, shot_type, false)


func _ai_serve() -> void:
	if match_state.phase != MatchState.MatchPhase.SERVE or score_state.server != ScoreState.Side.AI:
		return
	var serve_type := MatchState.ShotType.LOB if randf() < 0.45 else MatchState.ShotType.FLAT
	_launch_for_side(ScoreState.Side.AI, serve_type, true)
	hud.show_message("Return the serve.")


func _launch_for_side(hitter_side: int, requested_shot_type: int, is_serve: bool) -> void:
	var shot_type := _normalize_shot_type(hitter_side, requested_shot_type, is_serve)
	var shot_profile := ShotProfile.for_shot_type(shot_type)
	var receiver_side := ScoreState.opponent(hitter_side)
	var origin := shuttle.global_position if is_serve else _hit_origin_for_side(hitter_side)
	origin.y = max(origin.y, 1.1)
	var target := _choose_target(hitter_side, shot_type)
	shuttle.launch(origin, target, shot_profile, receiver_side, hitter_side, is_serve)
	if hitter_side == ScoreState.Side.PLAYER:
		player.begin_recovery(shot_profile.recovery_time)
	else:
		opponent.begin_recovery(shot_profile.recovery_time)
	var prediction := LandingPredictor.predict(
		shuttle.get_state_snapshot(),
		shuttle.gravity,
		shuttle.drag,
		COURT_HALF_X,
		COURT_HALF_Z,
		GROUND_HEIGHT
	)
	if receiver_side == ScoreState.Side.AI:
		opponent.plan_for_incoming(prediction)
	else:
		opponent.return_home()
	_set_phase(MatchState.MatchPhase.RALLY)


func _normalize_shot_type(hitter_side: int, requested_shot_type: int, is_serve: bool) -> int:
	if is_serve and requested_shot_type == MatchState.ShotType.SMASH:
		return MatchState.ShotType.FLAT
	if hitter_side == ScoreState.Side.PLAYER and requested_shot_type == MatchState.ShotType.SMASH and shuttle.global_position.y < 1.35:
		return MatchState.ShotType.FLAT
	if hitter_side == ScoreState.Side.AI and requested_shot_type == MatchState.ShotType.SMASH and shuttle.global_position.y < 1.5:
		return MatchState.ShotType.FLAT
	return requested_shot_type


func _choose_target(hitter_side: int, shot_type: int) -> Vector3:
	var receiver_position := opponent.global_position if hitter_side == ScoreState.Side.PLAYER else player.global_position
	var direction := 1.0 if hitter_side == ScoreState.Side.PLAYER else -1.0
	var min_x := NET_MARGIN_X + 1.0
	var max_x := COURT_HALF_X - 0.8
	var target_x := absf(receiver_position.x) + randf_range(0.9, 1.8)
	if shot_type == MatchState.ShotType.LOB:
		target_x = max_x - randf_range(0.2, 0.8)
	elif shot_type == MatchState.ShotType.SMASH:
		target_x = absf(receiver_position.x) + randf_range(0.25, 0.8)
	target_x = clampf(target_x, min_x, max_x) * direction
	var z_sign := -signf(receiver_position.z)
	if z_sign == 0.0:
		z_sign = -1.0 if randf() < 0.5 else 1.0
	var target_z := receiver_position.z + z_sign * randf_range(0.9, 1.7)
	if shot_type == MatchState.ShotType.SMASH:
		target_z = receiver_position.z + randf_range(-0.8, 0.8)
	if shot_type == MatchState.ShotType.LOB:
		target_z += randf_range(-0.5, 0.5)
	target_z = clampf(target_z, -COURT_HALF_Z + 0.25, COURT_HALF_Z - 0.25)
	return Vector3(target_x, GROUND_HEIGHT, target_z)


func _hit_origin_for_side(side: int) -> Vector3:
	return player.get_hit_origin() if side == ScoreState.Side.PLAYER else opponent.get_hit_origin()


func _on_shuttle_ground_contact(_position: Vector3, in_bounds: bool) -> void:
	if match_state.phase != MatchState.MatchPhase.RALLY:
		return
	var shuttle_state := shuttle.get_state_snapshot()
	var point_winner := ScoreState.opponent(shuttle_state.owner_side) if in_bounds else shuttle_state.owner_side
	var reason := "clean winner" if in_bounds else "out ball"
	_complete_point(point_winner, reason)


func _on_shuttle_net_contact(_position: Vector3) -> void:
	if match_state.phase != MatchState.MatchPhase.RALLY:
		return
	var shuttle_state := shuttle.get_state_snapshot()
	_complete_point(shuttle_state.owner_side, "net fault")


func _complete_point(winner_side: int, reason: String) -> void:
	shuttle.stop_motion()
	player.set_frozen(true)
	opponent.set_frozen(true)
	var match_over := ScoreRules.award_point(score_state, winner_side)
	hud.update_score(score_state)
	var point_text := "You score on %s." % reason if winner_side == ScoreState.Side.PLAYER else "Opponent scores on %s." % reason
	hud.show_message(point_text)
	if match_over:
		_set_phase(MatchState.MatchPhase.MATCH_OVER)
		hud.show_end_screen(ScoreRules.result_text(score_state), winner_side == ScoreState.Side.PLAYER)
		return
	_set_phase(MatchState.MatchPhase.POINT_OVER)
	point_reset_timer = 1.25


func _toggle_pause() -> void:
	if match_state.phase == MatchState.MatchPhase.MATCH_OVER or match_state.phase == MatchState.MatchPhase.POINT_OVER:
		return
	if match_state.phase == MatchState.MatchPhase.PAUSED:
		player.set_frozen(false)
		opponent.set_frozen(false)
		player.set_controls_enabled(true)
		opponent.set_ai_enabled(true)
		shuttle.simulation_active = paused_simulation_active
		_set_phase(paused_phase)
		hud.show_pause(false)
		return
	paused_phase = match_state.phase
	paused_simulation_active = shuttle.simulation_active
	player.set_frozen(true)
	opponent.set_frozen(true)
	shuttle.simulation_active = false
	_set_phase(MatchState.MatchPhase.PAUSED)
	hud.show_pause(true)


func _set_phase(next_phase: int) -> void:
	match_state.previous_phase = match_state.phase
	match_state.phase = next_phase


func _return_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
