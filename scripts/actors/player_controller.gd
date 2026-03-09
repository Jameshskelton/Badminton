extends CharacterBody3D
class_name PlayerController

signal swing_requested(shot_type: int)

@export var max_speed := 7.0
@export var acceleration := 18.0
@export var hit_reach := 1.7
@export var hit_height_range := Vector2(0.35, 4.4)

@onready var hit_origin: Marker3D = $HitOrigin

var controls_enabled := true
var frozen := false
var recovery_remaining := 0.0
var min_x := -8.0
var max_x := -0.8
var min_z := -3.2
var max_z := 3.2


func _ready() -> void:
	InputConfig.ensure_actions()


func _physics_process(delta: float) -> void:
	if frozen:
		return
	if recovery_remaining > 0.0:
		recovery_remaining = max(0.0, recovery_remaining - delta)
	var input_vector := Vector3.ZERO
	if controls_enabled:
		input_vector.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		input_vector.z = Input.get_action_strength("move_in") - Input.get_action_strength("move_out")
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	var desired_velocity := input_vector * max_speed
	velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)
	velocity.y = 0.0
	move_and_slide()
	global_position.x = clampf(global_position.x, min_x, max_x)
	global_position.z = clampf(global_position.z, min_z, max_z)
	global_position.y = 0.0
	if controls_enabled and recovery_remaining <= 0.0 and Input.is_action_just_pressed("swing"):
		swing_requested.emit(_pick_shot_type())


func set_bounds(min_x: float, max_x: float, min_z: float, max_z: float) -> void:
	self.min_x = min_x
	self.max_x = max_x
	self.min_z = min_z
	self.max_z = max_z


func set_controls_enabled(value: bool) -> void:
	controls_enabled = value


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
	frozen = false


func can_hit_shuttle(shuttle_position: Vector3) -> bool:
	if frozen or recovery_remaining > 0.0:
		return false
	if shuttle_position.y < hit_height_range.x or shuttle_position.y > hit_height_range.y:
		return false
	return hit_origin.global_position.distance_to(shuttle_position) <= hit_reach


func get_hit_origin() -> Vector3:
	return hit_origin.global_position


func _pick_shot_type() -> int:
	if Input.is_action_pressed("lob_modifier"):
		return MatchState.ShotType.LOB
	if velocity.x > max_speed * 0.2:
		return MatchState.ShotType.SMASH
	return MatchState.ShotType.FLAT
