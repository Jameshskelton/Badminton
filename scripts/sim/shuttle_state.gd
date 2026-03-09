extends RefCounted
class_name ShuttleState

var position := Vector3.ZERO
var velocity := Vector3.ZERO
var owner_side: int = ScoreState.Side.PLAYER
var is_serve := false
var last_hit_by: int = ScoreState.Side.PLAYER


func clone() -> ShuttleState:
	var copy := ShuttleState.new()
	copy.position = position
	copy.velocity = velocity
	copy.owner_side = owner_side
	copy.is_serve = is_serve
	copy.last_hit_by = last_hit_by
	return copy
