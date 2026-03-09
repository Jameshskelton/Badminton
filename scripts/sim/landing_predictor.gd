extends RefCounted
class_name LandingPredictor

const STEP := 1.0 / 60.0
const MAX_SIM_TIME := 6.0


static func predict(
	state: ShuttleState,
	gravity: float,
	drag: float,
	court_half_x: float,
	court_half_z: float,
	ground_height: float
) -> LandingPrediction:
	var simulated := state.clone()
	var elapsed := 0.0
	while elapsed < MAX_SIM_TIME:
		simulated.velocity.y -= gravity * STEP
		simulated.velocity *= max(0.0, 1.0 - drag * STEP)
		simulated.position += simulated.velocity * STEP
		elapsed += STEP
		if simulated.position.y <= ground_height:
			var landing := simulated.position
			landing.y = ground_height
			return LandingPrediction.new(
				landing,
				elapsed,
				_is_legal_landing(landing, simulated.owner_side, court_half_x, court_half_z)
			)
	return LandingPrediction.new(simulated.position, MAX_SIM_TIME, false)


static func _is_legal_landing(position: Vector3, owner_side: int, court_half_x: float, court_half_z: float) -> bool:
	if absf(position.x) > court_half_x or absf(position.z) > court_half_z:
		return false
	if owner_side == ScoreState.Side.PLAYER:
		return position.x < 0.0
	return position.x > 0.0
