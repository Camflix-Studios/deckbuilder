extends RefCounted
class_name HandEvaluator

## Pure hand evaluation for the MVP hand types.
## No engine calls, no randomness: fully deterministic and unit-testable.

enum HandType { HIGH_CARD, PAIR, TWO_PAIR, THREE_OF_A_KIND, STRAIGHT, FLUSH, FULL_HOUSE }

const BASE_SCORES := {
	HandType.HIGH_CARD: [5, 1],
	HandType.PAIR: [10, 2],
	HandType.TWO_PAIR: [20, 2],
	HandType.THREE_OF_A_KIND: [30, 3],
	HandType.STRAIGHT: [30, 4],
	HandType.FLUSH: [35, 4],
	HandType.FULL_HOUSE: [40, 4],
}

const RANK_VALUES := {
	"2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7, "8": 8, "9": 9,
	"10": 10, "J": 11, "Q": 12, "K": 13, "A": 14,
}

## cards: Array of Card-like objects with rank: String and suit: String.
## Returns { type: HandType, scoring_cards: Array } or {} if not evaluable.
static func evaluate(cards: Array) -> Dictionary:
	if cards.is_empty():
		return {}
	var values: Array = []
	for c in cards:
		values.append(RANK_VALUES.get(String(c.rank), 0))
		if values.back() == 0:
			return {}
	var suits: Array = []
	for c in cards:
		suits.append(String(c.suit))

	var counts := {}
	for v in values:
		counts[v] = counts.get(v, 0) + 1

	var is_flush := suits.size() >= 5 and suits.all(func(s): return s == suits[0])
	var is_straight := false
	if values.size() >= 5:
		var unique := values.duplicate()
		unique.sort()
		var run: Array = []
		for v in unique:
			if not run.is_empty() and v == run.back() + 1:
				run.append(v)
			elif not run.is_empty() and v == run.back():
				continue
			else:
				if run.size() >= 5:
					break
				run = [v]
		if run.size() >= 5:
			is_straight = true
		# Ace-low: treat A (14) as 1 in an A-2-3-4-5 run.
		if not is_straight:
			var lows := values.duplicate()
			for i in lows.size():
				if lows[i] == 14:
					lows[i] = 1
			lows.sort()
			var lrun: Array = []
			for v in lows:
				if not lrun.is_empty() and v == lrun.back() + 1:
					lrun.append(v)
				elif not lrun.is_empty() and v == lrun.back():
					continue
				else:
					if lrun.size() >= 5:
						break
					lrun = [v]
			if lrun.size() >= 5:
				is_straight = true

	var counts_sorted: Array = counts.values()
	counts_sorted.sort()
	counts_sorted.reverse()

	if counts_sorted.size() >= 3 and counts_sorted[0] == 3 and counts_sorted[1] == 2:
		return { "type": HandType.FULL_HOUSE, "scoring_cards": _cards_of_counts(cards, counts, [3, 2]) }
	if is_flush:
		return { "type": HandType.FLUSH, "scoring_cards": cards }
	if is_straight:
		return { "type": HandType.STRAIGHT, "scoring_cards": cards }
	if not counts_sorted.is_empty() and counts_sorted[0] == 3:
		return { "type": HandType.THREE_OF_A_KIND, "scoring_cards": _cards_of_count(cards, counts, 3) }
	if counts_sorted.size() >= 2 and counts_sorted[0] == 2 and counts_sorted[1] == 2:
		return { "type": HandType.TWO_PAIR, "scoring_cards": _cards_of_count(cards, counts, 2) }
	if not counts_sorted.is_empty() and counts_sorted[0] == 2:
		return { "type": HandType.PAIR, "scoring_cards": _cards_of_count(cards, counts, 2) }
	return { "type": HandType.HIGH_CARD, "scoring_cards": [cards[_highest(values)]] }

static func base_score(hand_type: int) -> Array:
	return BASE_SCORES.get(hand_type, [0, 0])

static func _cards_of_count(cards: Array, counts: Dictionary, n: int) -> Array:
	var out: Array = []
	for c in cards:
		if counts.get(RANK_VALUES.get(String(c.rank)), 0) == n:
			out.append(c)
	return out

static func _cards_of_counts(cards: Array, counts: Dictionary, ns: Array) -> Array:
	var out: Array = []
	for n in ns:
		out.append_array(_cards_of_count(cards, counts, n))
	return out

static func _highest(values: Array) -> int:
	var best := 0
	for i in values.size():
		if values[i] > values[best]:
			best = i
	return best
