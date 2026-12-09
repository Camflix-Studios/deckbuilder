extends RefCounted
class_name TestHandEvaluator

## Minimal xUnit-style test collection, run headless by tests/run_tests.gd.

static func get_tests() -> Array:
	return [
		["pair", test_pair],
		["two_pair", test_two_pair],
		["full_house", test_full_house],
		["flush", test_flush],
		["straight_ace_high", test_straight_ace_high],
		["straight_ace_low", test_straight_ace_low],
		["high_card", test_high_card],
		["empty_hand", test_empty_hand],
		["score_invariants", test_score_invariants],
	]

static func _card(rank: String, suit: String):
	return { "rank": rank, "suit": suit }

static func assert_eq(a, b, msg: String, failures: Array) -> void:
	if a != b:
		failures.append(str(msg) + ": expected " + str(b) + ", got " + str(a))

static func test_pair(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("5", "hearts"), _card("5", "spades"), _card("9", "clubs"), _card("K", "diamonds"), _card("3", "hearts")])
	assert_eq(r["type"], HandEvaluator.HandType.PAIR, "pair detected", failures)
	assert_eq(r["scoring_cards"].size(), 2, "pair scores 2 cards", failures)

static func test_two_pair(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("5", "hearts"), _card("5", "spades"), _card("9", "clubs"), _card("9", "diamonds")])
	assert_eq(r["type"], HandEvaluator.HandType.TWO_PAIR, "two pair detected", failures)

static func test_full_house(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("5", "hearts"), _card("5", "spades"), _card("5", "clubs"), _card("9", "diamonds"), _card("9", "hearts")])
	assert_eq(r["type"], HandEvaluator.HandType.FULL_HOUSE, "full house detected", failures)

static func test_flush(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("2", "hearts"), _card("6", "hearts"), _card("9", "hearts"), _card("J", "hearts"), _card("K", "hearts")])
	assert_eq(r["type"], HandEvaluator.HandType.FLUSH, "flush detected", failures)

static func test_straight_ace_high(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("10", "hearts"), _card("J", "spades"), _card("Q", "clubs"), _card("K", "diamonds"), _card("A", "hearts")])
	assert_eq(r["type"], HandEvaluator.HandType.STRAIGHT, "ace-high straight detected", failures)

static func test_straight_ace_low(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("A", "hearts"), _card("2", "spades"), _card("3", "clubs"), _card("4", "diamonds"), _card("5", "hearts")])
	assert_eq(r["type"], HandEvaluator.HandType.STRAIGHT, "ace-low straight detected", failures)

static func test_high_card(failures: Array) -> void:
	var r := HandEvaluator.evaluate([_card("2", "hearts"), _card("7", "spades"), _card("9", "clubs"), _card("J", "diamonds"), _card("K", "hearts")])
	assert_eq(r["type"], HandEvaluator.HandType.HIGH_CARD, "high card detected", failures)

static func test_empty_hand(failures: Array) -> void:
	var r := HandEvaluator.evaluate([])
	assert_eq(r.is_empty(), true, "empty hand returns empty", failures)

static func test_score_invariants(failures: Array) -> void:
	# total == chips * mult for a simple scored hand with no modifiers.
	var state = load("res://tests/mock_run_state.gd").new(42)
	var r := ScoringEngine.score_hand([_card("5", "hearts"), _card("5", "spades")], [], state)
	assert_eq(r["total"], r["chips"] * r["mult"], "total == chips * mult", failures)
	assert_eq(r["chips"] >= 10, true, "pair base chips >= 10", failures)
	# Determinism: same seed, same result.
	var state2 = load("res://tests/mock_run_state.gd").new(42)
	var r2 := ScoringEngine.score_hand([_card("5", "hearts"), _card("5", "spades")], [], state2)
	assert_eq(r["total"], r2["total"], "deterministic with same seed", failures)
