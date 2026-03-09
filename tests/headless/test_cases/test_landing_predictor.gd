extends RefCounted


func run() -> Array[String]:
	var failures: Array[String] = []
	var shuttle := ShuttleController.new()
	shuttle.configure_playfield(8.5, 3.5, 0.18, 1.45, 3.5)
	var origin := Vector3(-5.4, 1.1, 0.0)
	for shot_type in [MatchState.ShotType.FLAT, MatchState.ShotType.LOB, MatchState.ShotType.SMASH]:
		var profile := ShotProfile.for_shot_type(shot_type)
		shuttle.launch(origin, Vector3(5.0, 0.18, 0.6), profile, ScoreState.Side.AI, ScoreState.Side.PLAYER, false)
		var prediction := LandingPredictor.predict(shuttle.get_state_snapshot(), shuttle.gravity, shuttle.drag, 8.5, 3.5, 0.18)
		if not prediction.in_bounds:
			failures.append("Predicted landing should stay in bounds for shot type %d." % shot_type)
		if prediction.time_to_land <= 0.0:
			failures.append("Prediction time should be positive for shot type %d." % shot_type)
	return failures
