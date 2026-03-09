extends RefCounted


func run() -> Array[String]:
	var failures: Array[String] = []
	var quick_win := ScoreState.new()
	for _i in range(11):
		ScoreRules.award_point(quick_win, ScoreState.Side.PLAYER)
	if quick_win.match_winner != ScoreState.Side.PLAYER:
		failures.append("Player should win at 11-0.")
	var deuce := ScoreState.new()
	for _i in range(10):
		ScoreRules.award_point(deuce, ScoreState.Side.PLAYER)
		ScoreRules.award_point(deuce, ScoreState.Side.AI)
	ScoreRules.award_point(deuce, ScoreState.Side.PLAYER)
	if deuce.match_winner != ScoreState.NO_WINNER:
		failures.append("Match should continue at 11-10.")
	ScoreRules.award_point(deuce, ScoreState.Side.PLAYER)
	if deuce.match_winner != ScoreState.Side.PLAYER:
		failures.append("Player should win at 12-10 with a two-point lead.")
	var cap_game := ScoreState.new()
	for _i in range(14):
		ScoreRules.award_point(cap_game, ScoreState.Side.PLAYER)
		ScoreRules.award_point(cap_game, ScoreState.Side.AI)
	ScoreRules.award_point(cap_game, ScoreState.Side.AI)
	if cap_game.match_winner != ScoreState.Side.AI:
		failures.append("AI should win by cap at 15-14.")
	return failures
