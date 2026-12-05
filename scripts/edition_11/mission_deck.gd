extends RefCounted
## Chapter Approved 2026-27 Tactical Secondary deck & arbitrary Fixed pair helpers.
## Zero edition_11 preloads so it sits at the base of the rules DAG.

const MODE_FIXED := "fixed"
const MODE_TACTICAL := "tactical"
const MAX_ACTIVE_TACTICAL := 2
const CUSTOM_PAIR_PREFIX := "custom:"

const ALL_SECONDARY_CARDS := [
	"a-grievous-blow",
	"a-tempting-target",
	"assassination",
	"behind-enemy-lines",
	"bring-it-down",
	"centre-ground",
	"defend-stronghold",
	"display-of-might",
	"engage-on-all-fronts",
	"forward-position",
	"no-prisoners",
	"outflank",
	"overwhelming-force",
	"secure-no-mans-land",
]

static func validate_fixed_cards(cards: Variant, valid_card_ids: Dictionary) -> String:
	if not cards is Array or cards.size() != 2:
		return "Fixed secondaries require exactly two distinct Secondary Mission cards."
	var first := str(cards[0])
	var second := str(cards[1])
	if not valid_card_ids.has(first) or not valid_card_ids.has(second):
		return "Choose supported Chapter Approved Secondary Mission cards."
	if first == second:
		return "Fixed Secondary Mission cards must be two distinct cards."
	return ""

static func canonical_pair_id(card_a: String, card_b: String, standard_pairs: Dictionary) -> String:
	var pair := [card_a, card_b]
	for pair_id: String in standard_pairs:
		var cards: Array = standard_pairs[pair_id].get("cards", [])
		if cards.size() == 2 and str(cards[0]) == pair[0] and str(cards[1]) == pair[1]:
			return pair_id
	return "%s%s+%s" % [CUSTOM_PAIR_PREFIX, card_a, card_b]

static func shuffled_cards(seed_value: int, valid_card_ids: Array) -> Array[String]:
	var pool: Array[String] = []
	for card_id: Variant in valid_card_ids:
		pool.append(str(card_id))
	pool.sort()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed_value)
	for idx in range(pool.size() - 1, 0, -1):
		var swap_idx := rng.randi_range(0, idx)
		var tmp := pool[idx]
		pool[idx] = pool[swap_idx]
		pool[swap_idx] = tmp
	return pool

static func init_tactical_decks(seed_value: int, valid_card_ids: Array) -> Dictionary:
	return {
		1: {
			"draw_pile": shuffled_cards(seed_value, valid_card_ids),
			"active": [],
			"discard_pile": [],
			"new_orders_used": false,
			"discarded_for_cp_turn": -1,
		},
		2: {
			"draw_pile": shuffled_cards(seed_value ^ 0x5A5A5A5A, valid_card_ids),
			"active": [],
			"discard_pile": [],
			"new_orders_used": false,
			"discarded_for_cp_turn": -1,
		},
	}

static func draw_up_to_two(deck: Dictionary, round_number: int, eligibility_checker: Callable) -> Dictionary:
	var drawn: Array[String] = []
	var redrawn: Array[String] = []
	var draw_pile: Array = deck.get("draw_pile", [])
	var active: Array = deck.get("active", [])
	var discard_pile: Array = deck.get("discard_pile", [])
	var max_attempts := draw_pile.size() + 4
	var attempts := 0
	var skipped_this_draw: Array[String] = []
	while active.size() < MAX_ACTIVE_TACTICAL and not draw_pile.is_empty() and attempts < max_attempts:
		attempts += 1
		var candidate := str(draw_pile.pop_front())
		var eligible := true
		if eligibility_checker.is_valid():
			eligible = bool(eligibility_checker.call(candidate, round_number))
		if not eligible:
			redrawn.append(candidate)
			skipped_this_draw.append(candidate)
			continue
		active.append(candidate)
		drawn.append(candidate)
	for skipped: String in skipped_this_draw:
		# Place ineligible / round-1-deferred cards back at bottom (or discard if no target exists).
		if skipped == "defend-stronghold" and round_number <= 1:
			draw_pile.append(skipped)
		else:
			discard_pile.append(skipped)
	deck["draw_pile"] = draw_pile
	deck["active"] = active
	deck["discard_pile"] = discard_pile
	return {"drawn": drawn, "redrawn": redrawn}

static func apply_new_orders(deck: Dictionary, card_id: String, round_number: int, eligibility_checker: Callable) -> Dictionary:
	if bool(deck.get("new_orders_used", false)):
		return {"error": "New Orders can only be used once per battle."}
	var active: Array = deck.get("active", [])
	var idx := active.find(card_id)
	if idx < 0:
		return {"error": "Select an active Tactical Secondary card to replace."}
	var draw_pile: Array = deck.get("draw_pile", [])
	if draw_pile.is_empty():
		return {"error": "No cards remain in the Tactical Secondary deck."}
	active.remove_at(idx)
	var discard_pile: Array = deck.get("discard_pile", [])
	discard_pile.append(card_id)
	deck["active"] = active
	deck["discard_pile"] = discard_pile
	deck["new_orders_used"] = true
	var res := draw_up_to_two(deck, round_number, eligibility_checker)
	return {"error": "", "discarded": card_id, "drawn": res.drawn, "redrawn": res.redrawn}

static func discard_active_card(deck: Dictionary, card_id: String) -> bool:
	var active: Array = deck.get("active", [])
	var idx := active.find(card_id)
	if idx < 0:
		return false
	active.remove_at(idx)
	var discard_pile: Array = deck.get("discard_pile", [])
	discard_pile.append(card_id)
	deck["active"] = active
	deck["discard_pile"] = discard_pile
	return true

static func public_decks(decks: Variant) -> Dictionary:
	if not decks is Dictionary:
		return {}
	var sanitized: Dictionary = {}
	for raw_owner: Variant in decks:
		var entry: Variant = decks[raw_owner]
		if not entry is Dictionary:
			continue
		var pile: Array = entry.get("draw_pile", [])
		sanitized[raw_owner] = {
			"draw_pile": [],
			"draw_pile_count": pile.size(),
			"active": entry.get("active", []).duplicate(),
			"discard_pile": entry.get("discard_pile", []).duplicate(),
			"new_orders_used": bool(entry.get("new_orders_used", false)),
			"discarded_for_cp_turn": int(entry.get("discarded_for_cp_turn", -1)),
		}
	return sanitized
