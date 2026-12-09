extends RefCounted
class_name MockRunState

## Minimal RunState for headless unit tests.

var rng := RandomNumberGenerator.new()
var money := 4

func _init(seed_value: int) -> void:
	rng.seed = seed_value
