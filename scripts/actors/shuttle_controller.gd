extends Node3D
class_name ShuttleController

signal ground_contact(position: Vector3, in_bounds: bool)
signal net_contact(position: Vector3)

@export var gravity := 18.0
@export var drag := 0.015
@export var ground_height := 0.18
@export var court_half_x := 8.5
@export var court_half_z := 3.5
@export var net_height := 1.45
@export var net_half_depth := 3.6

var simulation_active := false
var flight_time := 0.0
var state := ShuttleState.new()


func _ready() -> void:
	state.position = global_position


func _physics_process(delta: float) -> void:
	if not simulation_active:
		return
	var previous_position := global_position
	flight_time += delta
	state.velocity.y -= gravity * delta
	state.velocity *= max(0.0, 1.0 - drag * delta)
	global_position += state.velocity * delta
	state.position = global_position
	if _crossed_net(previous_position, global_position) and global_position.y <= net_height and absf(global_position.z) <= net_half_depth:
		simulation_active = false
		net_contact.emit(global_position)
		return
	if global_position.y <= ground_height:
		global_position.y = ground_height
		state.position = global_position
		simulation_active = false
		ground_contact.emit(global_position, _is_legal_landing(global_position))
		return
	if absf(global_position.x) > court_half_x + 2.0 or absf(global_position.z) > court_half_z + 2.0 or flight_time >= 6.0:
		simulation_active = false
		var fail_position := global_position
		fail_position.y = ground_height
		ground_contact.emit(fail_position, false)


func configure_playfield(half_x: float, half_z: float, floor_height: float, net_top: float, net_depth: float) -> void:
	court_half_x = half_x
	court_half_z = half_z
	ground_height = floor_height
	net_height = net_top
	net_half_depth = net_depth


func reset_for_serve(position: Vector3, receiving_side: int, serving_side: int) -> void:
	global_position = position
	state.position = position
	state.velocity = Vector3.ZERO
	state.owner_side = receiving_side
	state.is_serve = true
	state.last_hit_by = serving_side
	flight_time = 0.0
	simulation_active = false


func launch(origin: Vector3, target: Vector3, shot_profile: ShotProfile, receiving_side: int, hitter_side: int, is_serve := false) -> void:
	global_position = origin
	state.position = origin
	state.velocity = _compute_launch_velocity(origin, target, shot_profile)
	state.owner_side = receiving_side
	state.last_hit_by = hitter_side
	state.is_serve = is_serve
	flight_time = 0.0
	simulation_active = true


func stop_motion() -> void:
	simulation_active = false
	state.velocity = Vector3.ZERO


func get_state_snapshot() -> ShuttleState:
	state.position = global_position
	return state.clone()


func _compute_launch_velocity(origin: Vector3, target: Vector3, shot_profile: ShotProfile) -> Vector3:
	var flat_delta := Vector3(target.x - origin.x, 0.0, target.z - origin.z)
	var distance := flat_delta.length()
	if distance <= 0.001:
		return Vector3.ZERO
	var theta := deg_to_rad(shot_profile.launch_angle)
	var cos_theta := cos(theta)
	var dy := target.y - origin.y
	var denominator := distance * tan(theta) - dy
	if denominator <= 0.05 or absf(cos_theta) <= 0.001:
		var fallback_velocity := flat_delta.normalized() * cos_theta * shot_profile.initial_speed
		fallback_velocity.y = sin(theta) * shot_profile.initial_speed
		return fallback_velocity
	var speed_squared := gravity * distance * distance / (2.0 * cos_theta * cos_theta * denominator)
	var solved_speed := sqrt(max(0.01, speed_squared))
	var speed := clampf(solved_speed, shot_profile.initial_speed * 0.75, shot_profile.initial_speed * 1.35)
	var velocity := flat_delta.normalized() * cos_theta * speed
	velocity.y = sin(theta) * speed
	return velocity


func _crossed_net(previous_position: Vector3, current_position: Vector3) -> bool:
	return (previous_position.x < 0.0 and current_position.x >= 0.0) or (previous_position.x > 0.0 and current_position.x <= 0.0)


func _is_legal_landing(position: Vector3) -> bool:
	if absf(position.x) > court_half_x or absf(position.z) > court_half_z:
		return false
	if state.owner_side == ScoreState.Side.PLAYER:
		return position.x < 0.0
	return position.x > 0.0
