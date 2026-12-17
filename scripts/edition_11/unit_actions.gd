extends RefCounted
const UnitActionDispatch = preload("res://scripts/edition_11/unit_action_dispatch.gd")
const DetachmentStratagems = preload("res://scripts/edition_11/detachment_stratagems.gd")
const StormlanceEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const CoreReactions = preload("res://scripts/edition_11/core_reactions.gd")
const CorvusBlackstar = preload("res://scripts/edition_11/corvus_blackstar.gd")
const CanoptekWraiths = preload("res://scripts/edition_11/canoptek_wraiths.gd")
const GhostArk = preload("res://scripts/edition_11/ghost_ark.gd")
const NightScythe = preload("res://scripts/edition_11/night_scythe.gd")
const SilentKing = preload("res://scripts/edition_11/silent_king.gd")
const RosterValidation = preload("res://scripts/edition_11/roster_validation.gd")
const RollWindows = preload("res://scripts/edition_11/attack_roll_window.gd")
const DamageAllocation = preload("res://scripts/edition_11/damage_allocation.gd")
const Hazard = preload("res://scripts/edition_11/hazardous.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const TemplarVows = preload("res://scripts/edition_11/templar_vows.gd")
const FightQueue = preload("res://scripts/edition_11/fight_queue.gd")
const Bladeguard = preload("res://scripts/edition_11/bladeguard.gd")
const Healing = preload("res://scripts/edition_11/unit_healing.gd")
const Supports = preload("res://scripts/edition_11/support_attachments.gd")
const A = preload("res://scripts/edition_11/unit_abilities.gd")
const MarineLeaderLinks = preload("res://scripts/edition_11/marine_leader_links.gd")
const G = preload("res://scripts/edition_11/contact_movement.gd")
const R = preload("res://scripts/edition_11/reanimation_protocols.gd")
const D = preload("res://scripts/edition_11/deployment.gd")
const T = preload("res://scripts/edition_11/terrain.gd")
const Equipment = preload("res://scripts/edition_11/equipment.gd")
const Groups = preload("res://scripts/edition_11/defender_groups.gd")
const MarineProfiles = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const NecronProfiles = preload("res://scripts/edition_11/current_reference_necron_profiles.gd")
const NecronVehicleLoadouts = preload("res://scripts/edition_11/necron_vehicle_loadouts.gd")
const DamoclesUplink = preload("res://scripts/edition_11/gauntlet_damocles_uplink.gd")
const Actions = preload("res://scripts/edition_11/actions.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const Hammer = preload("res://scripts/edition_11/hammer_of_wrath.gd")
const PhobosLibrarian = preload("res://scripts/edition_11/phobos_librarian.gd")
const NjalStormcaller = preload("res://scripts/edition_11/njal_stormcaller.gd")
const UlrikTheSlayer = preload("res://scripts/edition_11/ulrik_the_slayer.gd")
const Ezekiel = preload("res://scripts/edition_11/ezekiel.gd")
const ScoutMoves = preload("res://scripts/edition_11/scout_moves.gd")
const Incursors = preload("res://scripts/edition_11/incursors.gd")
const Reivers = preload("res://scripts/edition_11/reivers.gd")
const Asmodai = preload("res://scripts/edition_11/asmodai.gd")
const CommanderDante = preload("res://scripts/edition_11/commander_dante.gd")
const Sanguinor = preload("res://scripts/edition_11/sanguinor.gd")
const Mephiston = preload("res://scripts/edition_11/mephiston.gd")
const DeadlyDemise = preload("res://scripts/edition_11/deadly_demise.gd")
const NightbringerDrainLife = preload("res://scripts/edition_11/nightbringer_drain_life.gd")
const VoidDragonMatterAbsorption = preload("res://scripts/edition_11/void_dragon_matter_absorption.gd")
const LordOfTheStorm = preload("res://scripts/edition_11/lord_of_the_storm.gd")
const NecronDoomScythe = preload("res://scripts/edition_11/necron_doom_scythe.gd")
const CombiLieutenant = preload("res://scripts/edition_11/combi_lieutenant.gd")
const Techmarine = preload("res://scripts/edition_11/techmarine.gd")
const TargetAuguryWeb = preload("res://scripts/edition_11/target_augury_web.gd")
const MasterMachineWar = preload("res://scripts/edition_11/master_machine_war.gd")
const AdeptOfTheOmnissiah = preload("res://scripts/edition_11/adept_of_the_omnissiah.gd")
const TacticalFluidity = preload("res://scripts/edition_11/tactical_fluidity.gd")
const PurgationRun = preload("res://scripts/edition_11/purgation_run.gd")
const PhobosShadowMasters = preload("res://scripts/edition_11/phobos_shadow_masters.gd")
const PhobosExecuteRedeploy = preload("res://scripts/edition_11/phobos_execute_redeploy.gd")
const CatoSicarius = preload("res://scripts/edition_11/cato_sicarius.gd")
const FenrisianWolves = preload("res://scripts/edition_11/fenrisian_wolves.gd")
const SwordBrethren = preload("res://scripts/edition_11/sword_brethren.gd")
const VictrixHonourGuard = preload("res://scripts/edition_11/victrix_honour_guard.gd")
const WatchCaptainArtemis = preload("res://scripts/edition_11/watch_captain_artemis.gd")
const WulfenStormShields = preload("res://scripts/edition_11/wulfen_storm_shields.gd")
const NecronTriarchStalker = preload("res://scripts/edition_11/necron_triarch_stalker.gd")
const NecronOphydian = preload("res://scripts/edition_11/necron_ophydian_destroyers.gd")
const HeresyRetribution = preload("res://scripts/edition_11/heresy_retribution.gd")
const CrusaderSurge = preload("res://scripts/edition_11/crusader_surge.gd")
const DeathCompanyDreadnought = preload("res://scripts/edition_11/death_company_dreadnought.gd")
const WhirlwindPunishingBombardment = preload("res://scripts/edition_11/whirlwind_punishing_bombardment.gd")
const RazorbackFireSupport = preload("res://scripts/edition_11/razorback_fire_support.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const PendingDecision = preload("res://scripts/edition_11/pending_decision.gd")
const TransportRules = preload("res://scripts/edition_11/transport_rules.gd")
const CommandBattleShock = preload("res://scripts/edition_11/command_battle_shock.gd")
const ResolutionFrames = preload("res://scripts/edition_11/resolution_frame.gd")
const AircraftRules = preload("res://scripts/edition_11/aircraft_rules.gd")
const StasisBomb = preload("res://scripts/edition_11/stasis_bomb.gd")
const HighMarshalHelbrecht = preload("res://scripts/edition_11/high_marshal_helbrecht.gd")
const Scarabs = preload("res://scripts/edition_11/canoptek_scarab_swarms.gd")
const ChaplainGrimaldus = preload("res://scripts/edition_11/chaplain_grimaldus.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const CrusadeAncient = preload("res://scripts/edition_11/crusade_ancient.gd")
const BloodAngelsCharacters = preload("res://scripts/edition_11/blood_angels_characters.gd")
const Execrator = preload("res://scripts/edition_11/execrator.gd")
const Hyperspace = preload("res://scripts/edition_11/hyperspace_hunters.gd")
const Hexmark = preload("res://scripts/edition_11/hexmark_destroyer.gd")
const CanoptekMacrocytes = preload("res://scripts/edition_11/canoptek_macrocytes.gd")
const CanoptekSpyders = preload("res://scripts/edition_11/canoptek_spyders.gd")
const CanoptekTombCrawlers = preload("res://scripts/edition_11/canoptek_tomb_crawlers.gd")
const NecronCryptothralls = preload("res://scripts/edition_11/necron_cryptothralls.gd")
const NecronObelisk = preload("res://scripts/edition_11/necron_obelisk.gd")
const Geomancer = preload("res://scripts/edition_11/geomancer.gd")
const NekrosorAmmentar = preload("res://scripts/edition_11/nekrosor_ammentar.gd")
const TrazynTheInfinite = preload("res://scripts/edition_11/trazyn_the_infinite.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")

static func open_death_visions(state: Dictionary, attacker: int) -> bool:
	return BloodAngelsCharacters.after_fight(state, attacker)

static func open_systematic_vigour(state: Dictionary, attacker: int) -> bool:
	return NecronCryptothralls.after_attacker_fight(state, attacker)

static func finish_systematic_vigour(state: Dictionary, squad: int) -> void:
	NecronCryptothralls.finish_active_fight(state, squad)

static func resolve_gravitic_pulse_after_move(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	return NecronObelisk.after_move(state, squad, roller)

static func window_state_error(state: Dictionary) -> String:
	var kind := str(UnitActionDispatch.pending(state).get("kind", ""))
	if kind == NightbringerDrainLife.MORTAL_WINDOW and state.get("pending_drain_life", {}).is_empty(): return "The active Drain Life mortal-wound continuation is missing."
	if kind == VoidDragonMatterAbsorption.MORTAL_WINDOW and state.get("pending_matter_absorption", {}).is_empty(): return "The active Matter Absorption mortal-wound continuation is missing."
	if kind == LordOfTheStorm.MORTAL_WINDOW and state.get("pending_lord_of_the_storm", {}).is_empty(): return "The active Lord of the Storm mortal-wound continuation is missing."
	if kind in [WhirlwindPunishingBombardment.TARGET_WINDOW, WhirlwindPunishingBombardment.REROLL_WINDOW]: return WhirlwindPunishingBombardment.window_error(state)
	if kind == RazorbackFireSupport.WINDOW: return RazorbackFireSupport.window_error(state)
	if kind == HeresyRetribution.WINDOW: return HeresyRetribution.window_error(state)
	if kind in [CrusaderSurge.WINDOW, CrusaderSurge.TARGET_WINDOW, CrusaderSurge.PLACEMENT]: return CrusaderSurge.window_error(state)
	if kind in [DeathCompanyDreadnought.WINDOW, DeathCompanyDreadnought.TARGET_WINDOW, DeathCompanyDreadnought.PLACEMENT]: return DeathCompanyDreadnought.window_error(state)
	return ""

## Exhaustive discriminator set for persisted UnitActions windows handled by this dispatcher.
## Keep unknown kinds out of the generic phase-window decline path.
static func eradicator_model_label(state: Dictionary, model: int) -> String:
	var bearer: Dictionary = state.units.get(model, {})
	if A.identity(bearer) != "eradicator-squad-with-melta-rifles": return "Eradicator"
	if bearer.get("sergeant", false): return "Eradicator Sergeant"
	var members: Array[int] = G.alive(state, int(bearer.get("squad", -1)))
	members.sort()
	var ordinal := 0
	for member: int in members:
		var unit: Dictionary = state.units[member]
		if A.identity(unit) != "eradicator-squad-with-melta-rifles" or unit.get("sergeant", false): continue
		ordinal += 1
		if member == model: return "Eradicator %d" % ordinal
	return "Eradicator"

static func actor(state: Dictionary) -> int:
	if UnitActionDispatch.setup_actor(state) > 0: return UnitActionDispatch.setup_actor(state)
	if state.get("phase", "") == "deployment" and D.current(state) >= 0:
		var deploying_owner := D.actor(state)
		if UnitActionDispatch.has_deployment_choice(state, deploying_owner): return deploying_owner
	if DetachmentStratagems.shooting_reaction_actor(state) > 0: return DetachmentStratagems.shooting_reaction_actor(state)
	var reanimation := R.pending(state)
	if bool(reanimation.get("current", {}).get("reroll_pending", false)): return int(reanimation.get("player", -1))
	if UnitActionDispatch.pending(state).get("kind", "") in [DeadlyDemise.WINDOW, DetachmentStratagems.VENGEFUL_ANIMUS_WINDOW] and not UnitActionDispatch.pending(state).get("owners", []).is_empty(): return int(UnitActionDispatch.pending(state).owners[0])
	if UnitActionDispatch.battle_actor(state) > 0: return UnitActionDispatch.battle_actor(state)
	if ScoutMoves.actor(state) > 0: return ScoutMoves.actor(state)
	if CommandBattleShock.actor(state) > 0: return CommandBattleShock.actor(state)
	var adamantine_pending := DetachmentStratagems.adamantine_pending(state)
	if not adamantine_pending.is_empty() and not adamantine_pending.get("current_result", {}).is_empty(): return int(adamantine_pending.get("decision_owner", -1))
	if not state.get("fearsome_assault", {}).is_empty():
		var fearsome: Dictionary = state.fearsome_assault
		if not fearsome.get("current_result", {}).is_empty(): return int(fearsome.get("decision_owner", -1))
		return int(fearsome.get("owner", -1))
	if Asmodai.actor(state) > 0: return Asmodai.actor(state)
	if CommanderDante.actor(state) > 0: return CommanderDante.actor(state)
	var window := UnitActionDispatch.pending(state)
	if not window.is_empty(): return int(window.owners[0])
	if Execrator.actor(state) > 0: return Execrator.actor(state)
	var undying_owner := DetachmentStratagems.undying_actor(state)
	if undying_owner > 0: return undying_owner
	var sacrifice_owner := DetachmentStratagems.sacrifice_actor(state)
	if sacrifice_owner > 0: return sacrifice_owner
	var vengeance_owner := DetachmentStratagems.darkflight_vengeance_actor(state)
	if vengeance_owner > 0: return vengeance_owner
	var skyborne_owner := DetachmentStratagems.darkflight_skyborne_actor(state)
	if skyborne_owner > 0: return skyborne_owner
	return DetachmentStratagems.gauntlet_combined_actor(state)

static func decision_actor(state: Dictionary) -> int:
	var phase_actor := phase_decision_actor(state)
	if phase_actor > 0: return phase_actor
	var owner := actor(state)
	if owner <= 0: return -1
	# For phase-less / reaction windows, actor(state) already identifies the owner
	# without building full option arrays. Only darkflight / generic fallback needs
	# confirmation when not in a known explicit window.
	if DetachmentStratagems.shooting_reaction_actor(state) == owner: return owner
	if bool(R.pending(state).get("current", {}).get("reroll_pending", false)): return owner
	if DetachmentStratagems.undying_actor(state) == owner: return owner
	if DetachmentStratagems.sacrifice_actor(state) == owner: return owner
	if not UnitActionDispatch.pending(state).is_empty(): return owner
	if not state.get("fearsome_assault", {}).is_empty(): return owner
	if Asmodai.actor(state) > 0 or CommanderDante.actor(state) > 0 or Execrator.actor(state) == owner: return owner
	if UnitActionDispatch.battle_actor(state) == owner or UnitActionDispatch.setup_actor(state) == owner: return owner
	if state.get("phase", "") == "deployment" and D.current(state) >= 0 and D.actor(state) == owner: return owner
	if DetachmentStratagems.darkflight_vengeance_actor(state) == owner or DetachmentStratagems.darkflight_skyborne_actor(state) == owner or DetachmentStratagems.gauntlet_combined_actor(state) == owner: return owner
	return -1


## Common decision envelope for the combined phase-start/end ability/reaction windows.
## Specialized action handlers remain authoritative and recompute choices on submit.
static func phase_decision_actor(state: Dictionary) -> int:
	# MatchActor validates pending containers before using this read-only shortcut.
	# Keep the same priority as pending_decision(), without building every legal
	# Overwatch/ability option just to read the owner of a phase window.
	var command_morale_decision := CommandBattleShock.pending_decision(state)
	if not command_morale_decision.is_empty(): return int(command_morale_decision.priority_player_id)
	var window := UnitActionDispatch.pending(state)
	if str(window.get("kind", "")) not in ["start", "end"] or not A.enabled(state): return -1
	var owners: Variant = window.get("owners", [])
	if not owners is Array or owners.is_empty() or not owners[0] is int or int(owners[0]) not in [1, 2]: return -1
	return int(owners[0])

## Cheap availability check for phase start/end windows without projecting options.
static func has_phase_decision(state: Dictionary) -> bool:
	var window := UnitActionDispatch.pending(state)
	var kind := str(window.get("kind", ""))
	if kind not in ["start", "end"] or not A.enabled(state): return false
	var owners_value: Variant = window.get("owners", [])
	if not owners_value is Array: return false
	var owners: Array = owners_value
	return not owners.is_empty()

static func phase_decision(state: Dictionary) -> Dictionary:
	var window := UnitActionDispatch.pending(state)
	var kind := str(window.get("kind", ""))
	if kind not in ["start", "end"] or not A.enabled(state): return {}
	var owners: Array = window.get("owners", [])
	if owners.is_empty(): return {}
	var owner := int(owners[0])
	var options := UnitActionDispatch.choices(state, owner)
	var pass_allowed := options.any(func(option: Dictionary) -> bool: return option.get("action", "") in ["pass", "detachment-movement-pass"])
	return PendingDecision.create(state, "unit-actions", "%s-phase:%s" % [kind, str(state.get("phase", ""))], owner, options, pass_allowed)

## Normalized projection of specialized unit-ability and preparation windows.
## Rule handlers still recompute their legal options when a command is submitted.
static func pending_decision(state: Dictionary) -> Dictionary:
	var command_morale_decision := CommandBattleShock.pending_decision(state)
	if not command_morale_decision.is_empty(): return command_morale_decision
	var phase_choice := phase_decision(state)
	if not phase_choice.is_empty(): return phase_choice
	var owner := actor(state)
	if owner <= 0: return {}
	var window := UnitActionDispatch.pending(state)
	var timing: String
	if DetachmentStratagems.shooting_reaction_actor(state) == owner:
		timing = "shooting:post-shot-reaction"
	elif bool(R.pending(state).get("current", {}).get("reroll_pending", false)):
		var reanimation_kind := str(R.pending(state).get("kind", ""))
		timing = "post-destruction:%s:reanimation-reroll" % str(state.get("phase", "")) if reanimation_kind == "undying" else "command-phase:reanimation-reroll"
	elif DetachmentStratagems.undying_actor(state) == owner:
		timing = "post-attack:%s:undying-legions" % str(state.get("phase", ""))
	elif DetachmentStratagems.sacrifice_actor(state) == owner:
		timing = "post-destruction:%s:in-sacrifice-victory" % str(state.get("phase", ""))
	elif not window.is_empty():
		var kind := str(window.get("kind", "pending-choice"))
		timing = "%s:%s" % [str(state.get("phase", "")), str(window.get("trigger", kind))]
	elif not state.get("fearsome_assault", {}).is_empty():
		timing = "fight:fearsome-assault"
	elif Asmodai.actor(state) > 0:
		timing = "fight:feared-interrogator"
	elif CommanderDante.actor(state) > 0:
		timing = "fight:death-mask-of-sanguinius"
	elif Execrator.actor(state) == owner:
		timing = "fight:condemnatory-annihilation-reroll"
	elif UnitActionDispatch.battle_actor(state) == owner:
		timing = "%s:battle-start-declarations" % str(state.get("phase", ""))
	elif UnitActionDispatch.setup_actor(state) == owner:
		timing = "%s:army-preparation" % str(state.get("phase", ""))
	elif state.get("phase", "") == "deployment" and D.current(state) >= 0 and D.actor(state) == owner:
		timing = "deployment:unit-choice"
	elif DetachmentStratagems.darkflight_vengeance_actor(state) == owner:
		timing = "post-attack:shooting:we-are-vengeance"
	elif DetachmentStratagems.darkflight_skyborne_actor(state) == owner:
		timing = "post-attack:shooting:skyborne-surveillance"
	elif DetachmentStratagems.gauntlet_combined_actor(state) == owner:
		timing = "shooting:combined-deployment"
	else:
		return {}
	var options := UnitActionDispatch.choices(state, owner)
	if options.is_empty(): return {}
	var pass_allowed := options.any(func(option: Dictionary) -> bool:
		var action := str(option.get("action", ""))
		return action == "pass" or action.ends_with("-pass") or str(option.get("value", "")) == "pass" or action == "tactics-cancel"
	)
	return PendingDecision.create(state, "unit-actions", timing, owner, options, pass_allowed)

static func _configure_baal_predator_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Baal Predator equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "baal-predator": return "Choose a living Baal Predator from your army."
	if bool(unit.get("baal_predator_loadout_locked", false)): return "This saved Baal Predator equipment is fixed for the match. Edit the saved army before starting another match."
	var profile := MarineProfiles.profile("baal-predator")
	if profile.is_empty(): return "The local Blood Angels Baal Predator profile is missing."
	var primary := str(unit.get("baal_predator_primary_cannon", "twin-assault-cannon"))
	var sponsons := str(unit.get("baal_predator_sponson_package", "none"))
	var storm_bolter := bool(unit.get("baal_predator_storm_bolter", false))
	var missile := bool(unit.get("baal_predator_hunter_killer_missile", false))
	match category:
		0:
			if value not in profile.options.primary_cannon: return "Choose a primary cannon listed on the Baal Predator datasheet."
			primary = value
		1:
			if value not in profile.options.sponson_package: return "Choose no sponsons, two Heavy Bolters or two Heavy Flamers."
			sponsons = value
		2:
			if value not in ["on", "off"]: return "Choose whether to add the Storm Bolter."
			storm_bolter = value == "on"
		3:
			if value not in ["on", "off"]: return "Choose whether to add the Hunter-killer Missile."
			missile = value == "on"
		_:
			return "Unsupported Baal Predator equipment category."
	var weapons := MarineProfiles.baal_predator_weapons(primary, sponsons, storm_bolter, missile)
	if weapons.is_empty(): return "That Baal Predator equipment combination is not present in the local datasheet profile."
	unit.baal_predator_primary_cannon = primary
	unit.baal_predator_sponson_package = sponsons
	unit.baal_predator_storm_bolter = storm_bolter
	unit.baal_predator_hunter_killer_missile = missile
	unit.ranged_weapons = weapons
	return ""

static func _configure_deathwatch_veteran_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if state.units.has(model) and bool(state.units[model].get("deathwatch_saved_model_loadout_locked", false)): return "Saved Deathwatch equipment is fixed for this match. Edit the saved army list to change it."
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Deathwatch equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "deathwatch-veterans":
		return "Choose a living Deathwatch Veterans model from your army."
	var is_sergeant := bool(unit.get("sergeant", false))
	var loadout := str(unit.get("deathwatch_veteran_loadout", "default"))
	var sergeant_ranged := str(unit.get("deathwatch_sergeant_ranged_loadout", "boltgun"))
	var sergeant_melee := str(unit.get("deathwatch_sergeant_melee_loadout", "power-weapon"))
	match action:
		"deathwatch-veteran-loadout":
			if is_sergeant or value not in MarineProfiles.profile("deathwatch-veterans").options.veteran_loadouts: return "Choose a Veteran loadout listed on the Deathwatch Veterans datasheet."
			if not UnitActionDispatch._deathwatch_veteran_loadout_valid(state, squad, model, value): return "That choice would exceed a per-five-model Deathwatch Veterans equipment limit."
			loadout = value
		"deathwatch-sergeant-ranged-loadout":
			if not is_sergeant or value not in ["boltgun", "combi-weapon"]: return "Only the Watch Sergeant can choose a Boltgun or Combi-weapon."
			sergeant_ranged = value
		"deathwatch-sergeant-melee-loadout":
			if not is_sergeant or value not in ["power-weapon", "xenophase-blade"]: return "Only the Watch Sergeant can choose a Power Weapon or Xenophase Blade."
			sergeant_melee = value
		_:
			return "Unsupported Deathwatch Veterans equipment choice."
	var weapons := MarineProfiles.deathwatch_veteran_weapons(is_sergeant, loadout, sergeant_ranged, sergeant_melee)
	if weapons.is_empty(): return "That Deathwatch Veterans equipment combination is not present in the local datasheet profile."
	unit.deathwatch_veteran_loadout = loadout
	unit.deathwatch_sergeant_ranged_loadout = sergeant_ranged
	unit.deathwatch_sergeant_melee_loadout = sergeant_melee
	unit.deathwatch_veteran_storm_shield = not is_sergeant and loadout in ["boltgun-storm-shield", "power-weapon-storm-shield"]
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_death_company_dreadnought_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Death Company Dreadnought equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "death-company-dreadnought": return "Choose a living Death Company Dreadnought from your army."
	if bool(unit.get("death_company_dreadnought_loadout_locked", false)): return "Edit saved equipment in the Army Workshop before starting another match."
	var multi_melta := bool(unit.get("death_company_twin_multi_melta", false))
	var blood_talons := bool(unit.get("death_company_blood_talons", false))
	match category:
		0:
			if value not in ["twin-heavy-bolter", "twin-multi-melta"]: return "Choose the Twin Heavy Bolter or Twin Multi-melta listed on the Death Company Dreadnought datasheet."
			multi_melta = value == "twin-multi-melta"
		1:
			if value not in ["blood-fists", "blood-talons"]: return "Choose Blood Fists with Bolt Rifles or Blood Talons from the datasheet."
			blood_talons = value == "blood-talons"
		_:
			return "Unsupported Death Company Dreadnought equipment category."
	var weapons := MarineProfiles.death_company_dreadnought_weapons(multi_melta, blood_talons)
	if weapons.is_empty(): return "That Death Company Dreadnought equipment combination is not present in the local datasheet profile."
	unit.death_company_twin_multi_melta = multi_melta
	unit.death_company_blood_talons = blood_talons
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_space_wolves_walker_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Space Wolves Dreadnought equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	var identity := A.identity(unit)
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or identity not in ["bjorn-the-fell-handed", "venerable-dreadnought", "wulfen-dreadnought"]: return "Choose a living Space Wolves Dreadnought from your army."
	if bool(unit.get("space_wolves_walker_loadout_locked", false)): return "Edit saved equipment in the Army Workshop before starting another match."
	var primary := str(unit.get("space_wolves_walker_primary", "assault-cannon"))
	var secondary := str(unit.get("space_wolves_walker_secondary", "storm-bolter"))
	var melee_package := str(unit.get("space_wolves_walker_melee_package", "combat-weapon" if identity == "venerable-dreadnought" else "fenrisian-great-axe"))
	match identity:
		"bjorn-the-fell-handed":
			if category != 0 or value not in ["assault-cannon", "helfrost-cannon", "multi-melta"]: return "Choose an Assault Cannon, Helfrost Cannon or Multi-melta for Bjorn."
			primary = value
		"venerable-dreadnought":
			match category:
				0:
					if value not in ["assault-cannon", "helfrost-cannon", "multi-melta"]: return "Choose an Assault Cannon, Helfrost Cannon or Multi-melta."
					primary = value
				1:
					if value not in ["storm-bolter", "heavy-flamer"]: return "Choose a Storm Bolter or Heavy Flamer."
					secondary = value
				2:
					if value not in ["combat-weapon", "fenrisian-great-axe-blizzard-shield"]: return "Choose the Combat Weapon or Fenrisian Great Axe with Blizzard Shield package."
					melee_package = value
				_:
					return "Unsupported Venerable Dreadnought equipment category."
		"wulfen-dreadnought":
			match category:
				1:
					if value not in ["storm-bolter", "heavy-flamer"]: return "Choose a Storm Bolter or Heavy Flamer."
					secondary = value
				2:
					if value not in ["fenrisian-great-axe", "blizzard-shield"]: return "Choose the Fenrisian Great Axe or Blizzard Shield."
					melee_package = value
				_:
					return "Unsupported Wulfen Dreadnought equipment category."
	var weapons := MarineProfiles.space_wolves_walker_weapons(identity, primary, secondary, melee_package)
	if weapons.is_empty(): return "That equipment combination is not listed on this Space Wolves Dreadnought datasheet."
	unit.space_wolves_walker_primary = primary
	unit.space_wolves_walker_secondary = secondary
	unit.space_wolves_walker_melee_package = melee_package
	unit.space_wolves_blizzard_shield = bool(weapons.blizzard_shield)
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_rapier_carrier_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Rapier Carrier equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "rapier-carrier": return "Choose a living Rapier Carrier from your army."
	if bool(unit.get("rapier_carrier_loadout_locked", false)): return "This saved Rapier Carrier equipment is fixed for the match. Edit the saved army before starting another match."
	if category != 0: return "The Rapier Carrier has one replaceable Quad Heavy Bolter slot."
	var weapons := MarineProfiles.rapier_carrier_weapons(value)
	if weapons.is_empty(): return "Choose the Quad Heavy Bolter, Graviton Cannon, Laser Destroyer or Quad Launcher listed on the Rapier Carrier datasheet."
	unit.rapier_carrier_primary = value
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_centurion_devastator_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Centurion Devastator equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "centurion-devastator-squad": return "Choose a living Centurion Devastator from your army."
	if bool(unit.get("centurion_loadout_locked", false)): return "This saved Centurion equipment is fixed for the match. Edit the saved army before starting another match."
	var bolters := str(unit.get("centurion_devastator_bolters", "centurion-bolters"))
	var support := str(unit.get("centurion_devastator_support", "grav-cannon"))
	if category == 0:
		if value not in ["centurion-bolters", "centurion-missile-launcher"]: return "Choose Centurion Bolters or their listed Centurion Missile Launcher replacement."
		bolters = value
	elif category == 1:
		if value not in ["grav-cannon", "twin-heavy-bolter", "twin-lascannon"]: return "Choose the Grav-cannon, Twin Heavy Bolter or Twin Lascannon listed for this model."
		support = value
	else:
		return "The Centurion Devastator has only two ranged replacement slots."
	var weapons := MarineProfiles.centurion_devastator_weapons(bolters, support)
	if weapons.is_empty(): return "That Centurion Devastator loadout is not listed on its datasheet."
	unit.centurion_devastator_bolters = bolters
	unit.centurion_devastator_support = support
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_centurion_assault_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Centurion Assault equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "centurion-assault-squad": return "Choose a living Centurion Assault model from your army."
	if bool(unit.get("centurion_loadout_locked", false)): return "This saved Centurion equipment is fixed for the match. Edit the saved army before starting another match."
	var assault_launcher := bool(unit.get("centurion_assault_launcher", false))
	var twin_meltagun := bool(unit.get("centurion_twin_meltagun", false))
	if category == 0:
		if value not in ["centurion-bolters", "centurion-assault-launcher"]: return "Choose Centurion Bolters or the listed Centurion Assault Launcher."
		assault_launcher = value == "centurion-assault-launcher"
	elif category == 1:
		if value not in ["twin-flamer", "twin-meltagun"]: return "Choose the Twin Flamer or its listed Twin Meltagun replacement."
		twin_meltagun = value == "twin-meltagun"
	else:
		return "The Centurion Assault has only two per-model ranged replacement options."
	var weapons := MarineProfiles.centurion_assault_weapons(assault_launcher, twin_meltagun)
	if weapons.is_empty(): return "That Centurion Assault loadout is not listed on its datasheet."
	unit.centurion_assault_launcher = assault_launcher
	unit.centurion_twin_meltagun = twin_meltagun
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	var keywords: Array = unit.get("keywords", []).duplicate()
	keywords.erase("EXPLOSIVES")
	if assault_launcher: keywords.append("EXPLOSIVES")
	unit.keywords = keywords
	return ""

static func _configure_vindicator_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Vindicator equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "vindicator": return "Choose a living Vindicator from your army."
	if unit.get("vindicator_loadout_locked", false): return "Edit saved equipment in the Army Workshop before starting another match."
	if value not in ["on", "off"]: return "Choose whether to add the source-listed optional weapon."
	var missile := bool(unit.get("vindicator_hunter_killer_missile", false))
	var storm_bolter := bool(unit.get("vindicator_storm_bolter", false))
	if category == 0: missile = value == "on"
	elif category == 1: storm_bolter = value == "on"
	else: return "Choose the Hunter-killer Missile or Storm Bolter option listed for the Vindicator."
	var weapons := MarineProfiles.vindicator_weapons(storm_bolter, missile)
	if weapons.is_empty(): return "The selected Vindicator package is not present in the local current datasheet."
	unit.vindicator_hunter_killer_missile = missile
	unit.vindicator_storm_bolter = storm_bolter
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_predator_annihilator_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Predator Annihilator equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "predator-annihilator": return "Choose a living Predator Annihilator from your army."
	if bool(unit.get("predator_annihilator_loadout_locked", false)): return "This saved Predator Annihilator equipment is fixed for the match. Edit the saved army before starting another match."
	if value not in ["on", "off"]: return "Choose whether the source-listed Predator Annihilator option is equipped."
	var heavy_bolters := bool(unit.get("predator_annihilator_heavy_bolters", false))
	var missile := bool(unit.get("predator_annihilator_hunter_killer_missile", false))
	var storm_bolter := bool(unit.get("predator_annihilator_storm_bolter", false))
	match category:
		0: heavy_bolters = value == "on"
		1: missile = value == "on"
		2: storm_bolter = value == "on"
		_: return "Choose a listed Predator Annihilator sponson or optional weapon."
	var weapons := MarineProfiles.predator_annihilator_weapons(heavy_bolters, missile, storm_bolter)
	if weapons.is_empty(): return "The selected Predator Annihilator loadout is not present in the local datasheet."
	unit.predator_annihilator_heavy_bolters = heavy_bolters
	unit.predator_annihilator_hunter_killer_missile = missile
	unit.predator_annihilator_storm_bolter = storm_bolter
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_predator_destructor_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Predator Destructor equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "predator-destructor": return "Choose a living Predator Destructor from your army."
	if bool(unit.get("predator_destructor_loadout_locked", false)): return "This saved Predator Destructor equipment is fixed for the match. Edit the saved army before starting another match."
	if value not in ["on", "off"]: return "Choose whether the source-listed Predator Destructor option is equipped."
	var heavy_bolters := bool(unit.get("predator_destructor_heavy_bolters", false))
	var missile := bool(unit.get("predator_destructor_hunter_killer_missile", false))
	var storm_bolter := bool(unit.get("predator_destructor_storm_bolter", false))
	match category:
		0: heavy_bolters = value == "on"
		1: missile = value == "on"
		2: storm_bolter = value == "on"
		_: return "Choose a listed Predator Destructor sponson or optional weapon."
	var weapons := MarineProfiles.predator_destructor_weapons(heavy_bolters, missile, storm_bolter)
	if weapons.is_empty(): return "The selected Predator Destructor loadout is not present in the local datasheet."
	unit.predator_destructor_heavy_bolters = heavy_bolters
	unit.predator_destructor_hunter_killer_missile = missile
	unit.predator_destructor_storm_bolter = storm_bolter
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_whirlwind_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Whirlwind equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "whirlwind": return "Choose a living Whirlwind from your army."
	if unit.get("whirlwind_loadout_locked", false): return "Edit saved equipment in the Army Workshop before starting another match."
	if value not in ["on", "off"]: return "Choose whether to add the source-listed optional weapon."
	var missile := bool(unit.get("whirlwind_hunter_killer_missile", false))
	var storm_bolter := bool(unit.get("whirlwind_storm_bolter", false))
	if category == 0: missile = value == "on"
	elif category == 1: storm_bolter = value == "on"
	else: return "Choose the Hunter-killer Missile or Storm Bolter option listed for the Whirlwind."
	var weapons := MarineProfiles.whirlwind_weapons(missile, storm_bolter)
	if weapons.is_empty(): return "The selected Whirlwind loadout is not present in the local Legends datasheet."
	unit.whirlwind_hunter_killer_missile = missile
	unit.whirlwind_storm_bolter = storm_bolter
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_hammerfall_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Hammerfall Bunker equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "hammerfall-bunker": return "Choose a living Hammerfall Bunker from your army."
	if unit.get("hammerfall_loadout_locked", false): return "Edit saved equipment in the Army Workshop before starting another match."
	if category != 0 or value not in ["heavy-bolter", "heavy-flamer"]: return "Choose the source-listed Heavy Bolter Array or Heavy Flamer Array."
	var use_flamer := value == "heavy-flamer"
	var weapons := MarineProfiles.hammerfall_weapons(use_flamer)
	if weapons.is_empty(): return "The selected Hammerfall Bunker loadout is not present in the local Legends datasheet."
	unit.hammerfall_heavy_flamer_array = use_flamer
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _configure_tarantula_sentry_battery_loadout(state: Dictionary, player: int, model: int, category: int, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Tarantula Sentry Battery equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "tarantula-sentry-battery": return "Choose a living Tarantula Sentry Battery model from your army."
	if int(unit.get("squad", -1)) != category: return "Choose the selected Tarantula Sentry Battery model from its own unit."
	if bool(unit.get("tarantula_sentry_loadout_locked", false)): return "This saved Tarantula equipment is fixed for the match. Edit the saved army before starting another match."
	var weapons := MarineProfiles.tarantula_sentry_battery_weapons(value)
	if weapons.is_empty(): return "Choose the Twin Heavy Bolter or its datasheet-listed Twin Lascannon replacement."
	unit.tarantula_sentry_primary = value
	unit.ranged_weapons = weapons.ranged
	return ""

static func _configure_death_company_marine_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Death Company equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	var identity := A.identity(unit)
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or identity not in ["death-company-marines", "death-company-marines-with-jump-packs"]:
		return "Choose a living Death Company Marines model from your army."
	if bool(unit.get("death_company_saved_loadout_locked", false)): return "This saved Death Company equipment is fixed for the match. Edit the saved army before starting another match."
	var melee_package := str(unit.get("death_company_melee_package", "chainsword"))
	var pistol_package := str(unit.get("death_company_pistol_package", "heavy-bolt-pistol"))
	var grenade_launcher := bool(unit.get("death_company_grenade_launcher", false))
	match action:
		"death-company-melee-loadout":
			if value not in MarineProfiles.death_company_melee_options(identity): return "Choose a melee replacement listed on this Death Company datasheet."
			melee_package = value
		"death-company-pistol-loadout":
			if value not in MarineProfiles.death_company_pistol_options(identity): return "Choose a pistol replacement listed on this Death Company datasheet."
			pistol_package = value
		"death-company-grenade-launcher":
			if identity != "death-company-marines" or melee_package != "bolt-rifle-fire" or value not in ["on", "off"]: return "The Grenade Launcher is available only to a Death Company Marine equipped with Bolt Rifle Fire."
			grenade_launcher = value == "on"
		_:
			return "Unsupported Death Company equipment choice."
	if not UnitActionDispatch._death_company_loadout_valid(state, squad, identity, model, melee_package if action == "death-company-melee-loadout" else "", pistol_package if action == "death-company-pistol-loadout" else "", ("on" if grenade_launcher else "off") if action == "death-company-grenade-launcher" else null):
		return "That choice would exceed a source-listed Death Company replacement limit."
	var weapons := MarineProfiles.death_company_model_weapons(identity, melee_package, pistol_package, grenade_launcher)
	if weapons.is_empty(): return "That Death Company equipment combination is not present in the local datasheet profile."
	unit.death_company_melee_package = melee_package
	unit.death_company_pistol_package = pistol_package
	unit.death_company_grenade_launcher = grenade_launcher
	unit.ranged_weapons = weapons.ranged
	unit.melee_weapons = weapons.melee
	return ""

static func _fortis_replacement_count(state: Dictionary, squad: int, field: String, changed_model: int, next_value: bool) -> int:
	var count := 0
	for member: int in G.alive(state, squad):
		if A.identity(state.units[member]) != "fortis-kill-team": continue
		var equipped := bool(state.units[member].get(field, false))
		if member == changed_model: equipped = next_value
		if equipped: count += 1
	return count

static func _configure_fortis_kill_team_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Fortis Kill Team equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "fortis-kill-team": return "Choose a living Fortis Kill Team model from your army."
	if bool(unit.get("fortis_saved_equipment_locked", false)): return "Edit saved Fortis Kill Team equipment in the Army Workshop before starting another match."
	var model_index := int(unit.get("fortis_kill_team_model", -1))
	var profile := MarineProfiles.profile("fortis-kill-team")
	var sergeant_melee := str(unit.get("fortis_kill_team_sergeant_melee", "knives-and-fists"))
	var sergeant_ranged := str(unit.get("fortis_kill_team_sergeant_ranged", "deathwatch-bolt-rifle"))
	var grenade_launcher := bool(unit.get("fortis_kill_team_grenade_launcher", false))
	var plasma_pistol := bool(unit.get("fortis_kill_team_plasma_pistol", false))
	var rocket_launcher := str(unit.get("fortis_kill_team_rocket_launcher", "superfrag"))
	match action:
		"fortis-sergeant-melee":
			var allowed_melee: Array = ["knives-and-fists"] + profile.options.sergeant_melee_replacements
			if model_index != 1 or value not in allowed_melee: return "Only the Fortis Kill Team Sergeant can select a listed melee replacement."
			sergeant_melee = value
		"fortis-sergeant-ranged":
			var allowed_ranged: Array = ["deathwatch-bolt-rifle"] + profile.options.sergeant_ranged_replacements
			if model_index != 1 or value not in allowed_ranged or (grenade_launcher and value != "deathwatch-bolt-rifle"): return "Only the Fortis Kill Team Sergeant can replace its Deathwatch Bolt Rifle with a listed option; remove its Grenade Launcher first."
			sergeant_ranged = value
		"fortis-grenade-launcher":
			if model_index not in [1, 4, 5] or value not in ["on", "off"]: return "Only a Fortis model equipped with a Deathwatch Bolt Rifle can select an Astartes Grenade Launcher."
			if model_index == 1 and sergeant_ranged != "deathwatch-bolt-rifle": return "The Sergeant must retain its Deathwatch Bolt Rifle to take an Astartes Grenade Launcher."
			if value == "on" and grenade_launcher: return "This model already has an Astartes Grenade Launcher."
			grenade_launcher = value == "on"
			if not grenade_launcher and not unit.get("fortis_kill_team_grenade_launcher", false): return "This model has no Astartes Grenade Launcher to remove."
			var grenade_limit := int(UnitActionDispatch._component_starting_strength(state, unit) / 5.0) * int(profile.options.grenade_launchers_per_five_models)
			if grenade_launcher and _fortis_replacement_count(state, squad, "fortis_kill_team_grenade_launcher", model, true) > grenade_limit: return "This Fortis Kill Team has reached its per-five-model Astartes Grenade Launcher limit."
		"fortis-plasma-pistol":
			if model_index not in [2, 3] or value not in ["on", "off"]: return "Only a Plasma Incinerator Intercessor can replace its Bolt Pistol with a Plasma Pistol."
			if value == "on" and plasma_pistol: return "This model already has a Plasma Pistol."
			plasma_pistol = value == "on"
			if not plasma_pistol and not unit.get("fortis_kill_team_plasma_pistol", false): return "This model has no Plasma Pistol to restore to a Bolt Pistol."
			if plasma_pistol and _fortis_replacement_count(state, squad, "fortis_kill_team_plasma_pistol", model, true) > int(profile.options.plasma_pistol_limit): return "This Fortis Kill Team has reached its one Plasma Pistol limit."
		"fortis-rocket-launcher":
			if model_index != 0 or value not in ["superfrag", "superkrak", "vengor"]: return "Only the Castellan Launcher model can select a listed rocket launcher."
			rocket_launcher = value
		_:
			return "Unsupported Fortis Kill Team equipment choice."
	var loadout := MarineProfiles.fortis_kill_team_model_loadout(model_index, sergeant_melee, sergeant_ranged, grenade_launcher, plasma_pistol, rocket_launcher)
	if loadout.is_empty(): return "That Fortis Kill Team equipment combination is not present in the local datasheet profile."
	unit.fortis_kill_team_sergeant_melee = sergeant_melee
	unit.fortis_kill_team_sergeant_ranged = sergeant_ranged
	unit.fortis_kill_team_grenade_launcher = grenade_launcher
	unit.fortis_kill_team_plasma_pistol = plasma_pistol
	unit.fortis_kill_team_rocket_launcher = rocket_launcher
	unit.ranged_weapons = loadout.ranged
	unit.melee_weapons = loadout.melee
	unit.keywords = loadout.keywords
	return ""

static func _talonstrike_replacement_count(state: Dictionary, squad: int, field: String, changed_model: int, next_value: bool) -> int:
	var count := 0
	for member: int in G.alive(state, squad):
		if A.identity(state.units[member]) != "talonstrike-kill-team": continue
		var equipped := bool(state.units[member].get(field, false))
		if member == changed_model: equipped = next_value
		if equipped: count += 1
	return count

static func _configure_talonstrike_kill_team_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Talonstrike Kill Team equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "talonstrike-kill-team": return "Choose a living Talonstrike Kill Team model from your army."
	if bool(unit.get("talonstrike_saved_equipment_locked", false)): return "Edit saved Talonstrike Kill Team equipment in the Army Workshop before starting another match."
	var model_index := int(unit.get("talonstrike_kill_team_model", -1))
	var profile := MarineProfiles.profile("talonstrike-kill-team")
	var sergeant_melee := str(unit.get("talonstrike_sergeant_melee", "chainsword"))
	var sergeant_ranged := str(unit.get("talonstrike_sergeant_ranged", "heavy-bolt-pistol"))
	var intercessor_plasma_pistol := bool(unit.get("talonstrike_intercessor_plasma_pistol", false))
	var plasma_exterminator := bool(unit.get("talonstrike_plasma_exterminator", false))
	match action:
		"talonstrike-sergeant-melee":
			var allowed: Array = ["chainsword"] + profile.options.sergeant_melee_replacements
			if model_index != 0 or value not in allowed: return "Only the Talonstrike Sergeant can select a listed melee replacement."
			sergeant_melee = value
		"talonstrike-sergeant-ranged":
			var allowed: Array = ["heavy-bolt-pistol"] + profile.options.sergeant_ranged_replacements
			if model_index != 0 or value not in allowed: return "Only the Talonstrike Sergeant can select a listed ranged replacement."
			sergeant_ranged = value
		"talonstrike-intercessor-plasma-pistol":
			if model_index not in [5, 6, 7, 8, 9] or value not in ["on", "off"]: return "Only a Talonstrike Intercessor can replace its Heavy Bolt Pistol with a Plasma Pistol."
			if value == "on" and intercessor_plasma_pistol: return "This model already has a Plasma Pistol."
			if value == "off" and not intercessor_plasma_pistol: return "This model has no Plasma Pistol to restore to a Heavy Bolt Pistol."
			intercessor_plasma_pistol = value == "on"
			var limit := int(UnitActionDispatch._component_starting_strength(state, unit) / 5.0) * int(profile.options.intercessor_plasma_pistols_per_five_models)
			if intercessor_plasma_pistol and _talonstrike_replacement_count(state, squad, "talonstrike_intercessor_plasma_pistol", model, true) > limit: return "This Talonstrike Kill Team has reached its per-five-model Plasma Pistol limit."
		"talonstrike-plasma-exterminator":
			if model_index not in [1, 2, 3, 4] or value not in ["on", "off"]: return "Only a Talonstrike Heavy Intercessor can replace its Assault Bolters with Plasma Exterminators."
			if value == "on" and plasma_exterminator: return "This model already has Plasma Exterminators."
			if value == "off" and not plasma_exterminator: return "This model has no Plasma Exterminators to restore to Assault Bolters."
			plasma_exterminator = value == "on"
		_:
			return "Unsupported Talonstrike Kill Team equipment choice."
	var loadout := MarineProfiles.talonstrike_kill_team_model_loadout(model_index, sergeant_melee, sergeant_ranged, intercessor_plasma_pistol, plasma_exterminator)
	if loadout.is_empty(): return "That Talonstrike Kill Team equipment combination is not present in the local datasheet profile."
	unit.talonstrike_sergeant_melee = sergeant_melee
	unit.talonstrike_sergeant_ranged = sergeant_ranged
	unit.talonstrike_intercessor_plasma_pistol = intercessor_plasma_pistol
	unit.talonstrike_plasma_exterminator = plasma_exterminator
	unit.ranged_weapons = loadout.ranged
	unit.melee_weapons = loadout.melee
	return ""

static func _configure_spectrus_kill_team_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Spectrus Kill Team equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "spectrus-kill-team": return "Choose a living Spectrus Kill Team model from your army."
	if bool(unit.get("spectrus_saved_equipment_locked", false)): return "Edit saved Spectrus Kill Team equipment in the Army Workshop before starting another match."
	if not state.squads.has(squad) or int(state.squads[squad].get("starting_strength", 0)) != 10: return "Spectrus Kill Team equipment requires its fixed 10-model unit."
	var model_index := int(unit.get("spectrus_kill_team_model", -1))
	var sniper_weapon := str(unit.get("spectrus_sniper_weapon", "bolt-sniper-rifle"))
	var knife_replaced := bool(unit.get("spectrus_knife_replaced", false))
	var helix_gauntlet := bool(unit.get("spectrus_helix_gauntlet", false))
	var profile := MarineProfiles.profile("spectrus-kill-team")
	match action:
		"spectrus-sniper-rifle":
			if model_index not in [0, 1] or value not in ["bolt-sniper-rifle", "las-fusil", "instigator-bolt-carbine"]: return "Only a Spectrus sniper model can select a listed replacement for its Bolt Sniper Rifle."
			sniper_weapon = value
		"spectrus-combat-knife":
			if model_index not in [4, 5] or value not in ["on", "off"]: return "Only a Special-issue Spectrus Infiltrator can replace its Combat Knife."
			knife_replaced = value == "on"
			if not knife_replaced and not unit.get("spectrus_knife_replaced", false): return "This model has no Deathwatch Bolt Carbine replacement to restore."
		"spectrus-helix-gauntlet":
			if model_index not in [6, 7, 8, 9] or value not in ["on", "off"]: return "Only a Deathwatch Marksman Bolt Carbine bearer can select the Helix Gauntlet replacement."
			helix_gauntlet = value == "on"
			if helix_gauntlet and UnitActionDispatch._spectrus_helix_count(state, squad, model, true) > int(profile.options.helix_gauntlet_limit): return "This Spectrus Kill Team has reached its one Helix Gauntlet limit."
			if not helix_gauntlet and not unit.get("spectrus_helix_gauntlet", false): return "This model has no Helix Gauntlet to replace."
		_:
			return "Unsupported Spectrus Kill Team equipment choice."
	var loadout := MarineProfiles.spectrus_kill_team_model_loadout(model_index, sniper_weapon, knife_replaced, helix_gauntlet)
	if loadout.is_empty(): return "That Spectrus Kill Team equipment combination is not present in the local datasheet profile."
	unit.spectrus_sniper_weapon = sniper_weapon
	unit.spectrus_knife_replaced = knife_replaced
	unit.spectrus_helix_gauntlet = helix_gauntlet
	unit.helix_gauntlet = bool(loadout.helix_gauntlet)
	unit.ranged_weapons = loadout.ranged
	unit.melee_weapons = loadout.melee
	unit.keywords = loadout.keywords
	return ""

static func _configure_indomitor_kill_team_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Indomitor Kill Team equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "indomitor-kill-team": return "Choose a living Indomitor Kill Team model from your army."
	if bool(unit.get("indomitor_saved_equipment_locked", false)): return "This match keeps the Indomitor Kill Team equipment saved in the army list."
	if not state.squads.has(squad) or int(state.squads[squad].get("starting_strength", 0)) != 10: return "Indomitor Kill Team equipment requires its fixed 10-model unit."
	var model_index := int(unit.get("indomitor_kill_team_model", -1))
	var auto_boltstorm := bool(unit.get("indomitor_auto_boltstorm", false))
	var heavy_bolter := bool(unit.get("indomitor_heavy_bolter", false))
	var multi_melta := bool(unit.get("indomitor_multi_melta", false))
	var profile := MarineProfiles.profile("indomitor-kill-team")
	match action:
		"indomitor-flamestorm-gauntlets":
			if model_index not in [0, 1, 2] or value not in ["on", "off"]: return "Only a Flamestorm Gauntlet bearer can choose the Auto Boltstorm and Fragstorm replacement."
			auto_boltstorm = value == "on"
			if not auto_boltstorm and not unit.get("indomitor_auto_boltstorm", false): return "This model has no Auto Boltstorm replacement to remove."
		"indomitor-heavy-bolter":
			if model_index not in [6, 7, 8, 9] or value not in ["on", "off"]: return "Only a Heavy Bolt Rifle bearer can choose the Deathwatch Heavy Bolter replacement."
			heavy_bolter = value == "on"
			if heavy_bolter and UnitActionDispatch._indomitor_replacement_count(state, squad, "indomitor_heavy_bolter", model, true) > int(profile.options.heavy_bolters_per_five_models) * 2: return "This Indomitor Kill Team has reached its two Heavy Bolter limit."
			if not heavy_bolter and not unit.get("indomitor_heavy_bolter", false): return "This model has no Heavy Bolter to replace."
		"indomitor-multi-melta":
			if model_index not in [3, 4, 5] or value not in ["on", "off"]: return "Only a Melta Rifle bearer can choose the Multi-melta replacement."
			multi_melta = value == "on"
			if multi_melta and UnitActionDispatch._indomitor_replacement_count(state, squad, "indomitor_multi_melta", model, true) > int(profile.options.multi_melta_limit): return "This Indomitor Kill Team has reached its one Multi-melta limit."
			if not multi_melta and not unit.get("indomitor_multi_melta", false): return "This model has no Multi-melta to replace."
		_:
			return "Unsupported Indomitor Kill Team equipment choice."
	var loadout := MarineProfiles.indomitor_kill_team_model_loadout(model_index, auto_boltstorm, heavy_bolter, multi_melta)
	if loadout.is_empty(): return "That Indomitor Kill Team equipment combination is not present in the local datasheet profile."
	unit.indomitor_auto_boltstorm = auto_boltstorm
	unit.indomitor_heavy_bolter = heavy_bolter
	unit.indomitor_multi_melta = multi_melta
	unit.ranged_weapons = loadout.ranged
	unit.melee_weapons = loadout.melee
	unit.keywords = loadout.keywords
	return ""

static func _configure_decimus_kill_team_loadout(state: Dictionary, player: int, model: int, squad: int, action: String, value: String) -> String:
	if UnitActionDispatch.setup_actor(state) != player or not state.units.has(model): return "Decimus Kill Team equipment is selected during your army preparations."
	var unit: Dictionary = state.units[model]
	if int(unit.get("owner", -1)) != player or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0 or A.identity(unit) != "decimus-kill-team": return "Choose a living Decimus Kill Team model from your army."
	if bool(unit.get("decimus_saved_equipment_locked", false)): return "Edit this saved Decimus Kill Team equipment in the Army Workshop before starting a match."
	if not state.squads.has(squad) or int(state.squads[squad].get("starting_strength", 0)) != 10:
		return "Decimus Kill Team equipment requires the reconciled 10-model size; the five-model source row is blocked by its minimum-composition conflict."
	var role := str(unit.get("decimus_kill_team_role", ""))
	var gravis_weapon := str(unit.get("decimus_gravis_weapon", "infernus-heavy-bolter"))
	var storm_shield := bool(unit.get("decimus_storm_shield", false))
	var plasma_incinerator := bool(unit.get("decimus_plasma_incinerator", false))
	var profile := MarineProfiles.profile("decimus-kill-team")
	var per_five := int(state.squads[squad].starting_strength / 5.0)
	match action:
		"decimus-gravis-weapon":
			if role != "gravis-veteran" or value not in ["infernus-heavy-bolter", "frag-cannon", "hellstorm-bolt-rifle"]: return "Only a Gravis Veteran can select a listed Infernus Heavy Bolter replacement."
			gravis_weapon = value
			if UnitActionDispatch._decimus_replacement_count(state, squad, "decimus_gravis_weapon", model, gravis_weapon) > int(profile.options.gravis_replacements_per_five_models) * per_five: return "This Decimus Kill Team has reached its per-five-model Gravis weapon replacement limit."
		"decimus-storm-shield":
			if role != "heavy-veteran" or value not in ["on", "off"]: return "Only a Heavy Thunder Hammer Veteran can select the Power Weapon and Storm Shield replacement."
			storm_shield = value == "on"
			if storm_shield and UnitActionDispatch._decimus_replacement_count(state, squad, "decimus_storm_shield", model, true) > int(profile.options.storm_shields_per_five_models) * per_five: return "This Decimus Kill Team has reached its per-five-model Storm Shield limit."
			if not storm_shield and not unit.get("decimus_storm_shield", false): return "This model has no Storm Shield to remove."
		"decimus-plasma-incinerator":
			if role != "stalker-veteran" or value not in ["on", "off"]: return "Only a Stalker Bolt Rifle Veteran can select the Plasma Incinerator replacement."
			plasma_incinerator = value == "on"
			if plasma_incinerator and UnitActionDispatch._decimus_replacement_count(state, squad, "decimus_plasma_incinerator", model, true) > int(profile.options.plasma_incinerators_per_five_models) * per_five: return "This Decimus Kill Team has reached its per-five-model Plasma Incinerator limit."
			if not plasma_incinerator and not unit.get("decimus_plasma_incinerator", false): return "This model has no Plasma Incinerator to replace."
		_:
			return "Unsupported Decimus Kill Team equipment choice."
	var loadout := MarineProfiles.decimus_kill_team_model_loadout(role, gravis_weapon, storm_shield, plasma_incinerator)
	if loadout.is_empty(): return "That Decimus Kill Team equipment combination is not present in the local datasheet profile."
	unit.decimus_gravis_weapon = gravis_weapon
	unit.decimus_storm_shield = storm_shield
	unit.decimus_plasma_incinerator = plasma_incinerator
	unit.ranged_weapons = loadout.ranged
	unit.melee_weapons = loadout.melee
	unit.keywords = loadout.keywords
	var defense: Dictionary = unit.get("defense", {}).duplicate(true)
	defense.invulnerable_target = 4 if storm_shield else int(loadout.stats.invulnerable_target)
	unit.defense = defense
	return ""

static func reconcile(state: Dictionary) -> void:
	if not A.enabled(state): return
	var a: Dictionary = state.unit_abilities
	if a.get("phase_key", "") != UnitActionDispatch.key(state) and state.phase in ["command", "movement", "shooting", "charge", "fight"]:
		a.phase_key = UnitActionDispatch.key(state)
		a.phase_start = state.revision + 1
		a.anchors = {}
		for squad: int in state.squads: a.anchors[squad] = G.alive(state, squad)
		if state.phase == "movement":
			NecronObelisk.clear_fly_at_owner_movement_start(state)
			Geomancer.clear_pinned_at_owner_movement_start(state)
		var owners: Array = []
		for owner in [state.active, 3 - int(state.active)]:
			var lion_command: bool = state.phase == "command" and int(state.active) == int(owner) and not UnitActionDispatch.models(state, int(owner), "primarch-of-the-first-legion").is_empty()
			var canoptek_swarm: bool = state.phase == "command" and int(state.active) == int(owner) and CanoptekSpyders.command_start_required(state, int(owner))
			if logic_available(state, owner) or CoreReactions.start_available(state, owner) or not UnitActionDispatch.spiritual_choices(state, owner).is_empty() or not UnitActionDispatch.rampart_choices(state, owner).is_empty() or HighMarshalHelbrecht.start_available(state, int(owner)) or Scarabs.start_available(state, int(owner)) or ChaplainGrimaldus.start_available(state, int(owner)) or Mephiston.start_available(state, int(owner)) or VoidDragonMatterAbsorption.start_available(state, int(owner)) or NecronObelisk.start_available(state, int(owner)) or CanoptekMacrocytes.fight_start_available(state, int(owner)) or canoptek_swarm or not DetachmentStratagems.adamantine_squads(state, owner).is_empty() or lion_command or not UnitActionDispatch.harbinger_of_despair_choices(state, int(owner)).is_empty() or not UnitActionDispatch.the_stars_are_right_choices(state, int(owner)).is_empty() or not TrazynTheInfinite.surrogate_choices(state, int(owner)).is_empty(): owners.append(owner)
		if not owners.is_empty(): a.window = {"kind": "start", "owners": owners}
	if state.round > 3:
		for squad: int in a.reserves.keys():
			var reserve_record: Dictionary = a.reserves.get(squad, {})
			if bool(reserve_record.get("has_ingressed", false)) or bool(a.get("ingress_history", {}).get(squad, false)) or str(reserve_record.get("source", "")) in ["parabolic-jetleap", "echo-of-ravenspire", "tunnelling-horrors"]: continue
			for unit: Dictionary in state.units.values():
				if unit.squad == squad: unit.wounds = 0
			a.reserves.erase(squad)

static func open_end(state: Dictionary) -> bool:
	if not A.enabled(state) or state.phase not in ["command", "movement", "shooting", "charge", "fight"] or state.unit_abilities.end_done == UnitActionDispatch.key(state): return false
	var owners: Array = []
	for owner in [state.active, 3 - int(state.active)]:
		var stand_unyielding: bool = state.phase == "movement" and not DetachmentStratagems.stand_unyielding_squads(state, owner).is_empty()
		var phobos_mortis_snares: bool = state.phase == "movement" and not DetachmentStratagems.phobos_mortis_snares_squads(state, owner).is_empty()
		var gauntlet_storm_and_secure: bool = state.phase == "movement" and not DetachmentStratagems.gauntlet_storm_and_secure_squads(state, owner).is_empty()
		var gauntlet_duty_is_never_done: bool = state.phase == "fight" and not TransportRules.gauntlet_duty_candidates(state, owner, false).is_empty()
		var phobos_tactical_withdrawal: bool = not DetachmentStratagems.phobos_tactical_withdrawal_squads(state, owner).is_empty()
		var spectrus_doctrines: bool = state.phase == "fight" and not UnitActionDispatch.spectrus_doctrine_squads(state, int(owner)).is_empty()
		var tunnelling_horrors: bool = state.phase == "fight" and owner != state.active and not NecronOphydian.tunnelling_squads(state, int(owner)).is_empty()
		var technomancer_repair: bool = state.phase == "movement" and owner == state.active and not UnitActionDispatch.technomancer_repair_choices(state, int(owner)).is_empty()
		if WatchCaptainArtemis.pending(state, int(owner)) or orb_available(state, owner) or DetachmentStratagems.eternal_pending(state, owner) or CoreReactions.end_available(state, owner) or NightbringerDrainLife.available(state, int(owner)) or LordOfTheStorm.available(state, int(owner)) or not UnitActionDispatch.rapid_ingress_squads(state, owner).is_empty() or not Sanguinor.choices(state, int(owner)).is_empty() or stand_unyielding or phobos_mortis_snares or gauntlet_storm_and_secure or gauntlet_duty_is_never_done or spectrus_doctrines or StasisBomb.has_candidates(state, owner) or (state.phase == "fight" and owner != state.active and (not UnitActionDispatch.parabolic_jetleap_squads(state, owner).is_empty() or not UnitActionDispatch.echo_ravenspire_squads(state, owner).is_empty() or not DetachmentStratagems.withdraw_and_regroup_squads(state, owner).is_empty() or not DetachmentStratagems.gunship_extraction_squads(state, owner).is_empty())) or tunnelling_horrors or phobos_tactical_withdrawal or (state.phase == "fight" and (not DetachmentStratagems.wind_swift_squads(state, owner).is_empty() or not TacticalFluidity.end_fight_squads(state, owner).is_empty() or not NightScythe.invasion_beams_choices(state, owner).is_empty())) or technomancer_repair: owners.append(owner)
	state.unit_abilities.end_done = UnitActionDispatch.key(state)
	if not owners.is_empty(): state.unit_abilities.window = {"kind": "end", "owners": owners}
	if owners.is_empty(): return false
	return true

static func deathwing_assault_first_movement_allowed(state: Dictionary, squad: int, player: int) -> bool:
	return UnitActionDispatch.first_movement_phase_ingress_enhancement(state, squad, player) == StormlanceEnhancements.DEATHWING_ASSAULT

static func apply(state: Dictionary, player: int, selected: Dictionary, point: Vector2, roller: Callable, destination_elevation: float = -1.0) -> Dictionary:
	if str(UnitActionDispatch.pending(state).get("kind", "")) == NecronDoomScythe.WINDOW:
		if str(selected.get("action", "")) != NecronDoomScythe.ACTION: return {"error": "Choose Stand firm or Duck for cover to resume the Heavy death ray."}
		return NecronDoomScythe.apply_response(state, player, selected)
	if str(selected.get("action", "")) == CanoptekTombCrawlers.LOADOUT_ACTION:
		var crawler_loadout_error := CanoptekTombCrawlers.configure_model(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not crawler_loadout_error.is_empty(): return {"error": crawler_loadout_error}
		return {"error": "", "message": "Canoptek Tomb Crawlers equipment updated from the local Necrons datasheet."}
	if str(selected.get("action", "")) == CanoptekTombCrawlers.RETINUE_ACTION:
		var retinue_error := CanoptekTombCrawlers.retinue_error(state, int(selected.get("model", -1)), int(selected.get("target", -1)))
		if not retinue_error.is_empty(): return {"error": retinue_error}
		UnitActionDispatch.attach(state, int(selected.get("model", -1)), int(selected.get("target", -1)))
		return {"error": "", "message": "Canoptek Tomb Crawlers joined the Cryptek-led unit for this battle."}
	if str(selected.get("action", "")) == NecronCryptothralls.RETINUE_ACTION:
		var cryptothrall_retinue_error := NecronCryptothralls.retinue_error(state, int(selected.get("model", -1)), int(selected.get("target", -1)))
		if not cryptothrall_retinue_error.is_empty(): return {"error": cryptothrall_retinue_error}
		UnitActionDispatch.attach(state, int(selected.get("model", -1)), int(selected.get("target", -1)))
		return {"error": "", "message": "Cryptothralls joined the Cryptek-led unit for this battle."}
	if str(selected.get("action", "")) in [NecronCryptothralls.FIGHT_ACTION, NecronCryptothralls.PASS_ACTION]:
		return NecronCryptothralls.apply(state, player, selected)
	if str(selected.get("action", "")) in [NecronObelisk.ACTION, NecronObelisk.PASS_ACTION]:
		return NecronObelisk.apply(state, player, selected)
	if str(selected.get("action", "")) == Geomancer.TECTONIC_ACTION:
		return Geomancer.apply_tectonic(state, player, selected)
	if str(selected.get("action", "")) == TrazynTheInfinite.SURROGATE_ACTION:
		return TrazynTheInfinite.apply_surrogate(state, player, selected)
	if str(selected.get("action", "")) == "canoptek-macrocytes-loadout":
		var macrocyte_loadout_error := CanoptekMacrocytes.configure_model(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not macrocyte_loadout_error.is_empty(): return {"error": macrocyte_loadout_error}
		return {"error": "", "message": "Canoptek Macrocytes equipment updated from the local Necrons datasheet."}
	if str(selected.get("action", "")) in [CanoptekSpyders.LOADOUT_ACTION, CanoptekSpyders.SWARM_ACTION, CanoptekSpyders.PLACE_ACTION, CanoptekSpyders.UNPLACEABLE_ACTION, CanoptekSpyders.RESET_ACTION, CanoptekSpyders.CONFIRM_ACTION]:
		return CanoptekSpyders.apply(state, player, selected, point)
	if str(selected.get("action", "")) == "canoptek-accelerator-mandible":
		var mandible_error := CanoptekMacrocytes.apply_fight_start_choice(state, player, selected)
		if not mandible_error.is_empty(): return {"error": mandible_error}
		return {"error": "", "message": "Accelerator Mandible improves the selected Canoptek unit’s melee Weapon Skill by 1 for this Fight phase."}
	if str(selected.get("action", "")) in [NightbringerDrainLife.ACTION, NightbringerDrainLife.ALLOCATE]: return NightbringerDrainLife.apply(state, player, selected, roller)
	if str(selected.get("action", "")) in [VoidDragonMatterAbsorption.ACTION, VoidDragonMatterAbsorption.ALLOCATE]: return VoidDragonMatterAbsorption.apply(state, player, selected, roller)
	if str(selected.get("action", "")) in [LordOfTheStorm.ACTION, LordOfTheStorm.ALLOCATE, LordOfTheStorm.DECLINE]: return LordOfTheStorm.apply(state, player, selected, roller)
	if str(selected.get("action", "")) == Hexmark.KIND: return Hexmark.apply(state, player, selected)
	if str(selected.get("action", "")) == Hyperspace.KIND:
		var hyperspace_result := Hyperspace.apply(state, player, selected)
		var deferred_error := _start_deferred_drop_pod(state, hyperspace_result, roller)
		if not deferred_error.is_empty(): return {"error": deferred_error}
		return hyperspace_result
	if str(selected.get("action", "")).begins_with("whirlwind-punishing-bombardment-"): return WhirlwindPunishingBombardment.apply(state, player, selected, roller)
	if str(selected.get("action", "")) == RazorbackFireSupport.ACTION: return RazorbackFireSupport.apply(state, player, selected)
	if str(selected.get("action", "")).begins_with("corvus-cluster-"): return CorvusBlackstar.apply(state, player, selected, roller)
	if str(selected.get("action", "")).begins_with("wraith-form-"): return CanoptekWraiths.apply(state, player, selected, roller)
	if str(selected.get("action", "")).begins_with("ghost-ark-repair-barge-"): return GhostArk.apply(state, player, selected, roller)
	if str(selected.get("action", "")) == "night-scythe-invasion-beams": return NightScythe.apply_invasion_beams(state, player, selected)
	if str(selected.get("action", "")) == "silent-king-triarch": return SilentKing.apply_triarch_choice(state, player, selected)
	if str(selected.get("action", "")) == "tesseract-vault-ctan-power":
		if state.phase != "shooting" or state.active != player: return {"error": "Powers of the C'tan is selected in your Shooting phase."}
		var vault_model := int(selected.get("model", -1))
		var vault: Dictionary = state.units.get(vault_model, {})
		if vault.is_empty() or int(vault.get("owner", -1)) != player or int(vault.get("wounds", 0)) <= 0 or A.identity(vault) != "tesseract-vault":
			return {"error": "Select a living Tesseract Vault you control."}
		var squad := int(vault.get("squad", -1))
		if bool(state.squads.get(squad, {}).get("shot", false)): return {"error": "Powers of the C'tan must be selected before this Tesseract Vault shoots."}
		var active_powers: Array = vault.get("tesseract_vault_ctan_powers", []).duplicate() if int(vault.get("tesseract_vault_ctan_turn", -1)) == int(state.turn) else []
		var max_powers := 1 if (A.has(state, squad, "damaged-8-vault") and int(vault.get("wounds", 0)) <= 8) else 2
		var power_id := str(selected.get("value", ""))
		if power_id not in ["source-ranged-2", "source-ranged-3", "source-ranged-4"] or power_id in active_powers or active_powers.size() >= max_powers:
			return {"error": "Invalid or duplicate C'tan Power selection (limit %d)." % max_powers}
		active_powers.append(power_id)
		vault.tesseract_vault_ctan_turn = int(state.turn)
		vault.tesseract_vault_ctan_powers = active_powers
		var vault_profile := NecronProfiles.profile("tesseract-vault")
		var weapons: Array = vault_profile.get("ranged", []).duplicate(true)
		for pid: Variant in active_powers:
			for extra: Variant in vault_profile.get("additional_weapon_profiles", {}).get("ranged", []):
				if extra is Dictionary and str(extra.get("id", "")) == str(pid):
					weapons.append(extra.duplicate(true))
		vault.ranged_weapons = weapons
		return {"error": "", "message": "Tesseract Vault %d equipped C'tan Power %s." % [vault_model, power_id]}
	if selected.get("action", "") in [WulfenStormShields.USE, WulfenStormShields.PASS]: return WulfenStormShields.apply(state, player, selected)
	if selected.get("action", "") == NecronTriarchStalker.ACTION: return NecronTriarchStalker.apply(state, player, selected)
	if selected.get("action", "") in [WatchCaptainArtemis.USE, WatchCaptainArtemis.PASS]: return WatchCaptainArtemis.apply_choice(state, player, selected, roller)
	if selected.get("action", "") in [WatchCaptainArtemis.PLACE, WatchCaptainArtemis.CONFIRM]: return WatchCaptainArtemis.apply_placement(state, player, selected, point)
	if str(selected.get("action", "")) in [Execrator.KEEP_ACTION, Execrator.REROLL_ACTION]: return Execrator.resolve(state, player, selected, roller)
	if str(selected.get("action", "")) == "mephiston-psychic":
		var mephiston_result := Mephiston.use_psychic(state, player, selected, roller)
		if str(mephiston_result.get("error", "")).is_empty() and mephiston_result.has("interrupt_squad"):
			Actions.interrupt(state, int(mephiston_result.interrupt_squad), "Mephiston's Psychic test caused Battle-shock")
		return mephiston_result
	if str(selected.get("action", "")) == Mephiston.FALLBACK_WINDOW:
		var fallback_window: Dictionary = UnitActionDispatch.pending(state)
		var fallback_target := int(fallback_window.get("squad", -1))
		var fallback_result: Dictionary = fallback_window.get("current_result", {}).duplicate(true)
		if str(selected.get("value", "")) == "reroll":
			if not StormlanceEnhancements.leadership_reroll_available(state, fallback_target): return {"error": "No eligible Leadership re-roll remains for this unit."}
			fallback_result = Morale.roll_leadership_test(state, fallback_target, roller)
			if not str(fallback_result.get("error", "")).is_empty(): return fallback_result
			fallback_result.rerolled = true
			fallback_result.reroll_source = StormlanceEnhancements.leadership_reroll_name(state, fallback_target)
		return Mephiston.complete_fallback_choice(state, player, selected, fallback_result)
	if str(selected.get("action", "")) in ["templar-vow-select", "templar-vow-pass"]:
		var vow_error := TemplarVows.pass_choice(state, player) if str(selected.get("action", "")) == "templar-vow-pass" else TemplarVows.apply_choice(state, player, selected)
		var vow_message := "Templar Vows: %s is active for the battle." % TemplarVows.display_name(str(selected.get("value", ""))) if str(selected.get("action", "")) == "templar-vow-select" else "Templar Vow selection was skipped."
		return {"error": vow_error, "message": vow_message if vow_error.is_empty() else ""}
	if str(selected.get("action", "")) == "combined-deployment-assail":
		return DetachmentStratagems.resolve_gauntlet_combined(state, player, int(selected.get("target", -1)))
	if str(selected.get("action", "")) == "combined-deployment-pass":
		var combined_pass_error := DetachmentStratagems.pass_gauntlet_combined(state, player)
		return {"error": combined_pass_error, "message": "Combined Deployment was passed." if combined_pass_error.is_empty() else ""}
	if str(selected.get("action", "")) in [AdeptOfTheOmnissiah.USE, AdeptOfTheOmnissiah.PASS]: return AdeptOfTheOmnissiah.apply(state, player, selected)
	if str(selected.get("action", "")) == "master-machine-war":
		var machine_war_result := MasterMachineWar.apply(state, player, selected, Doctrines.available(state, player))
		if str(machine_war_result.get("error", "")).is_empty(): Doctrines.record_selection(state, player, str(selected.get("value", "")))
		return machine_war_result
	if str(selected.get("action", "")) == "damocles-class-uplink":
		var uplink_result := DamoclesUplink.apply(state, player, selected, Doctrines.available(state, player))
		if str(uplink_result.get("error", "")).is_empty(): Doctrines.record_selection(state, player, str(selected.get("value", "")))
		return uplink_result
	if str(selected.get("action", "")) in [TargetAuguryWeb.APPLY, TargetAuguryWeb.PASS]: return TargetAuguryWeb.apply(state, player, selected)
	if str(selected.get("action", "")) == "command-battle-shock-decision":
		return CommandBattleShock.resolve(state, player, selected, int(state.get("revision", -1)), roller)
	if str(selected.get("action", "")) == "high-marshal":
		return HighMarshalHelbrecht.apply(state, player, selected, roller)
	if str(selected.get("action", "")) == Scarabs.ACTION:
		return Scarabs.apply(state, player, selected, roller)
	if str(selected.get("action", "")) in [BloodAngelsCharacters.DEATH_VISIONS_USE, BloodAngelsCharacters.DEATH_VISIONS_PASS]:
		return BloodAngelsCharacters.apply(state, player, selected, roller)
	if str(selected.get("action", "")) == "grimaldus-temple-relic":
		return ChaplainGrimaldus.apply(state, player, selected)
	if str(selected.get("action", "")) == "standard-exhortation":
		var exhortation_error := StormlanceEnhancements.apply_standard_exhortation(state, player, selected)
		return {"error": exhortation_error} if not exhortation_error.is_empty() else {"message": "Ancient Exhortation: the unit’s melee attacks gain +1 Attack until the end of the phase."}
	if str(selected.get("action", "")).begins_with("mission-"):
		var mission_action_id := str(selected.get("action", "")).trim_prefix("mission-")
		var mission_model: Dictionary = state.units.get(int(selected.get("model", -1)), {})
		if mission_model.is_empty() or int(mission_model.get("owner", -1)) != player:
			return {"error": "Mission actions require one of your units."}
		var mission_squad := int(mission_model.squad)
		if mission_action_id == Actions.SURVEIL:
			var surveil_error := Actions.surveil_error(state, player, mission_squad, int(selected.get("target", -1)))
			if not surveil_error.is_empty(): return {"error": surveil_error}
			Actions.record_surveil(state, player, mission_squad, int(selected.target))
			return {"message": "%s surveilled %s." % [state.squads[mission_squad].name, state.squads[int(selected.target)].name]}
		if mission_action_id in Actions.MISSION_ACTION_IDS:
			if not Actions.has_mission_action(state, player, mission_action_id):
				return {"error": "%s requires the selected current mission and one of your units." % str(Actions.MISSION_ACTION_NAMES.get(mission_action_id, mission_action_id))}
			if mission_action_id in Actions.TERRAIN_AREA_ACTIONS and str(selected.get("value", "")).begins_with("terrain:"):
				var terrain_area_index := int(selected.get("target", -1))
				var terrain_error := Actions.start_terrain_error(state, mission_squad, terrain_area_index)
				if not terrain_error.is_empty(): return {"error": terrain_error}
				Actions.start_terrain(state, mission_squad, terrain_area_index)
				var terrain_areas_now := Actions.terrain_areas(state)
				var terrain_area_name := str((terrain_areas_now[terrain_area_index] as Dictionary).get("name", "terrain area")) if terrain_area_index >= 0 and terrain_area_index < terrain_areas_now.size() and terrain_areas_now[terrain_area_index] is Dictionary else "terrain area"
				if mission_action_id == Actions.BOOBY_TRAP:
					return {"message": "%s trapped terrain area %s." % [state.squads[mission_squad].name, terrain_area_name]}
				return {"message": "%s started %s in terrain area %s; complete it at end of turn with no enemy units inside." % [state.squads[mission_squad].name, str(Actions.MISSION_ACTION_NAMES.get(mission_action_id, mission_action_id)), terrain_area_name]}
			var mission_error := Actions.start_error(state, mission_squad, int(selected.get("target", -1)))
			if not mission_error.is_empty(): return {"error": mission_error}
			Actions.start(state, mission_squad, int(selected.get("target", -1)))
			var display_name: String = Actions.MISSION_ACTION_NAMES.get(mission_action_id, mission_action_id)
			if mission_action_id == Actions.BOOBY_TRAP:
				return {"message": "%s trapped %s." % [state.squads[mission_squad].name, state.mission.objectives[int(selected.target)].name]}
			return {"message": "%s started %s on %s; complete it at end of turn while controlling the objective." % [state.squads[mission_squad].name, display_name, state.mission.objectives[int(selected.target)].name]}
	var a: Dictionary = state.unit_abilities
	var model: int = selected.model
	var target: int = selected.target
	if str(selected.get("action", "")) in [NekrosorAmmentar.PROPHET_SELECT, NekrosorAmmentar.PROPHET_PASS]:
		return NekrosorAmmentar.apply_prophet(state, player, selected)
	if str(selected.get("action", "")) in [CrusadeAncient.MARTIAL_HONOUR_USE, CrusadeAncient.MARTIAL_HONOUR_PASS]:
		var honour_window: Dictionary = a.get("window", {})
		if honour_window.get("kind", "") != CrusadeAncient.MARTIAL_HONOUR_WINDOW or honour_window.get("owners", []) != [player] or int(honour_window.get("squad", -1)) != target or int(honour_window.get("model", -1)) != model:
			return {"error": "No matching Martial Honour decision is pending."}
		if selected.action == CrusadeAncient.MARTIAL_HONOUR_PASS:
			a.window = honour_window.get("resume_window", {})
			return {"error": "", "message": "Martial Honour was passed."}
		var destroyed_target := int(honour_window.get("destroyed_target", -1))
		if not CrusadeAncient.martial_honour_choice_valid(state, player, target, model, destroyed_target): return {"error": "Martial Honour is no longer eligible for this unit."}
		if not a.has("crusade_martial_honour"): a.crusade_martial_honour = {}
		a.crusade_martial_honour[model] = true
		if not a.has("used"): a.used = {}
		a.used[CrusadeAncient.martial_honour_used_key(target)] = true
		a.window = honour_window.get("resume_window", {})
		return {"error": "", "message": "Martial Honour: Crusade Ancient %d gains +5 Objective Control for the rest of the battle." % model}
	if str(selected.get("action", "")) == CrusadeAncient.VENGEFUL_EXHORTATION_USE:
		var exhortation_window: Dictionary = a.get("window", {})
		if exhortation_window.get("kind", "") != DetachmentStratagems.WORTHY_WINDOW or exhortation_window.get("owners", []) != [player] or int(exhortation_window.get("squad", -1)) != target:
			return {"error": "No matching Vengeful Exhortation decision is pending."}
		var exhortation_error := CrusadeAncient.activate_vengeful_exhortation(state, player, target, model)
		if not exhortation_error.is_empty(): return {"error": exhortation_error}
		var exhortation_declaration: Dictionary = exhortation_window.get("declaration", {}).duplicate(true)
		if exhortation_declaration.is_empty(): return {"error": "Vengeful Exhortation has no saved attack declaration."}
		a.window = {}
		return {"error": "", "resume_declaration": exhortation_declaration, "message": "Vengeful Exhortation is active for %s until it fights or the Fight phase ends." % str(state.squads[target].get("name", "the unit"))}
	if str(selected.get("action", "")).begins_with("transport-disembark-") or str(selected.get("action", "")).begins_with("transport-emergency-"):
		var transport_error := TransportRules.apply(state, player, selected, point, roller)
		if not transport_error.is_empty(): return {"error": transport_error}
		if not state.get("pending_deadly_demise", {}).is_empty() and state.get("unit_abilities", {}).get("transport_window", {}).is_empty():
			var destruction := DeadlyDemise.pump(state, roller)
			if not destruction.get("error", "").is_empty(): return destruction
			NightbringerDrainLife.resume_after_nested_destruction(state)
			VoidDragonMatterAbsorption.resume_after_nested_destruction(state)
			LordOfTheStorm.resume_after_nested_destruction(state)
			if destruction.get("complete", false) and not state.get("pending_attack", {}).is_empty(): return {"resume_attack": true, "message": "Emergency Disembark resolved; resume destruction effects."}
		if str(selected.get("action", "")) == "transport-disembark-start-aggressive": return {"message": "Aggressive Disembarkation: set up each model within the Transport's set-up distance; the disembark mode's other restrictions still apply."}
		if str(selected.get("action", "")) == "transport-emergency-aggressive-use": return {"message": "Aggressive Disembarkation: each Emergency Disembark model may be set up within 6 inches of the Transport, while still as close as possible."}
		if str(selected.get("action", "")) == "transport-disembark-aggressive-use": return {"message": "Aggressive Disembarkation: each Drop Pod passenger may be set up within 3 inches of the Drop Pod and must remain more than 8 inches from every enemy unit."}
		if str(selected.get("action", "")) == "transport-disembark-aggressive-pass": return {"message": "Drop Pod Assault Rapid Disembark continues with each model wholly within 3 inches and more than 8 inches from every enemy unit."}
		return {"message": "Transport disembarkation updated."}
	if str(selected.get("action", "")).begins_with("repulsor-combat-embarkation-"):
		var combat_embarkation_error := TransportRules.apply_combat_embarkation(state, player, selected)
		if not combat_embarkation_error.is_empty(): return {"error": combat_embarkation_error}
		return {"message": "Repulsor Combat Embarkation resolved. The charging unit can revise its targets before placement."}
	if selected.get("action", "") == "impulsor-loadout":
		if UnitActionDispatch.setup_actor(state) != player or selected.get("model", -1) < 0 or not state.units.has(int(selected.model)) or int(state.units[int(selected.model)].owner) != player: return {"error": "Impulsor wargear choices belong to your army preparations."}
		var impulsor_error := TransportRules.configure_impulsor(state, int(selected.model), int(selected.target), str(selected.value))
		if not impulsor_error.is_empty(): return {"error": impulsor_error}
		return {"message": "Impulsor wargear and its rules are updated from the local datasheet."}
	if selected.get("action", "") == "transport-weapon-loadout":
		if UnitActionDispatch.setup_actor(state) != player or selected.get("model", -1) < 0 or not state.units.has(int(selected.model)) or int(state.units[int(selected.model)].owner) != player: return {"error": "Optional transport weapons are selected during your army preparations."}
		var transport_weapon_error := TransportRules.configure_optional_transport_weapon(state, int(selected.model), str(selected.value))
		if not transport_weapon_error.is_empty(): return {"error": transport_weapon_error}
		return {"message": "Optional transport weapon updated from the local datasheet."}
	if selected.get("action", "") == "baal-predator-loadout":
		var loadout_error := _configure_baal_predator_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not loadout_error.is_empty(): return {"error": loadout_error}
		return {"message": "Baal Predator equipment updated from the local Blood Angels datasheet."}
	if selected.get("action", "") == "death-company-dreadnought-loadout":
		var death_company_loadout_error := _configure_death_company_dreadnought_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not death_company_loadout_error.is_empty(): return {"error": death_company_loadout_error}
		return {"message": "Death Company Dreadnought equipment updated from the local Blood Angels datasheet."}
	if selected.get("action", "") == "space-wolves-walker-loadout":
		var walker_loadout_error := _configure_space_wolves_walker_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not walker_loadout_error.is_empty(): return {"error": walker_loadout_error}
		return {"message": "Dreadnought equipment updated from its local Space Wolves datasheet."}
	if selected.get("action", "") == "rapier-carrier-loadout":
		var rapier_loadout_error := _configure_rapier_carrier_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not rapier_loadout_error.is_empty(): return {"error": rapier_loadout_error}
		return {"message": "Rapier Carrier equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "centurion-devastator-loadout":
		var centurion_loadout_error := _configure_centurion_devastator_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not centurion_loadout_error.is_empty(): return {"error": centurion_loadout_error}
		return {"message": "Centurion Devastator equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "centurion-assault-loadout":
		var centurion_assault_error := _configure_centurion_assault_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not centurion_assault_error.is_empty(): return {"error": centurion_assault_error}
		return {"message": "Centurion Assault equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "vindicator-loadout":
		var vindicator_error := _configure_vindicator_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not vindicator_error.is_empty(): return {"error": vindicator_error}
		return {"message": "Vindicator equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "predator-annihilator-loadout":
		var predator_error := _configure_predator_annihilator_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not predator_error.is_empty(): return {"error": predator_error}
		return {"message": "Predator Annihilator equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "predator-destructor-loadout":
		var predator_error := _configure_predator_destructor_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not predator_error.is_empty(): return {"error": predator_error}
		return {"message": "Predator Destructor equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "whirlwind-loadout":
		var whirlwind_error := _configure_whirlwind_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not whirlwind_error.is_empty(): return {"error": whirlwind_error}
		return {"message": "Whirlwind equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "hammerfall-loadout":
		var hammerfall_error := _configure_hammerfall_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not hammerfall_error.is_empty(): return {"error": hammerfall_error}
		return {"message": "Hammerfall Bunker equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") == "tarantula-sentry-battery-loadout":
		var tarantula_loadout_error := _configure_tarantula_sentry_battery_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("value", "")))
		if not tarantula_loadout_error.is_empty(): return {"error": tarantula_loadout_error}
		return {"message": "Tarantula Sentry Battery equipment updated from its local Warhammer Legends datasheet."}
	if selected.get("action", "") in ["death-company-melee-loadout", "death-company-pistol-loadout", "death-company-grenade-launcher"]:
		var marine_loadout_error := _configure_death_company_marine_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not marine_loadout_error.is_empty(): return {"error": marine_loadout_error}
		return {"message": "Death Company Marine equipment updated from its local Blood Angels datasheet."}
	if selected.get("action", "") in ["deathwatch-veteran-loadout", "deathwatch-sergeant-ranged-loadout", "deathwatch-sergeant-melee-loadout"]:
		var deathwatch_error := _configure_deathwatch_veteran_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not deathwatch_error.is_empty(): return {"error": deathwatch_error}
		return {"message": "Deathwatch Veterans equipment updated from its local datasheet."}
	if selected.get("action", "") in ["fortis-sergeant-melee", "fortis-sergeant-ranged", "fortis-grenade-launcher", "fortis-plasma-pistol", "fortis-rocket-launcher"]:
		var fortis_error := _configure_fortis_kill_team_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not fortis_error.is_empty(): return {"error": fortis_error}
		return {"message": "Fortis Kill Team equipment updated from the local datasheet."}
	if selected.get("action", "") in ["talonstrike-sergeant-melee", "talonstrike-sergeant-ranged", "talonstrike-intercessor-plasma-pistol", "talonstrike-plasma-exterminator"]:
		var talonstrike_error := _configure_talonstrike_kill_team_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not talonstrike_error.is_empty(): return {"error": talonstrike_error}
		return {"message": "Talonstrike Kill Team equipment updated from the local datasheet."}
	if selected.get("action", "") in ["indomitor-flamestorm-gauntlets", "indomitor-heavy-bolter", "indomitor-multi-melta"]:
		var indomitor_error := _configure_indomitor_kill_team_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not indomitor_error.is_empty(): return {"error": indomitor_error}
		return {"message": "Indomitor Kill Team equipment updated from its local datasheet."}
	if selected.get("action", "") in ["spectrus-sniper-rifle", "spectrus-combat-knife", "spectrus-helix-gauntlet"]:
		var spectrus_error := _configure_spectrus_kill_team_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not spectrus_error.is_empty(): return {"error": spectrus_error}
		return {"message": "Spectrus Kill Team equipment updated from its local datasheet."}
	if selected.get("action", "") in ["decimus-gravis-weapon", "decimus-storm-shield", "decimus-plasma-incinerator"]:
		var decimus_error := _configure_decimus_kill_team_loadout(state, player, int(selected.get("model", -1)), int(selected.get("target", -1)), str(selected.get("action", "")), str(selected.get("value", "")))
		if not decimus_error.is_empty(): return {"error": decimus_error}
		return {"message": "Decimus Kill Team equipment updated from its local datasheet."}
	return UnitActionDispatch.dispatch(state, player, selected, point, roller, destination_elevation)

static func offer_multi_threat(state: Dictionary, attacker: int, targets: Array) -> bool:
	return Hexmark.offer(state, attacker, targets)

static func complete_multi_threat_shot(state: Dictionary, squad: int) -> String:
	Hexmark.consume(state, squad, true)
	return ""

static func complete_hyperspace_shot(state: Dictionary, squad: int, roller: Callable) -> String:
	return _start_deferred_drop_pod(state, Hyperspace.consume(state, squad, true), roller)

static func _start_deferred_drop_pod(state: Dictionary, hyperspace_result: Dictionary, roller: Callable) -> String:
	var deferred: Dictionary = hyperspace_result.get("deferred_drop_pod", {})
	if deferred.is_empty(): return ""
	return TransportRules.begin_drop_pod_arrival(state, int(deferred.get("player", -1)), int(deferred.get("model", -1)), roller)

static func start_round(state: Dictionary) -> void:
	if not A.enabled(state) or state.active != state.get("first_player", 1): return
	for owner: int in state.unit_abilities.get("warlords", {}):
		var model: int = state.unit_abilities.warlords[owner]
		if state.unit_abilities.used.get("warlord-cp:%d" % owner, -1) == state.round: continue
		state.unit_abilities.used["warlord-cp:%d" % owner] = state.round
		if state.units[model].wounds > 0 and ("transhuman-strategist" in A.RULES.get(A.identity(state.units[model]), []) or "aquila-commander" in A.RULES.get(A.identity(state.units[model]), [])): state.cp[owner] += 1

static func logic_available(state: Dictionary, owner: int) -> bool:
	for model: int in UnitActionDispatch.models(state, owner, "engrammatic-logic"):
		if state.unit_abilities.used.has("logic:%d" % model): continue
		if not UnitActionDispatch._engrammatic_logic_targets(state, owner, model).is_empty(): return true
	return false

static func orb_available(state: Dictionary, owner: int) -> bool:
	if not R.enabled(state) or state.unit_abilities.used.get("resurrect-turn:%d" % owner, -1) == state.turn: return false
	for model: int in UnitActionDispatch.models(state, owner, "resurrection-orb"):
		var squad: int = state.units[model].squad
		if A.identity(state.units[model]) == "catacomb-command-barge":
			if not state.unit_abilities.used.has("orb:%d" % squad) and not UnitActionDispatch._ccb_orb_targets(state, model, owner).is_empty(): return true
		elif R.supported_unit(state, squad) and not state.unit_abilities.used.has("orb:%d" % squad): return true
	return false

static func open_mortis_snares_after_move(state: Dictionary, moved_squad: int, move_type: String) -> bool:
	return DetachmentStratagems.open_mortis_snares_after_move(state, moved_squad, move_type)

## Return the squad whose Movement action owns the open decision stack.
## These specialized windows can be nested through resume_window, so inspect the whole stack.
static func movement_reaction_squad(state: Dictionary) -> int:
	return _movement_reaction_squad(UnitActionDispatch.pending(state), 0)

static func _movement_reaction_squad(window: Dictionary, depth: int) -> int:
	if window.is_empty() or depth >= 8: return -1
	var kind := str(window.get("kind", ""))
	if kind in [CorvusBlackstar.WINDOW, CanoptekWraiths.WINDOW]:
		var corvus_squad: Variant = window.get("squad", -1)
		if corvus_squad is int and corvus_squad >= 0: return corvus_squad
	if kind == DetachmentStratagems.UNSTOPPABLE_WINDOW and str(window.get("action", "")) == "movement":
		var selected_squad: Variant = window.get("squad", -1)
		if selected_squad is int and selected_squad >= 0: return selected_squad
	if kind in [CatoSicarius.WINDOW, CatoSicarius.PLACEMENT, FenrisianWolves.WINDOW, FenrisianWolves.PLACEMENT, SwordBrethren.WINDOW, SwordBrethren.PLACEMENT]:
		var trigger: Variant = window.get("trigger", -1)
		if trigger is int and trigger >= 0: return trigger
	if kind == DetachmentStratagems.MOVEMENT_REACTION_WINDOW:
		var trigger: Variant = window.get("squad", -1)
		if trigger is int and trigger >= 0: return trigger
	if kind == "tactics":
		var trigger: Variant = window.get("trigger", -1)
		if trigger is int and trigger >= 0: return trigger
	if kind in ["evade-and-survive", "evade-placement"]:
		var queue: Array = window.get("queue", [])
		if not queue.is_empty() and typeof(queue[0]) == TYPE_DICTIONARY:
			var row: Dictionary = queue[0]
			var trigger: Variant = row.get("trigger", -1)
			if trigger is int and trigger >= 0: return trigger
	if kind == "blessings-of-the-omnissiah" and str(window.get("moment", "")) == "end":
		var moved_squad: Variant = window.get("squad", -1)
		if moved_squad is int and moved_squad >= 0: return moved_squad
	if kind in [DetachmentStratagems.PHOBOS_SHADOW_MORTIS_TRIGGER_WINDOW, DetachmentStratagems.PHOBOS_SHADOW_MORTIS_DAMAGE_WINDOW, DetachmentStratagems.PHOBOS_SHADOW_MORTIS_MORTAL_WINDOW]:
		var moved_squad: Variant = window.get("moved_squad", -1)
		if moved_squad is int and moved_squad >= 0: return moved_squad
	if kind == TargetAuguryWeb.WINDOW and str(window.get("moment", "")) == "end":
		var augury_squad: Variant = window.get("squad", -1)
		if augury_squad is int and augury_squad >= 0: return augury_squad
	var resume_window: Variant = window.get("resume_window", {})
	return _movement_reaction_squad(resume_window, depth + 1) if typeof(resume_window) == TYPE_DICTIONARY else -1

static func offer_command_healing(state: Dictionary) -> bool:
	if not A.enabled(state) or UnitActionDispatch.healing_choices(state, state.active).is_empty(): return false
	state.unit_abilities.window = {"kind": "healing-order", "owners": [state.active]}
	return true


# Re-exported resolution entry points; the implementation lives in unit_action_dispatch.gd.

static func _attachment_role_for_target(state: Dictionary, source: Dictionary, target: int) -> String:
	return UnitActionDispatch._attachment_role_for_target(state, source, target)

static func _reserve_required_drop_pods(state: Dictionary, player: int) -> String:
	return UnitActionDispatch._reserve_required_drop_pods(state, player)

static func _split_grey_hunters(state: Dictionary, squad: int, selected_models: Array[int]) -> String:
	return UnitActionDispatch._split_grey_hunters(state, squad, selected_models)

static func _split_wolf_guard_headtakers(state: Dictionary, squad: int) -> String:
	return UnitActionDispatch._split_wolf_guard_headtakers(state, squad)

static func attach(state: Dictionary, model: int, target: int) -> void:
	return UnitActionDispatch.attach(state, model, target)

static func attachment_allowed(state: Dictionary, model: int, target: int) -> bool:
	return UnitActionDispatch.attachment_allowed(state, model, target)

static func auspex_triangulation_choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.auspex_triangulation_choices(state, player)

static func battle_actor(state: Dictionary) -> int:
	return UnitActionDispatch.battle_actor(state)

static func choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.choices(state, player)

static func end_move(state: Dictionary, moved_squad: int, move_type: String = "", sword_brethren_reactions: Array[int] = [], movement_paths: Dictionary = {}) -> void:
	return UnitActionDispatch.end_move(state, moved_squad, move_type, sword_brethren_reactions, movement_paths)

static func harbinger_of_despair_choices(state: Dictionary, player: int) -> Array[Dictionary]:
	return UnitActionDispatch.harbinger_of_despair_choices(state, player)

static func has_teleport_homer(state: Dictionary, squad: int) -> bool:
	return UnitActionDispatch.has_teleport_homer(state, squad)

static func ingress_position_error(state: Dictionary, model: int, point: Vector2) -> String:
	return UnitActionDispatch.ingress_position_error(state, model, point)

static func ingress_round_allowed(state: Dictionary, squad: int) -> bool:
	return UnitActionDispatch.ingress_round_allowed(state, squad)

static func is_support_identity(state: Dictionary, unit: Dictionary) -> bool:
	return UnitActionDispatch.is_support_identity(state, unit)

static func key(state: Dictionary) -> String:
	return UnitActionDispatch.key(state)

static func models(state: Dictionary, player: int, ability: String) -> Array[int]:
	return UnitActionDispatch.models(state, player, ability)

static func necron_overlord_loadout_choices(state: Dictionary, player: int) -> Array[Dictionary]:
	return UnitActionDispatch.necron_overlord_loadout_choices(state, player)

static func pending(state: Dictionary) -> Dictionary:
	return UnitActionDispatch.pending(state)

static func rapid_ingress_squads(state: Dictionary, player: int) -> Array[int]:
	return UnitActionDispatch.rapid_ingress_squads(state, player)

static func saved_army_intercessor_loadout_locked(state: Dictionary, unit: Dictionary) -> bool:
	return UnitActionDispatch.saved_army_intercessor_loadout_locked(state, unit)

static func saved_army_outrider_loadout_locked(state: Dictionary, unit: Dictionary) -> bool:
	return UnitActionDispatch.saved_army_outrider_loadout_locked(state, unit)

static func setup_actor(state: Dictionary) -> int:
	return UnitActionDispatch.setup_actor(state)

static func supported_window_kind(kind: String) -> bool:
	return UnitActionDispatch.supported_window_kind(kind)

static func technomancer_repair_choices(state: Dictionary, player: int) -> Array[Dictionary]:
	return UnitActionDispatch.technomancer_repair_choices(state, player)

static func the_stars_are_right_choices(state: Dictionary, player: int) -> Array[Dictionary]:
	return UnitActionDispatch.the_stars_are_right_choices(state, player)

static func _component_starting_strength(state: Dictionary, unit: Dictionary) -> int:
	return UnitActionDispatch._component_starting_strength(state, unit)

static func _intercessor_weapons(unit: Dictionary) -> void:
	return UnitActionDispatch._intercessor_weapons(unit)

static func augury_servo_host_choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.augury_servo_host_choices(state, player)

static func choice(label: String, action: String, model: int = -1, target: int = -1, value: String = "") -> Dictionary:
	return UnitActionDispatch.choice(label, action, model, target, value)

static func echo_ravenspire_squads(state: Dictionary, owner: int) -> Array[int]:
	return UnitActionDispatch.echo_ravenspire_squads(state, owner)

static func healing_choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.healing_choices(state, player)

static func librarius_choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.librarius_choices(state, player)

static func omni_choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.omni_choices(state, player)

static func optics_choices(state: Dictionary, player: int, only_squad: int = -1) -> Array:
	return UnitActionDispatch.optics_choices(state, player, only_squad)

static func parabolic_jetleap_squads(state: Dictionary, owner: int) -> Array[int]:
	return UnitActionDispatch.parabolic_jetleap_squads(state, owner)

static func signum_array_choices(state: Dictionary, player: int) -> Array:
	return UnitActionDispatch.signum_array_choices(state, player)

static func spectrus_doctrine_squads(state: Dictionary, owner: int) -> Array[int]:
	return UnitActionDispatch.spectrus_doctrine_squads(state, owner)

static func thunderwolf_cavalry_loadout_choices(state: Dictionary, player: int) -> Array[Dictionary]:
	return UnitActionDispatch.thunderwolf_cavalry_loadout_choices(state, player)
