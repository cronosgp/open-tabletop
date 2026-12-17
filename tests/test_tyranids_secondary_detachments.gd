extends SceneTree
## Focused checks for the eight remaining Tyranids secondary detachments.
const Rules = preload("res://scripts/edition_11/tyranids_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String) -> Dictionary:
	var state := {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:tyranids:" + slug,
		"owner": owner,
		"squad": squad,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"base_radius_inches": 1.0,
		"keywords": keywords,
		"movement": 6,
		"enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-rifle"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "objectives": []}

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Tyranids")
	check(supported.size() == 10, "All 10 Tyranids detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["unending-swarm", "assimilation-swarm", "vanguard-onslaught", "synaptic-nexus", "warrior-bioform-onslaught", "subterranean-assault", "ambush-predators", "talons-of-the-norn-queen"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "unending-swarm") == 4, "Unending Swarm has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "assimilation-swarm") == 4, "Assimilation Swarm has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "vanguard-onslaught") == 4, "Vanguard Onslaught has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "synaptic-nexus") == 4, "Synaptic Nexus has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "warrior-bioform-onslaught") == 2, "Warrior Bioform Onslaught has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "subterranean-assault") == 4, "Subterranean Assault has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "ambush-predators") == 2, "Ambush Predators has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "talons-of-the-norn-queen") == 2, "Talons of the Norn Queen has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "unending-swarm") == 6, "Unending Swarm has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "assimilation-swarm") == 6, "Assimilation Swarm has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "vanguard-onslaught") == 6, "Vanguard Onslaught has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "synaptic-nexus") == 6, "Synaptic Nexus has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "warrior-bioform-onslaught") == 3, "Warrior Bioform Onslaught has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "subterranean-assault") == 6, "Subterranean Assault has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "ambush-predators") == 3, "Ambush Predators has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "talons-of-the-norn-queen") == 3, "Talons of the Norn Queen has 3 Stratagems")

	# Unending Swarm: Insurmountable Odds.
	var state := _state("unending-swarm")
	_add(state, 1, 1, 1, "termagants", Vector2.ZERO, ["TYRANIDS", "ENDLESS MULTITUDE", "INFANTRY"], "relentless-hunger")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.endless_multitude_applies(state, 1), "Termagants are an Endless Multitude")
	state.squads[1]["model_destroyed_this_phase"] = true
	check(Rules.insurmountable_odds_applies(state, 1), "Insurmountable Odds triggers after a model is destroyed")
	check(is_equal_approx(Rules.move_bonus(state, 1), 2.0), "Relentless Hunger adds 2\" Move")
	var profile := {"range_inches": 12.0, "strength": 3, "ap": 0, "damage": 1, "keywords": {}}
	state.units[1]["enhancement_id"] = "piercing-talons"
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile["keywords"].get("crit-wound-ap", 0)) == 1, "Piercing Talons marks Critical Wound AP")

	# Assimilation Swarm: Feed the Swarm.
	state = _state("assimilation-swarm")
	_add(state, 1, 1, 1, "haruspex", Vector2.ZERO, ["TYRANIDS", "HARVESTER", "MONSTER"], "", 12)
	_add(state, 2, 2, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "ENDLESS MULTITUDE", "INFANTRY"], "", 1)
	state.units[2]["wounds"] = 0
	check(Rules.harvester_applies(state, 1), "Haruspex is a Harvester")
	var regen := Rules.regenerate(state, 1, 2, "models")
	check(bool(regen.get("ok", false)) and int(regen.get("models_returned", 0)) == 1, "Feed the Swarm returns a destroyed model")
	state.units[2]["wounds"] = 1
	state.units[1]["wounds"] = 6
	check(int(Rules.regenerate(state, 1, 1, "wounds").get("wounds_healed", 0)) > 0, "Feed the Swarm restores wounds")

	# Vanguard Onslaught: Questing Tendrils.
	state = _state("vanguard-onslaught")
	_add(state, 1, 1, 1, "termagants", Vector2.ZERO, ["TYRANIDS", "ENDLESS MULTITUDE", "INFANTRY"])
	_add(state, 2, 2, 1, "winged-tyranid-prime", Vector2(3, 0), ["TYRANIDS", "VANGUARD INVADER", "CHARACTER", "INFANTRY"], "chameleonic")
	check(Rules.questing_tendrils_applies(state, 1), "Questing Tendrils applies to Tyranids units")
	check(Rules.charge_after_fallback(state, 1), "Questing Tendrils allows a charge after Fall Back")
	check(Rules.charge_after_advance(state, 2), "Vanguard Invaders can charge after Advance")
	check(Rules.unit_has_stealth(state, 2), "Chameleonic grants Stealth")

	# Synaptic Nexus: Synaptic Imperatives.
	state = _state("synaptic-nexus")
	_add(state, 1, 1, 1, "termagants", Vector2.ZERO, ["TYRANIDS", "ENDLESS MULTITUDE", "INFANTRY"])
	_add(state, 2, 2, 1, "hive-tyrant", Vector2(3, 0), ["TYRANIDS", "SYNAPSE", "MONSTER", "CHARACTER"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_synaptic_imperative(state, 1, "synaptic-augmentation").get("ok", false)), "Synaptic Nexus selects an Imperative")
	check(Rules.synaptic_imperative_applies(state, 1, "synaptic-augmentation"), "Imperatives apply within Synapse Range")
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 5, "Synaptic Augmentation grants a 5+ invulnerable save")
	check(not Rules.select_synaptic_imperative(state, 1, "synaptic-augmentation").get("ok", false), "Each Imperative is selected once per battle")

	# Warrior Bioform Onslaught: Leader-beasts.
	state = _state("warrior-bioform-onslaught")
	_add(state, 1, 1, 1, "tyranid-warriors-with-ranged-bio-weapons", Vector2.ZERO, ["TYRANIDS", "TYRANID WARRIORS WITH RANGED BIO-WEAPONS", "SYNAPSE", "INFANTRY"])
	_add(state, 2, 2, 1, "winged-tyranid-prime", Vector2(3, 0), ["TYRANIDS", "WINGED TYRANID PRIME", "CHARACTER", "INFANTRY"])
	check(Rules.leader_beasts_applies(state, 1), "Leader-beasts applies to Tyrannid Warriors")
	check(Rules.tyranid_warriors_battleline(state, 1), "Tyrannid Warriors gain BATTLELINE")
	check(Rules.warrior_prime_applies(state, 2), "Winged Tyrannid Primes are covered by Leader-beasts")
	check(Rules.invulnerable_save_override(state, state.units[2], false) == 5, "Leader-beasts grants a 5+ invulnerable save to Primes")

	# Subterranean Assault: Surprise Assault.
	state = _state("subterranean-assault")
	_add(state, 1, 1, 1, "trygon", Vector2.ZERO, ["TYRANIDS", "TRYGON", "BURROWER", "MONSTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.burrower_applies(state, 1), "Trygons are Burrowers")
	var surprise_ctx := {}
	var surprise_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, surprise_ctx, {"keywords": {}})
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "none" and str(surprise_ctx.get("hit_reroll", "none")) == "ones" and surprise_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "subterranean-hit-reroll"), "Surprise Assault authoritative descriptor re-rolls Hit 1s once")
	Rules.place_tunnel_marker(state, 1, Vector2.ZERO)
	check(Rules.tunnel_marker_ingress_applies(state, 1, Vector2(3, 0)), "Tunnel Markers enable ingress within 9\"")

	# Ambush Predators: Mindhunger.
	state = _state("ambush-predators")
	_add(state, 1, 1, 1, "lictor", Vector2.ZERO, ["TYRANIDS", "LICTOR", "VANGUARD INVADER", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY", "CHARACTER"])
	check(Rules.mindhunger_applies(state, 1), "Lictors gain Mindhunger")
	var mindhunger_ctx := {}
	var mindhunger_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, mindhunger_ctx, {"keywords": {}})
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "none" and str(mindhunger_ctx.get("hit_reroll", "none")) == "ones" and mindhunger_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "ambush-hit-reroll"), "Mindhunger authoritative descriptor re-rolls Hit 1s against Characters once")

	# Talons of the Norn Queen: Higher Imperatives.
	state = _state("talons-of-the-norn-queen")
	_add(state, 1, 1, 1, "norn-assimilator", Vector2.ZERO, ["TYRANIDS", "NORN ASSIMILATOR", "SYNAPSE", "HARVESTER", "MONSTER"], "synaptoprescience")
	check(Rules.norn_applies(state, 1), "Norn units gain Higher Imperatives")
	check(bool(Rules.use_protean_purpose(state, 1).get("ok", false)), "Protean Purpose can be used once per battle")
	check(not Rules.use_protean_purpose(state, 1).get("ok", false), "Protean Purpose cannot be used twice by the same unit")
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 4, "Synaptoprescience grants a 4+ invulnerable save")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("chameleonic", "40kdc:11e:tyranids:winged-tyranid-prime", ["TYRANIDS", "VANGUARD INVADER", "CHARACTER"]), "Chameleonic is legal on a Vanguard Invader")
	check(not Rules.enhancement_allowed_for_unit("chameleonic", "40kdc:11e:tyranids:hive-tyrant", ["TYRANIDS", "CHARACTER", "SYNAPSE", "MONSTER"]), "Chameleonic is not legal on a non-Vanguard Invader")
	check(Rules.enhancement_allowed_for_unit("trygon-prime", "40kdc:11e:tyranids:trygon", ["TYRANIDS", "TRYGON", "MONSTER"]), "Trygon Prime is legal on a Trygon")
	check(Rules.enhancement_allowed_for_unit("synaptoprescience", "40kdc:11e:tyranids:norn-assimilator", ["TYRANIDS", "NORN ASSIMILATOR", "MONSTER"]), "Synaptoprescience is legal on a Norn Assimilator")
	check(Rules.enhancement_allowed_for_unit("destabilising-predation", "40kdc:11e:tyranids:norn-emissary", ["TYRANIDS", "NORN EMISSARY", "MONSTER"]), "Destabilising Predation is legal on a Norn Emissary")

	print("Tyranids secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
