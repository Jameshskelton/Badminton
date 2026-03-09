extends RefCounted


func run() -> Array[String]:
	var failures: Array[String] = []
	var flat := ShotProfile.for_shot_type(MatchState.ShotType.FLAT)
	var lob := ShotProfile.for_shot_type(MatchState.ShotType.LOB)
	var smash := ShotProfile.for_shot_type(MatchState.ShotType.SMASH)
	if not (lob.launch_angle > flat.launch_angle and flat.launch_angle > smash.launch_angle):
		failures.append("Shot launch angles should order lob > flat > smash.")
	if not (smash.initial_speed > flat.initial_speed and flat.initial_speed > lob.initial_speed - 0.1):
		failures.append("Shot speeds should make smash the fastest preset.")
	if smash.allowed_height_range.x <= flat.allowed_height_range.x:
		failures.append("Smash preset should require a higher shuttle contact point.")
	return failures
