extends RefCounted
class_name ScoreState

enum Side {
	PLAYER,
	AI,
}

const NO_WINNER := -1

var player_points := 0
var ai_points := 0
var server: int = Side.PLAYER
var match_winner := NO_WINNER


static func opponent(side: int) -> int:
	return Side.AI if side == Side.PLAYER else Side.PLAYER


func add_point(side: int) -> void:
	if side == Side.PLAYER:
		player_points += 1
	else:
		ai_points += 1
	server = side


func get_points(side: int) -> int:
	return player_points if side == Side.PLAYER else ai_points


func clone() -> ScoreState:
	var copy := ScoreState.new()
	copy.player_points = player_points
	copy.ai_points = ai_points
	copy.server = server
	copy.match_winner = match_winner
	return copy
