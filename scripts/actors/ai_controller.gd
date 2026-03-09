extends CharacterBody3D
class_name AIController

@export var max_speed := 6.2
@export var acceleration := 13.0
@export var hit_reach := 1.8
@export var hit_height_range := Vector2(0.35, 4.5)
@export var reaction_base := 0.16
@export var reaction_jitter := 0.18

@onready var hit_origin: Marker3D = $HitOrigin

var ai_enabled := true
var frozen := false
var recovery_remaining := 0.0
var reaction_remaining := 0.0
var home_position := Vector3(6.2, 0.0, 0.0)
var movement_target := home_position
var min_x := 0.8
var max_x := 8.0
var min_z := -3.2
var max_z := 3.2


func _physics_process(delta: float) -> void:
	if frozen:
		return
	if recovery_remaining > 0.0:
		recovery_remaining = max(0.0, recovery_remaining - delta)
	if reaction_remaining > 0.0:
		reaction_remaining = max(0.0, reaction_remaining - delta)
	var target := home_position if not ai_enabled else movement_target
	var desired_direction := target - global_position
	desired_direction.y = 0.0
	if desired_direction.length() > 0.1:
		desired_direction = desired_direction.normalized()
	else:
		desired_direction = Vector3.ZERO
	var desired_velocity := desired_direction * max_speed
	velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)
	velocity.y = 0.0
	move_and_slide()
	global_position.x = clampf(global_position.x, min_x, max_x)
	global_position.z = clampf(global_position.z, min_z, max_z)
	global_position.y = 0.0


func set_bounds(min_x: float, max_x: float, min_z: float, max_z: float) -> void:
	self.min_x = min_x
	self.max_x = max_x
	self.min_z = min_z
	self.max_z = max_z


func set_home_position(position: Vector3) -> void:
	home_position = position
	movement_target = position


func set_ai_enabled(value: bool) -> void:
	ai_enabled = value


func set_frozen(value: bool) -> void:
	frozen = value
	if frozen:
		velocity = Vector3.ZERO


func begin_recovery(duration: float) -> void:
	recovery_remaining = max(recovery_remaining, duration)


func reset_to(position: Vector3) -> void:
	global_position = position
	velocity = Vector3.ZERO
	recovery_remaining = 0.0
	reaction_remaining = 0.0
	home_position = position
	movement_target = position
	frozen = false


func return_home() -> void:
	movement_target = home_position


func plan_for_incoming(prediction: LandingPrediction) -> void:
	if not prediction.in_bounds:
		return_home()
		return
	var target := prediction.target_position + Vector3(-0.8, 0.0, randf_range(-0.45, 0.45))
	movement_target = _clamp_to_bounds(target)
	reaction_remaining = reaction_base + randf_range(0.0, reaction_jitter)


func can_hit_shuttle(shuttle_position: Vector3) -> bool:
	if frozen or recovery_remaining > 0.0 or reaction_remaining > 0.0:
		return false
	if shuttle_position.y < hit_height_range.x or shuttle_position.y > hit_height_range.y:
		return false
	return hit_origin.global_position.distance_to(shuttle_position) <= hit_reach


func poll_swing_request(shuttle_state: ShuttleState, player_position: Vector3) -> int:
	if not ai_enabled:
		return -1
	if not can_hit_shuttle(shuttle_state.position):
		return -1
	recovery_remaining = 0.2
	return _choose_shot_type(shuttle_state.position, player_position)


func get_hit_origin() -> Vector3:
	return hit_origin.global_position


func _choose_shot_type(shuttle_position: Vector3, player_position: Vector3) -> int:
	if shuttle_position.y > 2.0 and randf() < 0.28:
		return MatchState.ShotType.SMASH
	if absf(player_position.z - global_position.z) > 1.0 or randf() < 0.24:
		return MatchState.ShotType.LOB
	return MatchState.ShotType.FLAT


func _clamp_to_bounds(target: Vector3) -> Vector3:
	target.x = clampf(target.x, min_x, max_x)
	target.z = clampf(target.z, min_z, max_z)
	target.y = 0.0
	return target
