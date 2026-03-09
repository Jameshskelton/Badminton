extends RefCounted
class_name ShotProfile

var initial_speed := 12.0
var launch_angle := 38.0
var depth_bias := 0.0
var recovery_time := 0.32
var allowed_height_range := Vector2(0.4, 4.2)


func _init(
	speed := 12.0,
	angle := 38.0,
	depth := 0.0,
	recovery := 0.32,
	height_range := Vector2(0.4, 4.2)
) -> void:
	initial_speed = speed
	launch_angle = angle
	depth_bias = depth
	recovery_time = recovery
	allowed_height_range = height_range


static func for_shot_type(shot_type: int) -> ShotProfile:
	match shot_type:
		MatchState.ShotType.LOB:
			return ShotProfile.new(12.5, 58.0, 0.4, 0.45, Vector2(0.25, 4.8))
		MatchState.ShotType.SMASH:
			return ShotProfile.new(14.8, 22.0, 0.08, 0.5, Vector2(1.4, 5.2))
		_:
			return ShotProfile.new(13.2, 36.0, 0.18, 0.32, Vector2(0.35, 4.4))
