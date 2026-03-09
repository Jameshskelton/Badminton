extends RefCounted
class_name MatchState

enum MatchPhase {
	MENU,
	SERVE,
	RALLY,
	POINT_OVER,
	MATCH_OVER,
	PAUSED,
}

enum ShotType {
	FLAT,
	LOB,
	SMASH,
}

var phase: int = MatchPhase.MENU
var previous_phase: int = MatchPhase.MENU
