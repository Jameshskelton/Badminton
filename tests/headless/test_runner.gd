extends SceneTree

const TEST_CASES := [
	"res://tests/headless/test_cases/test_score_rules.gd",
	"res://tests/headless/test_cases/test_shot_profiles.gd",
	"res://tests/headless/test_cases/test_landing_predictor.gd",
]


func _init() -> void:
	var failures: Array[String] = []
	for path in TEST_CASES:
		var script := load(path)
		var test_case = script.new()
		failures.append_array(test_case.run())
	if failures.is_empty():
		print("All headless smoke tests passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
