extends RefCounted
class_name LandingPrediction

var target_position := Vector3.ZERO
var time_to_land := 0.0
var in_bounds := false


func _init(position := Vector3.ZERO, duration := 0.0, legal := false) -> void:
	target_position = position
	time_to_land = duration
	in_bounds = legal
