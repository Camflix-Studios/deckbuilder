extends SceneTree

## Headless test runner: godot --headless -s tests/run_tests.gd
## Exits non-zero on failure so CI fails correctly.

const SUITES := [
	"res://tests/test_hand_evaluator.gd",
]

func _init() -> void:
	var total := 0
	var failed := 0
	for suite_path in SUITES:
		var suite = load(suite_path)
		for test in suite.get_tests():
			total += 1
			var failures: Array = []
			test[1].call(failures)
			if failures.is_empty():
				print("PASS  " + str(test[0]))
			else:
				failed += 1
				print("FAIL  " + str(test[0]))
				for f in failures:
					print("      " + str(f))
	print("---")
	print(str(total - failed) + "/" + str(total) + " passed")
	quit(1 if failed > 0 else 0)
