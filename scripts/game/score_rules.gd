extends RefCounted
class_name ScoreRules

const TARGET_POINTS := 11
const CAP_POINTS := 15


static func award_point(score_state: ScoreState, winner_side: int) -> bool:
	score_state.add_point(winner_side)
	if has_match_winner(score_state):
		score_state.match_winner = winner_side
		return true
	score_state.match_winner = ScoreState.NO_WINNER
	return false


static func has_match_winner(score_state: ScoreState) -> bool:
	var player_points := score_state.player_points
	var ai_points := score_state.ai_points
	if player_points >= CAP_POINTS or ai_points >= CAP_POINTS:
		return true
	if player_points >= TARGET_POINTS or ai_points >= TARGET_POINTS:
		return abs(player_points - ai_points) >= 2
	return false


static func get_winner(score_state: ScoreState) -> int:
	if not has_match_winner(score_state):
		return ScoreState.NO_WINNER
	return ScoreState.Side.PLAYER if score_state.player_points > score_state.ai_points else ScoreState.Side.AI


static func format_score(score_state: ScoreState) -> String:
	return "%d - %d" % [score_state.player_points, score_state.ai_points]


static func result_text(score_state: ScoreState) -> String:
	var winner := get_winner(score_state)
	if winner == ScoreState.Side.PLAYER:
		return "You win %s." % format_score(score_state)
	if winner == ScoreState.Side.AI:
		return "The opponent wins %s." % format_score(score_state)
	return "Match in progress at %s." % format_score(score_state)
