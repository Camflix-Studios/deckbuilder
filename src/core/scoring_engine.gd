extends RefCounted
class_name ScoringEngine

## Pure scoring engine: score_hand(cards, modifiers, state) -> ScoreResult.
## See docs/scoring-engine.md for the spec and phase order.

const HandEvaluatorScript = preload("res://src/core/hand_evaluator.gd")

static func score_hand(cards: Array, modifiers: Array, state) -> Dictionary:
	var log: Array = []
	var evaluated: Dictionary = HandEvaluatorScript.evaluate(cards)
	if evaluated.is_empty():
		return { "error": "no_cards", "event_log": log }

	var hand_type: int = evaluated["type"]
	var scoring_cards: Array = evaluated["scoring_cards"]
	var base: Array = HandEvaluatorScript.base_score(hand_type)
	var chips: int = base[0]
	var mult: int = base[1]
	log.append({ "phase": "base", "hand_type": hand_type, "chips": chips, "mult": mult })

	var ctx := {
		"hand_type": hand_type,
		"scoring_cards": scoring_cards,
		"rng": state.rng,
		"run": state,
	}

	# Phase 1: on_hand_type_detected hooks.
	for m in modifiers:
		var pre = m.call("on_hand_type_detected", hand_type, ctx)
		if pre != null:
			var pr := _apply_effect(pre, chips, mult, log)
			chips = pr["chips"]
			mult = pr["mult"]

	# Phase 2: per-card scoring + independent modifier triggers (card order).
	var card_chips := 0
	for c in scoring_cards:
		card_chips += c.chip_value()
		for m in modifiers:
			var eff = m.call("on_card_scored", c, ctx)
			if eff != null:
				var r := _apply_effect(eff, chips + card_chips, mult, log)
				card_chips += r.get("card_chips_delta", 0)
	chips += card_chips
	log.append({ "phase": "cards", "chips": chips, "mult": mult })

	# Phase 3: held modifiers once per hand, in slot order.
	for m in modifiers:
		var eff = m.call("on_hand_scored", ctx)
		if eff != null:
			var r := _apply_effect(eff, chips, mult, log)
			chips = r["chips"]
			mult = r["mult"]

	log.append({ "phase": "total", "chips": chips, "mult": mult, "total": chips * mult })
	return {
		"hand_type": hand_type,
		"chips": chips,
		"mult": mult,
		"total": chips * mult,
		"event_log": log,
	}

## Applies an effect Dictionary, returns updated { chips, mult, card_chips_delta }.
static func _apply_effect(eff, chips: int, mult: int, log: Array) -> Dictionary:
	if eff == null:
		return { "chips": chips, "mult": mult, "card_chips_delta": 0 }
	match String(eff.get("kind", "")):
		"ADD_CHIPS":
			chips += int(eff.get("amount", 0))
		"ADD_MULT":
			mult += int(eff.get("amount", 0))
		"MULT_MULT":
			mult *= int(eff.get("amount", 1))
		_:
			# ADD_MONEY / RETRIGGER are handled by RunState outside pure scoring.
			pass
	log.append({ "phase": "effect", "effect": eff, "chips": chips, "mult": mult })
	return { "chips": chips, "mult": mult, "card_chips_delta": int(eff.get("card_chips_delta", 0)) }
