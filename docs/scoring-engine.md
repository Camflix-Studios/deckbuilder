# Core design: scoring engine

The scoring engine is pure logic with no engine dependencies. It must be deterministic and unit-tested.

## API

    score_hand(cards: Array[Card], modifiers: Array[Modifier], state: RunState) -> ScoreResult

ScoreResult:

- hand_type: HandType
- base_chips / base_mult
- chips: after card + modifier chip effects
- mult: after card + modifier mult effects
- total = chips * mult
- event_log: ordered list of applied effects, for UI animation + debugging

## Hand types (MVP)

| Type | Base chips | Base mult |
| --- | --- | --- |
| High Card | 5 | 1 |
| Pair | 10 | 2 |
| Two Pair | 20 | 2 |
| Three of a Kind | 30 | 3 |
| Straight | 30 | 4 |
| Flush | 35 | 4 |
| Full House | 40 | 4 |

Straight/flush rules: 5-card. Aces high or low. No wrap straights.

## Scoring phases (in order, each writes to event_log)

1. **Evaluate** hand type from played cards (pure function evaluate_hand(cards)).
2. **Base** score = hand type base chips + base mult.
3. **Card scoring**: each played card adds its chip value; enhancements apply here.
4. **Independent modifiers** (per-card triggers): applied for each scored card matching the condition.
5. **Held modifiers**: applied once per hand, in fixed order (slot order = deterministic tie-break).
6. **Totals**: chips * mult.

## Modifier hook points

A modifier is data (JSON in /src/data/modifiers.json) plus an optional effect script. Hooks:

- on_card_scored(card, ctx) -> Effect | null
- on_hand_scored(ctx) -> Effect | null
- on_hand_type_detected(hand_type, ctx) -> Effect | null
- on_reroll(shop_ctx)
- on_round_end(ctx)

Effect kinds (MVP): ADD_CHIPS, ADD_MULT, MULT_MULT, ADD_MONEY, RETRIGGER.

## Determinism

- All randomness goes through RunState.rng, a seeded RNG created from the run seed.
- Modifiers with random effects must draw from ctx.rng, never global randomness.
- Same seed + same player actions => identical run. This makes balance tests reproducible.

## Invariants (unit tests)

1. Hand evaluation is correct for all MVP hand types, including ace-low straights.
2. Modifier order is deterministic and matches slot order for held effects.
3. total == chips * mult always.
4. Empty/short hands never crash; minimum playable hand = 1 card.
5. event_log replays to the same totals when applied from scratch.
6. Economy: money floors at 0; interest = floor(money / 5), capped at 5 per round.
