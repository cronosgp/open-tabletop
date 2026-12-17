extends RefCounted
## Imperial Knights 11e secondary detachment module (6 new standard detachments).
##
## Source: verified local Wahapedia 11e Imperial Knights slice
## `.tools/wahapedia/11e/imperial-knights/20261031T053336Z-imperial-knights-slice`
## (book 000000034, App v1.2). The `Questor Forgepact` local-slice gaps were resolved
## against the live Wahapedia 11e Imperial Knights page (recorded in
## docs/data/imperial-knights-coverage.md): `Magos Questoris` and `IN THE SHADOW OF
## GIANTS`.  There are no Boarding Actions detachments in this faction slice.
##
## `Valourstrike Lance` and `Spearhead-At-Arms` keep their existing modules; this
## module owns all 8 standard detachment identities, all 26 Enhancements, all 39
## Stratagems, and the secondary-detachment hooks consumed by `FactionRegistry`.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const SpearheadAtArms = preload("res://scripts/edition_11/spearhead_at_arms.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "imperial-knights-secondary-detachments-2026-12-v1"
const FACTION := "Imperial Knights"

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"valourstrike-lance", "spearhead-at-arms", "questor-forgepact", "gate-warden-lance",
	"questoris-companions", "freeblade-company", "dominus-foebreakers",
	"throne-bonded-outriders",
]

const DETACHMENTS := {
	"valourstrike-lance": {
		"id": "valourstrike-lance", "source_id": "000001106", "name": "Valourstrike Lance", "dp": 2,
		"force_dispositions": ["purge-the-foe"], "rule_name": "Bold Gallantry",
		"ability_id": "000010492", "tags": [], "supported": true,
	},
	"spearhead-at-arms": {
		"id": "spearhead-at-arms", "source_id": "000001109", "name": "Spearhead-At-Arms", "dp": 2,
		"force_dispositions": ["reconnaissance"], "rule_name": "Knightly Teachings",
		"ability_id": "000010505", "tags": ["armigers"], "supported": true,
	},
	"questor-forgepact": {
		"id": "questor-forgepact", "source_id": "000000988", "name": "Questor Forgepact", "dp": 1,
		"force_dispositions": ["disruption"], "rule_name": "Cogbound Alliance",
		"ability_id": "000009760", "tags": [], "supported": true, "live_verified": true,
	},
	"gate-warden-lance": {
		"id": "gate-warden-lance", "source_id": "000001107", "name": "Gate Warden Lance", "dp": 2,
		"force_dispositions": ["take-and-hold"], "rule_name": "Dauntless Defenders",
		"ability_id": "000010496", "tags": [], "supported": true,
	},
	"questoris-companions": {
		"id": "questoris-companions", "source_id": "000001108", "name": "Questoris Companions", "dp": 3,
		"force_dispositions": ["take-and-hold", "reconnaissance"],
		"rule_name": "Heroes of Legend", "ability_id": "000010500", "tags": [], "supported": true,
	},
	"freeblade-company": {
		"id": "freeblade-company", "source_id": "000001145", "name": "Freeblade Company", "dp": 3,
		"force_dispositions": ["priority-assets", "purge-the-foe"], "rule_name": "Knights of Legend",
		"ability_id": "000010754", "tags": [], "supported": true,
	},
	"dominus-foebreakers": {
		"id": "dominus-foebreakers", "source_id": "000001219", "name": "Dominus Foebreakers", "dp": 1,
		"force_dispositions": ["priority-assets"], "rule_name": "Rain of Devastation",
		"ability_id": "000011003", "tags": [], "supported": true,
	},
	"throne-bonded-outriders": {
		"id": "throne-bonded-outriders", "source_id": "000001167", "name": "Throne-Bonded Outriders", "dp": 1,
		"force_dispositions": ["reconnaissance"], "rule_name": "Driven from Their Lairs",
		"ability_id": "000011007", "tags": ["armigers"], "supported": true,
	},
}

const ENHANCEMENTS := {
	# Valourstrike Lance (000010493)
	"bearer-of-the-evanescent-ion": {"id": "000010493003", "name": "Bearer of the Evanescent Ion", "cost": 15, "detachment": "valourstrike-lance", "requires": "imperial-knights-character"},
	"bearer-of-the-iron-chalice": {"id": "000010493002", "name": "Bearer of the Iron Chalice", "cost": 20, "detachment": "valourstrike-lance", "requires": "imperial-knights-character"},
	"bearer-of-the-judicants-helm": {"id": "000010493004", "name": "Bearer of the Judicant's Helm", "cost": 25, "detachment": "valourstrike-lance", "requires": "imperial-knights-character"},
	"bearer-of-the-lancers-sigil": {"id": "000010493005", "name": "Bearer of the Lancer's Sigil", "cost": 25, "detachment": "valourstrike-lance", "requires": "imperial-knights-character"},
	# Spearhead-At-Arms (000010506)
	"mentors-pride": {"id": "000010506002", "name": "Mentor's Pride", "cost": 20, "detachment": "spearhead-at-arms", "requires": "imperial-knights-character"},
	"fables-of-nightmare": {"id": "000010506003", "name": "Fables of Nightmare", "cost": 10, "detachment": "spearhead-at-arms", "requires": "imperial-knights-character"},
	"tales-of-heroism": {"id": "000010506004", "name": "Tales of Heroism", "cost": 10, "detachment": "spearhead-at-arms", "requires": "imperial-knights-character"},
	"martial-tuition": {"id": "000010506005", "name": "Martial Tuition", "cost": 15, "detachment": "spearhead-at-arms", "requires": "imperial-knights-character"},
	# Questor Forgepact (000009761; live page adds Magos Questoris)
	"knight-of-the-opus-machina": {"id": "000009761003", "name": "Knight of the Opus Machina (Aura)", "cost": 15, "detachment": "questor-forgepact", "requires": "imperial-knights"},
	"magos-questoris": {"id": "", "name": "Magos Questoris", "cost": 20, "detachment": "questor-forgepact", "requires": "tech-priest", "live_verified": true},
	# Gate Warden Lance (000010497)
	"acquisitor-at-arms": {"id": "000010497002", "name": "Acquisitor-at-Arms", "cost": 15, "detachment": "gate-warden-lance", "requires": "imperial-knights"},
	"purgations-hand": {"id": "000010497003", "name": "Purgation's Hand", "cost": 20, "detachment": "gate-warden-lance", "requires": "imperial-knights"},
	"augury-halo": {"id": "000010497004", "name": "Augury Halo", "cost": 20, "detachment": "gate-warden-lance", "requires": "imperial-knights"},
	"vengeful-tread": {"id": "000010497005", "name": "Vengeful Tread", "cost": 15, "detachment": "gate-warden-lance", "requires": "imperial-knights"},
	# Questoris Companions (000010502)
	"herald-of-triumph": {"id": "000010502002", "name": "Herald of Triumph", "cost": 15, "detachment": "questoris-companions", "requires": "imperial-knights"},
	"wyrmslayer-divination": {"id": "000010502003", "name": "Wyrmslayer Divination", "cost": 10, "detachment": "questoris-companions", "requires": "imperial-knights"},
	"pennant-of-silvered-fury": {"id": "000010502004", "name": "Pennant of Silvered Fury", "cost": 15, "detachment": "questoris-companions", "requires": "imperial-knights"},
	"crushing-condemnation": {"id": "000010502005", "name": "Crushing Condemnation", "cost": 10, "detachment": "questoris-companions", "requires": "imperial-knights"},
	# Freeblade Company (000010755)
	"bringer-of-justice": {"id": "000010755002", "name": "Bringer of Justice", "cost": 30, "detachment": "freeblade-company", "requires": "imperial-knights"},
	"hunters-eye": {"id": "000010755003", "name": "Hunter's Eye", "cost": 25, "detachment": "freeblade-company", "requires": "imperial-knights"},
	"mysterious-guardian": {"id": "000010755004", "name": "Mysterious Guardian", "cost": 35, "detachment": "freeblade-company", "requires": "imperial-knights"},
	"sanctuary": {"id": "000010755005", "name": "Sanctuary", "cost": 20, "detachment": "freeblade-company", "requires": "imperial-knights"},
	# Dominus Foebreakers (000011004)
	"blessed-plate": {"id": "000011004002", "name": "Blessed Plate", "cost": 30, "detachment": "dominus-foebreakers", "requires": "dominus"},
	"archeotech-autoloaders": {"id": "000011004003", "name": "Archeotech Autoloaders", "cost": 25, "detachment": "dominus-foebreakers", "requires": "dominus"},
	# Throne-Bonded Outriders (000011008)
	"gyro-optimised-actuators": {"id": "000011008002", "name": "Gyro-Optimised Actuators", "cost": 15, "detachment": "throne-bonded-outriders", "requires": "armiger", "upgrade": true},
	"ancestral-overbleed": {"id": "000011008003", "name": "Ancestral Overbleed", "cost": 10, "detachment": "throne-bonded-outriders", "requires": "armiger", "upgrade": true},
}

const STRATAGEMS := {
	# Valourstrike Lance (000010494)
	"run-them-through": {"id": "000010494002", "name": "RUN THEM THROUGH!", "cost": 1, "turn": "either", "phase": "fight", "detachment": "valourstrike-lance"},
	"thunderstomp": {"id": "000010494003", "name": "THUNDERSTOMP", "cost": 1, "turn": "either", "phase": "fight", "detachment": "valourstrike-lance"},
	"full-tilt": {"id": "000010494004", "name": "FULL TILT", "cost": 2, "turn": "your", "phase": "movement", "detachment": "valourstrike-lance"},
	"vow-of-retribution": {"id": "000010494005", "name": "VOW OF RETRIBUTION", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "valourstrike-lance"},
	"tactical-foil": {"id": "000010494006", "name": "TACTICAL FOIL", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "valourstrike-lance"},
	"rotate-ion-shields": {"id": "000010494007", "name": "ROTATE ION SHIELDS", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "valourstrike-lance"},
	# Spearhead-At-Arms (000010506; stratagem ids 000010507)
	"virtue-of-courage": {"id": "000010507002", "name": "VIRTUE OF COURAGE", "cost": 1, "turn": "either", "phase": "fight", "detachment": "spearhead-at-arms"},
	"exemplars-wisdom": {"id": "000010507003", "name": "EXEMPLAR'S WISDOM", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "spearhead-at-arms"},
	"mantle-of-the-mentor": {"id": "000010507004", "name": "MANTLE OF THE MENTOR", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "spearhead-at-arms"},
	"thin-their-ranks": {"id": "000010507005", "name": "THIN THEIR RANKS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "spearhead-at-arms"},
	"let-duty-be-your-shield": {"id": "000010507006", "name": "LET DUTY BE YOUR SHIELD", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "spearhead-at-arms"},
	"squires-of-the-hunt": {"id": "000010507007", "name": "SQUIRES OF THE HUNT", "cost": 1, "turn": "opponent", "phase": "fight", "detachment": "spearhead-at-arms"},
	# Questor Forgepact (000009762; live page adds IN THE SHADOW OF GIANTS)
	"vengeance-of-the-machine-cult": {"id": "000009762003", "name": "VENGEANCE OF THE MACHINE CULT", "cost": 1, "turn": "either", "phase": "any", "detachment": "questor-forgepact"},
	"omnissiahs-grace": {"id": "000009762002", "name": "OMNISSIAH'S GRACE", "cost": 1, "turn": "either", "phase": "any", "detachment": "questor-forgepact"},
	"in-the-shadow-of-giants": {"id": "", "name": "IN THE SHADOW OF GIANTS", "cost": 1, "turn": "your", "phase": "movement", "detachment": "questor-forgepact", "live_verified": true},
	# Gate Warden Lance (000010498)
	"drive-them-out": {"id": "000010498002", "name": "DRIVE THEM OUT!", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "gate-warden-lance"},
	"lancebreaker": {"id": "000010498003", "name": "LANCEBREAKER", "cost": 1, "turn": "either", "phase": "fight", "detachment": "gate-warden-lance"},
	"steadfast-superiority": {"id": "000010498004", "name": "STEADFAST SUPERIORITY", "cost": 1, "turn": "either", "phase": "fight", "detachment": "gate-warden-lance"},
	"marshal-the-defence": {"id": "000010498005", "name": "MARSHAL THE DEFENCE", "cost": 1, "turn": "your", "phase": "movement", "detachment": "gate-warden-lance"},
	"titanic-bombardment": {"id": "000010498006", "name": "TITANIC BOMBARDMENT", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "gate-warden-lance"},
	"fortress-of-intimidation": {"id": "000010498007", "name": "FORTRESS OF INTIMIDATION", "cost": 1, "turn": "opponent", "phase": "charge", "detachment": "gate-warden-lance"},
	# Questoris Companions (000010503)
	"courageous-stand": {"id": "000010503002", "name": "COURAGEOUS STAND", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "questoris-companions"},
	"titanic-duel": {"id": "000010503003", "name": "TITANIC DUEL", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "questoris-companions"},
	"moment-of-glory": {"id": "000010503004", "name": "MOMENT OF GLORY", "cost": 1, "turn": "either", "phase": "fight", "detachment": "questoris-companions"},
	"heros-tread": {"id": "000010503005", "name": "HERO'S TREAD", "cost": 1, "turn": "your", "phase": "command", "detachment": "questoris-companions"},
	"unstoppable-warrior": {"id": "000010503006", "name": "UNSTOPPABLE WARRIOR", "cost": 2, "turn": "your", "phase": "movement", "detachment": "questoris-companions"},
	"driven-by-the-past": {"id": "000010503007", "name": "DRIVEN BY THE PAST", "cost": 1, "turn": "your", "phase": "charge", "detachment": "questoris-companions"},
	# Freeblade Company (000010756)
	"noble-sacrifice": {"id": "000010756002", "name": "NOBLE SACRIFICE", "cost": 1, "turn": "either", "phase": "any", "detachment": "freeblade-company"},
	"strength-from-exile": {"id": "000010756003", "name": "STRENGTH FROM EXILE", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "freeblade-company"},
	"freeblade-company-full-tilt": {"id": "000010756004", "name": "FULL TILT", "cost": 1, "turn": "your", "phase": "movement", "detachment": "freeblade-company"},
	"point-blank-barrage": {"id": "000010756005", "name": "POINT-BLANK BARRAGE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "freeblade-company"},
	"survivor-of-strife": {"id": "000010756006", "name": "SURVIVOR OF STRIFE", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "freeblade-company"},
	"flanking-manoeuvres": {"id": "000010756007", "name": "FLANKING MANOEUVRES", "cost": 1, "turn": "opponent", "phase": "fight", "detachment": "freeblade-company"},
	# Dominus Foebreakers (000011005)
	"ground-shaking-strides": {"id": "000011005002", "name": "GROUND-SHAKING STRIDES", "cost": 1, "turn": "your", "phase": "movement", "detachment": "dominus-foebreakers"},
	"foebreaker-firestorm": {"id": "000011005003", "name": "FOEBREAKER FIRESTORM", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "dominus-foebreakers"},
	"fire-shocked": {"id": "000011005004", "name": "FIRE SHOCKED", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "dominus-foebreakers"},
	# Throne-Bonded Outriders (000011009)
	"neural-lash": {"id": "000011009002", "name": "NEURAL LASH", "cost": 1, "turn": "either", "phase": "command", "detachment": "throne-bonded-outriders"},
	"helm-conditioning": {"id": "000011009003", "name": "HELM CONDITIONING", "cost": 1, "turn": "your", "phase": "command", "detachment": "throne-bonded-outriders"},
	"honoured-to-serve": {"id": "000011009004", "name": "HONOURED TO SERVE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "throne-bonded-outriders"},
}

# ---------------------------------------------------------------------------
# State and lifecycle (rules_module adapter for FactionRegistry)
# ---------------------------------------------------------------------------

static func _ensure_subdict(parent: Dictionary, key: String) -> Dictionary:
	if not parent.has(key) or not parent[key] is Dictionary:
		parent[key] = {}
	return parent[key]

static func _ensure_state(state: Dictionary) -> Dictionary:
	if not state.has("imperial_knights") or not state.imperial_knights is Dictionary:
		state.imperial_knights = {}
	var secondary := _ensure_subdict(state.imperial_knights, "secondary")
	for key: String in ["owners", "detachments"]:
		if not secondary.has(key):
			secondary[key] = [] if key == "owners" else {}
	for key: String in ["buffs", "foundations", "additional_oaths", "expended", "marked", "scenting", "souls"]:
		_ensure_subdict(secondary, key)
	return secondary

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

static func _model_has_keyword(unit: Dictionary, keyword: String) -> bool:
	var wanted := keyword.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == wanted:
			return true
	return false

static func is_imperial_knights_model(unit: Dictionary) -> bool:
	return str(unit.get("definition_id", "")).contains(":imperial-knights:") or _model_has_keyword(unit, "IMPERIAL KNIGHTS")

static func is_faction_player(state: Dictionary, player: int) -> bool:
	var found := false
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) != player:
			continue
		var squad := int(unit.get("squad", -1))
		if bool(unit.get("allied_unit", false)) or bool(state.get("squads", {}).get(squad, {}).get("allied_unit", false)):
			continue
		if is_imperial_knights_model(unit):
			found = true
		else:
			return false
	return found

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	if state.has("error"):
		return state
	var secondary := _ensure_state(state)
	for owner in [1, 2]:
		if not detachments_by_owner.has(owner) and not detachments_by_owner.has(str(owner)) and not is_faction_player(state, owner):
			continue
		var requested: Variant = detachments_by_owner.get(owner, detachments_by_owner.get(str(owner), secondary.detachments.get(owner, "valourstrike-lance")))
		var req_ids: Array[String] = DetachmentStateScript.normalize_ids(requested)
		var chosen := (req_ids[0] if not req_ids.is_empty() else str(requested)).strip_edges().to_lower()
		if chosen.is_empty() or not DETACHMENTS.has(chosen):
			chosen = "valourstrike-lance"
		if req_ids.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, owner, req_ids)
		secondary.detachments[owner] = chosen
		if owner not in secondary.owners:
			secondary.owners.append(owner)
		if not state.has("detachments") or not state.detachments is Dictionary:
			state.detachments = {}
		state.detachments[owner] = chosen
		var all_dets := DetachmentStateScript.owner_detachments(state, owner, chosen)
		for det_id: String in all_dets:
			if det_id in SUPPORTED_DETACHMENT_CAPABILITIES and DETACHMENTS.has(det_id):
				Capabilities.admit(state, det_id, str(DETACHMENTS[det_id].get("source_id", ID)))
		if "spearhead-at-arms" in all_dets:
			SpearheadAtArms.enable(state, {owner: "spearhead-at-arms"})
	secondary.owners.sort()
	return state

static func enabled(state: Dictionary) -> bool:
	var secondary: Variant = state.get("imperial_knights", {}).get("secondary", {})
	return secondary is Dictionary and not (secondary.get("owners", []) as Array).is_empty()

static func player_enabled(state: Dictionary, player: int) -> bool:
	return enabled(state) and int(player) in state.imperial_knights.secondary.get("owners", [])

static func detachment_for(state: Dictionary, player: int) -> String:
	if not player_enabled(state, player):
		return ""
	return str(state.imperial_knights.secondary.get("detachments", {}).get(player, "valourstrike-lance"))

static func detachments_for(state: Dictionary, player: int) -> Array[String]:
	var primary := detachment_for(state, player)
	if primary.is_empty():
		return []
	return DetachmentStateScript.owner_detachments(state, player, primary)

static func has_detachment(state: Dictionary, player: int, detachment_id: String) -> bool:
	var primary := detachment_for(state, player)
	if primary.is_empty():
		return false
	return DetachmentStateScript.has_detachment(state, player, detachment_id, primary)

static func active_detachment(state: Dictionary) -> String:
	return detachment_for(state, int(state.get("active", 1)))

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _living_squad_models(state: Dictionary, squad: int, battlefield_only: bool = false) -> Array[int]:
	var result: Array[int] = []
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		if battlefield_only and not bool(unit.get("on_battlefield", true)):
			continue
		result.append(model)
	result.sort()
	return result

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _model_has_keyword(state.units[model], keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _slug(state.units[model]) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		var unit: Dictionary = state.units[model]
		if str(unit.get("enhancement", unit.get("enhancement_id", ""))) == enhancement_id:
			return true
	return false

static func _phase_key(state: Dictionary) -> String:
	return str(state.get("phase", ""))

static func _battle_round(state: Dictionary) -> int:
	return int(state.get("battle_round", state.get("round", state.get("turn", 1))))

static func _set_buff(state: Dictionary, squad: int, buff_id: String, scope: String = "phase", extra: Dictionary = {}) -> void:
	var secondary := _ensure_state(state)
	var buffs := _ensure_subdict(secondary, "buffs")
	if not buffs.has(squad) or not buffs[squad] is Dictionary:
		buffs[squad] = {}
	var rec := {"turn": int(state.get("turn", 1)), "phase": _phase_key(state), "scope": scope}
	for key: Variant in extra:
		rec[key] = extra[key]
	buffs[squad][buff_id] = rec

static func _buff_active(state: Dictionary, squad: int, buff_id: String) -> bool:
	var rec: Dictionary = state.get("imperial_knights", {}).get("secondary", {}).get("buffs", {}).get(squad, {}).get(buff_id, {})
	if rec.is_empty() or int(rec.get("turn", -1)) != int(state.get("turn", 1)):
		return false
	if str(rec.get("scope", "phase")) == "phase" and str(rec.get("phase", "")) != _phase_key(state):
		return false
	return true

static func _distance_to_squad(state: Dictionary, model: Dictionary, squad: int) -> float:
	return Geometry.distance_to_target(state, model, squad)

static func _near_any_objective(state: Dictionary, squad: int) -> bool:
	for obj: Variant in state.get("mission", {}).get("objectives", []):
		if not obj is Dictionary:
			continue
		var pos: Vector2 = obj.get("position", Vector2.ZERO)
		var radius := float(obj.get("radius", 3.0))
		for model: int in _living_squad_models(state, squad):
			if state.units[model].get("position", Vector2.ZERO).distance_to(pos) <= radius + float(state.units[model].get("radius", 0.0)) + Terrain.EPSILON:
				return true
	return false

# ---------------------------------------------------------------------------
# Enhancement eligibility
# ---------------------------------------------------------------------------

static func _slug_from_identity(definition_id: String) -> String:
	if definition_id.contains(":"):
		return definition_id.get_slice(":", 3)
	return definition_id

static func enhancement_allowed_for_unit(enhancement_id: String, definition_id: String, keywords: Array = []) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var slug := _slug_from_identity(definition_id)
	var upper := str(keywords).to_upper()
	if "EPIC HERO" in upper:
		return false
	var requires := str(rec.get("requires", "imperial-knights"))
	match requires:
		"tech-priest":
			return "TECH-PRIEST" in upper or slug.begins_with("tech-priest")
		"dominus":
			return "DOMINUS" in upper or slug in ["knight-castellan", "knight-valiant"]
		"armiger":
			return "ARMIGER" in upper or slug.begins_with("armiger-")
		"imperial-knights-character":
			return ("IMPERIAL KNIGHTS" in upper or slug.begins_with("knight-") or slug == "canis-rex" or slug == "sir-hekhtur") and ("CHARACTER" in upper or slug.begins_with("knight-"))
	return "IMPERIAL KNIGHTS" in upper or slug.begins_with("knight-") or slug.begins_with("armiger-") or slug == "canis-rex"

# ---------------------------------------------------------------------------
# Detachment rules
# ---------------------------------------------------------------------------

static func mechanicus_allies_allowed(state: Dictionary, player: int) -> bool:
	return player_enabled(state, player) and has_detachment(state, player, "questor-forgepact")

static func assisted_targeting(state: Dictionary, admech_squad: int) -> bool:
	var owner := _squad_owner(state, admech_squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "questor-forgepact"):
		return false
	if not _squad_has_keyword(state, admech_squad, "ADEPTUS MECHANICUS"):
		return false
	for model: Dictionary in state.get("units", {}).values():
		if int(model.get("owner", -1)) != owner or int(model.get("wounds", 0)) <= 0:
			continue
		if is_imperial_knights_model(model) and Geometry.distance_to_target(state, model, admech_squad) <= 6.0 + Terrain.EPSILON:
			return true
	return false

static func sacristan_pledge(state: Dictionary, tech_priest_model: int, target_model: int, d3_roll: int = 2) -> Dictionary:
	if not state.get("units", {}).has(tech_priest_model) or not state.get("units", {}).has(target_model):
		return {"error": "Invalid Sacristan Pledge source or target."}
	var source: Dictionary = state.units[tech_priest_model]
	var target: Dictionary = state.units[target_model]
	var owner := int(source.get("owner", -1))
	if not player_enabled(state, owner) or not has_detachment(state, owner, "questor-forgepact"):
		return {"error": "Sacristan Pledge requires the Questor Forgepact detachment."}
	if not _model_has_keyword(source, "TECH-PRIEST"):
		return {"error": "Sacristan Pledge belongs to TECH-PRIEST models."}
	if not is_imperial_knights_model(target) or int(target.get("wounds", 0)) <= 0:
		return {"error": "Sacristan Pledge must target a living Imperial Knights model."}
	if Geometry.edge(source, target) > 3.0 + Terrain.EPSILON:
		return {"error": "Sacristan Pledge requires a target within 3 inches."}
	var heal := clampi(d3_roll, 1, 3)
	if _squad_has_enhancement(state, int(source.get("squad", -1)), "magos-questoris"):
		heal += 2
	var max_w := int(target.get("max_wounds", target.get("wounds", 1)))
	var before := int(target.get("wounds", 0))
	target.wounds = mini(max_w, before + heal)
	return {"error": "", "healed": int(target.wounds) - before, "wounds": int(target.wounds)}

static func _point_segment_distance(point: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var length_sq := ab.length_squared()
	if length_sq <= 0.000001:
		return point.distance_to(a)
	var t := clampf((point - a).dot(ab) / length_sq, 0.0, 1.0)
	return point.distance_to(a + ab * t)

static func set_foundations(state: Dictionary, player: int, objective_indices: Array) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "gate-warden-lance"):
		return {"error": "Foundations require the Gate Warden Lance detachment."}
	if objective_indices.size() != 2:
		return {"error": "Select exactly two foundation objectives."}
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	for raw: Variant in objective_indices:
		var index := int(raw)
		if index < 0 or index >= objectives.size():
			return {"error": "Invalid foundation objective index."}
	var secondary := _ensure_state(state)
	var foundations := _ensure_subdict(secondary, "foundations")
	foundations[player] = [int(objective_indices[0]), int(objective_indices[1])]
	return {"error": "", "foundations": foundations[player]}

static func is_on_defensive_line(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	var owner := int(model.get("owner", -1))
	var foundations: Array = state.get("imperial_knights", {}).get("secondary", {}).get("foundations", {}).get(owner, [])
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if foundations.size() != 2 or objectives.size() < 2:
		return false
	var a_raw: Variant = objectives[int(foundations[0])]
	var b_raw: Variant = objectives[int(foundations[1])]
	if not a_raw is Dictionary or not b_raw is Dictionary:
		return false
	var a: Vector2 = a_raw.get("position", Vector2.ZERO)
	var b: Vector2 = b_raw.get("position", Vector2.ZERO)
	var radius := float(model.get("radius", 0.0)) + 0.7874
	return _point_segment_distance(Vector2(model.get("position", Vector2.ZERO)), a, b) <= radius + 0.7874 + Terrain.EPSILON

static func against_the_horde_active(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "gate-warden-lance"):
		return false
	for model: int in _living_squad_models(state, squad):
		if is_on_defensive_line(state, model):
			return true
	return false

static func additional_oath_allowed(state: Dictionary, player: int) -> bool:
	if not player_enabled(state, player) or not has_detachment(state, player, "questoris-companions"):
		return false
	return bool(state.get("imperial_knights", {}).get("oaths", {}).get(player, {}).get("honoured", false))

static func select_additional_oath(state: Dictionary, player: int, deed_id: String, quality_id: String) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "questoris-companions"):
		return {"error": "Heroes of Legend requires the Questoris Companions detachment."}
	var used := _used_oath_parts(state, player)
	if deed_id in used.get("deeds", []) or quality_id in used.get("qualities", []):
		return {"error": "An additional Oath cannot reuse a Deed or Quality already selected."}
	var secondary := _ensure_state(state)
	var oaths := _ensure_subdict(secondary, "additional_oaths")
	if not oaths.has(player):
		oaths[player] = []
	oaths[player].append({"deed": deed_id, "quality": quality_id, "honoured": false})
	return {"error": "", "oath": oaths[player][oaths[player].size() - 1].duplicate(true)}

static func _used_oath_parts(state: Dictionary, player: int) -> Dictionary:
	var deeds: Array = []
	var qualities: Array = []
	var primary: Dictionary = state.get("imperial_knights", {}).get("oaths", {}).get(player, {})
	if not primary.is_empty():
		deeds.append(str(primary.get("deed", "")))
		qualities.append(str(primary.get("quality", "")))
	for raw: Variant in state.get("imperial_knights", {}).get("secondary", {}).get("additional_oaths", {}).get(player, []):
		if raw is Dictionary:
			deeds.append(str(raw.get("deed", "")))
			qualities.append(str(raw.get("quality", "")))
	return {"deeds": deeds, "qualities": qualities}

static func fulfil_additional_oath(state: Dictionary, player: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "questoris-companions"):
		return {"error": "Heroes of Legend requires the Questoris Companions detachment."}
	var oaths: Array = state.get("imperial_knights", {}).get("secondary", {}).get("additional_oaths", {}).get(player, [])
	for i in range(oaths.size()):
		if not bool(oaths[i].get("honoured", false)):
			oaths[i]["honoured"] = true
			refresh_expended(state, player)
			if not state.has("cp") or not state.cp is Dictionary:
				state.cp = {1: 0, 2: 0}
			state.cp[player] = int(state.cp.get(player, 0)) + 1
			return {"error": "", "honoured": true, "cp_gained": 1}
	return {"error": "No unfulfilled additional Oath is active."}

static func quality_active(state: Dictionary, player: int, quality_id: String) -> bool:
	var primary: Dictionary = state.get("imperial_knights", {}).get("oaths", {}).get(player, {})
	if str(primary.get("quality", "")) == quality_id and bool(primary.get("honoured", false)):
		return true
	for raw: Variant in state.get("imperial_knights", {}).get("secondary", {}).get("additional_oaths", {}).get(player, []):
		if raw is Dictionary and bool(raw.get("honoured", false)) and str(raw.get("quality", "")) == quality_id:
			return true
	return false

static func expend_enhancement(state: Dictionary, player: int, enhancement_id: String) -> void:
	var secondary := _ensure_state(state)
	var expended := _ensure_subdict(secondary, "expended")
	var key := "%d:%s" % [player, enhancement_id]
	expended[key] = true

static func enhancement_expended(state: Dictionary, player: int, enhancement_id: String) -> bool:
	return bool(state.get("imperial_knights", {}).get("secondary", {}).get("expended", {}).get("%d:%s" % [player, enhancement_id], false))

static func refresh_expended(state: Dictionary, player: int) -> void:
	var secondary := _ensure_state(state)
	var expended := _ensure_subdict(secondary, "expended")
	for key: Variant in expended.keys():
		if str(key).begins_with("%d:" % player):
			expended.erase(key)

static func use_mysterious_guardian(state: Dictionary, player: int, squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "freeblade-company"):
		return {"error": "Mysterious Guardian requires the Freeblade Company detachment."}
	if not _squad_has_enhancement(state, squad, "mysterious-guardian"):
		return {"error": "This unit does not carry Mysterious Guardian."}
	if enhancement_expended(state, player, "mysterious-guardian"):
		return {"error": "Mysterious Guardian has already been expended."}
	expend_enhancement(state, player, "mysterious-guardian")
	return {"error": "", "strategic_reserves": true, "deep_strike": true}

# ---------------------------------------------------------------------------
# FactionRegistry hooks
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	var bonus := 0
	if has_detachment(state, owner, "dominus-foebreakers") and _squad_has_keyword(state, squad, "DOMINUS") \
			and not EffectDescriptorEngine.is_authoritative("dominus-hit"):
		if target_in_terrain_area(state, target_squad):
			bonus += 1
	if melee and _squad_has_enhancement(state, squad, "bringer-of-justice"):
		bonus += 1
	if _buff_active(state, squad, "titanic-duel") and _target_has_any_keyword(state, target_squad, ["MONSTER", "TITANIC", "WALKER"]):
		bonus += 1
	if _buff_active(state, squad, "steadfast-superiority"):
		bonus += 1
	if _buff_active(state, squad, "virtue-of-courage"):
		bonus += 1
	return clampi(bonus, 0, 2)

static func target_in_terrain_area(state: Dictionary, target_squad: int) -> bool:
	for model: int in _living_squad_models(state, target_squad):
		for area: Dictionary in Terrain.model_areas(state, model):
			if str(area.get("category", "")) != "legacy":
				return true
	return false

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _squad_has_enhancement(state, squad, "purgations-hand") and _on_line_squad(state, squad):
		return "ones"
	if _buff_active(state, squad, "strength-from-exile") and _squad_alone(state, squad):
		return "ones"
	if _buff_active(state, squad, "steadfast-superiority"):
		return "all"
	if _buff_active(state, squad, "titanic-duel"):
		return "none"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _squad_has_enhancement(state, squad, "purgations-hand") and _on_line_squad(state, squad):
		return "ones"
	if _buff_active(state, squad, "strength-from-exile") and _squad_alone(state, squad):
		return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	if _buff_active(state, squad, "titanic-duel") and _target_has_any_keyword(state, target_squad, ["MONSTER", "TITANIC", "WALKER"]):
		return 1
	return 0

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	if not state.get("squads", {}).has(target_squad):
		return 0
	if _buff_active(state, target_squad, "survivor-of-strife") and strength > toughness:
		return -1
	if _buff_active(state, target_squad, "lancebreaker") and strength > toughness:
		return -1
	return 0

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	if _buff_active(state, target_squad, "let-duty-be-your-shield"):
		return ap + 1
	return ap

static func move_bonus(state: Dictionary, squad: int) -> float:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0.0
	var bonus := 0.0
	if _buff_active(state, squad, "marshal-the-defence"):
		bonus += 3.0
	if _buff_active(state, squad, "ground-shaking-strides"):
		bonus += 2.0
	return bonus

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "driven-by-the-past")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "unstoppable-warrior")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "unstoppable-warrior")

static func toughness_bonus(state: Dictionary, squad: int) -> int:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	return 1 if _squad_has_enhancement(state, squad, "blessed-plate") else 0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	var squad := int(unit.get("squad", -1))
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	if _squad_has_enhancement(state, squad, "sanctuary"):
		return 5
	if not melee and _buff_active(state, squad, "rotate-ion-shields"):
		return 4
	return 0

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var squad := int(unit.get("squad", -1))
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return []
	var result: Array = []
	if has_detachment(state, owner, "freeblade-company"):
		result.append({"target": 6, "against": "any"})
	if _buff_active(state, squad, "courageous-stand"):
		result.append({"target": 6, "against": "any"})
	if _buff_active(state, squad, "omnissiahs-grace"):
		result.append({"target": 5, "against": "mortal"})
	return result

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if melee:
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	if _squad_has_enhancement(state, squad, "hunters-eye"):
		return true
	if _squad_has_enhancement(state, squad, "augury-halo") and _on_line_squad(state, squad):
		return true
	if has_detachment(state, owner, "throne-bonded-outriders") and _squad_has_keyword(state, squad, "ARMIGER"):
		return not _active_bondsman(state, squad).is_empty()
	return false

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var owner := int(unit.get("owner", -1))
	if not player_enabled(state, owner) or not has_detachment(state, owner, "gate-warden-lance"):
		return 0
	var squad := int(unit.get("squad", -1))
	if not _squad_has_keyword(state, squad, "ARMIGER"):
		return 0
	var rec := _active_bondsman(state, squad)
	if rec.is_empty():
		return 0
	var source_id := int(rec.get("source_model", -1))
	if not state.get("units", {}).has(source_id):
		return 0
	var source: Dictionary = state.units[source_id]
	if str(source.get("enhancement", source.get("enhancement_id", ""))) != "acquisitor-at-arms":
		return 0
	if not is_on_defensive_line(state, source_id) or _enemy_on_line(state, owner):
		return 0
	return int(source.get("objective_control", 0))

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not player_enabled(state, player):
		return 0
	if has_detachment(state, player, "gate-warden-lance") and stratagem_id == "crushing-impact" and _squad_has_enhancement(state, squad, "vengeful-tread"):
		return 1
	if has_detachment(state, player, "throne-bonded-outriders") and stratagem_id in ["fire-overwatch", "heroic-intervention"] and _squad_has_keyword(state, squad, "ARMIGER"):
		return 1 if _squad_has_enhancement(state, squad, "ancestral-overbleed") else 0
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return
	if not profile.has("keywords") or not profile["keywords"] is Dictionary:
		profile["keywords"] = {}
	var keywords: Dictionary = profile["keywords"]
	if melee:
		if _squad_has_enhancement(state, squad, "bringer-of-justice") and profile.get("attacks") is int:
			profile.attacks = int(profile.attacks) + 2
		if _buff_active(state, squad, "run-them-through"):
			keywords["lance"] = true
		if _buff_active(state, squad, "drive-them-out"):
			keywords["critical-hit-threshold"] = 5
		if _buff_active(state, squad, "titanic-duel"):
			pass
		if _squad_has_enhancement(state, squad, "pennant-of-silvered-fury") and not enhancement_expended(state, owner, "pennant-of-silvered-fury"):
			keywords["sustained-hits"] = maxi(2, int(keywords.get("sustained-hits", 0)))
	else:
		if _buff_active(state, squad, "vow-of-retribution"):
			keywords["lethal-hits"] = true
		if _buff_active(state, squad, "titanic-bombardment"):
			keywords["sustained-hits"] = maxi(2, int(keywords.get("sustained-hits", 0)))
		if _buff_active(state, squad, "foebreaker-firestorm"):
			keywords["ignore-blast"] = true
			if profile.get("attacks") is int and (bool(profile.get("blast", false)) or bool(keywords.get("blast", false))):
				profile.attacks = int(profile.attacks) + 1
		if _buff_active(state, squad, "point-blank-barrage"):
			keywords["point-blank-barrage"] = true
	if _buff_active(state, squad, "drive-them-out") and not melee:
		keywords["critical-hit-threshold"] = 5
	if against_the_horde_active(state, squad):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	for owner_var: Variant in state.imperial_knights.secondary.get("owners", []):
		var owner := int(owner_var)
		if not has_detachment(state, owner, "freeblade-company"):
			continue
		for model: Dictionary in state.get("units", {}).values():
			if int(model.get("owner", -1)) != owner or int(model.get("wounds", 0)) <= 0:
				continue
			if not is_imperial_knights_model(model):
				continue
			var max_w := int(model.get("max_wounds", model.get("wounds", 1)))
			model.wounds = mini(max_w, int(model.get("wounds", 0)) + 1)

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var secondary: Dictionary = state.imperial_knights.secondary
	for squad_key: Variant in secondary.buffs.keys():
		var buffs: Dictionary = secondary.buffs[squad_key]
		for buff_id: Variant in buffs.keys():
			var rec: Dictionary = buffs[buff_id]
			if str(rec.get("scope", "phase")) == "phase":
				buffs.erase(buff_id)

static func end_turn(state: Dictionary) -> void:
	end_command(state)

# ---------------------------------------------------------------------------
# Helpers used by hooks
# ---------------------------------------------------------------------------

static func _active_bondsman(state: Dictionary, squad: int) -> Dictionary:
	var rec: Variant = state.get("imperial_knights", {}).get("bondsman", {}).get(squad, {})
	return rec if rec is Dictionary else {}

static func _on_line_squad(state: Dictionary, squad: int) -> bool:
	for model: int in _living_squad_models(state, squad):
		if is_on_defensive_line(state, model):
			return true
	return false

static func _enemy_on_line(state: Dictionary, owner: int) -> bool:
	for model_id: int in state.get("units", {}):
		var unit: Dictionary = state.units[model_id]
		if int(unit.get("owner", -1)) == owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if is_on_defensive_line(state, model_id):
			return true
	return false

static func _squad_alone(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	for model: Dictionary in state.get("units", {}).values():
		if int(model.get("owner", -1)) != owner or int(model.get("wounds", 0)) <= 0:
			continue
		if int(model.get("squad", -1)) == squad:
			continue
		for own: int in _living_squad_models(state, squad):
			if Geometry.edge(model, state.units[own]) <= 9.0 + Terrain.EPSILON:
				return false
	return true

static func _target_has_any_keyword(state: Dictionary, squad: int, wanted: Array) -> bool:
	for model: int in _living_squad_models(state, squad):
		for keyword: Variant in wanted:
			if _model_has_keyword(state.units[model], str(keyword)):
				return true
	return false

# ---------------------------------------------------------------------------
# Stratagems
# ---------------------------------------------------------------------------

static func _phase_matches(required: String, phase: String) -> bool:
	if required == "any":
		return true
	if required == "shooting_or_fight":
		return phase in ["shooting", "fight"]
	return required == phase

static func can_use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not STRATAGEMS.has(stratagem_id):
		return "Unsupported Imperial Knights stratagem: " + stratagem_id
	var rec: Dictionary = STRATAGEMS[stratagem_id]
	if not player_enabled(state, player) or not has_detachment(state, player, str(rec.get("detachment", ""))):
		return "This stratagem belongs to another detachment."
	if not _phase_matches(str(rec.get("phase", "any")), _phase_key(state)):
		return "This stratagem is used in the %s phase." % str(rec.get("phase", "any"))
	if not state.get("squads", {}).has(squad):
		return "A friendly unit is required."
	return ""

static func activate_stratagem(state: Dictionary, player: int, stratagem_id: String, squad: int, params: Dictionary = {}) -> Dictionary:
	var err := can_use_stratagem(state, player, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var rec: Dictionary = STRATAGEMS[stratagem_id]
	var cost := int(rec.get("cost", 1))
	var discount := stratagem_cp_discount(state, player, squad, stratagem_id)
	cost = maxi(0, cost - discount)
	if not state.has("cp") or not state.cp is Dictionary:
		state.cp = {1: 0, 2: 0}
	if int(state.cp.get(player, 0)) < cost:
		return {"error": "Insufficient CP for " + str(rec.get("name", stratagem_id)) + "."}
	state.cp[player] = int(state.cp.get(player, 0)) - cost
	var transformed := {"error": "", "stratagem_id": stratagem_id, "cp_cost": cost}
	match stratagem_id:
		"courageous-stand":
			_set_buff(state, squad, "courageous-stand", "phase")
		"titanic-duel":
			_set_buff(state, squad, "titanic-duel", "phase")
		"moment-of-glory":
			transformed["consolidate_bonus"] = 3
		"heros-tread":
			var objective_index := int(params.get("objective_index", -1))
			transformed["objective_index"] = objective_index
			transformed["objective_control"] = 5
		"unstoppable-warrior":
			_set_buff(state, squad, "unstoppable-warrior", "turn")
		"driven-by-the-past":
			_set_buff(state, squad, "driven-by-the-past", "turn")
		"drive-them-out":
			_set_buff(state, squad, "drive-them-out", "phase")
		"lancebreaker":
			_set_buff(state, squad, "lancebreaker", "phase")
		"steadfast-superiority":
			_set_buff(state, squad, "steadfast-superiority", "phase")
		"marshal-the-defence":
			_set_buff(state, squad, "marshal-the-defence", "phase")
		"titanic-bombardment":
			_set_buff(state, squad, "titanic-bombardment", "phase")
		"fortress-of-intimidation":
			transformed["battle_shock"] = true
		"strength-from-exile":
			_set_buff(state, squad, "strength-from-exile", "phase")
		"noble-sacrifice":
			transformed["deadly_demise"] = 4
		"freeblade-company-full-tilt":
			transformed["advance_override"] = 9 if _squad_has_keyword(state, squad, "ARMIGER") else 6
		"point-blank-barrage":
			_set_buff(state, squad, "point-blank-barrage", "phase")
		"survivor-of-strife":
			_set_buff(state, squad, "survivor-of-strife", "phase")
		"flanking-manoeuvres":
			transformed["strategic_reserves"] = true
		"ground-shaking-strides":
			_set_buff(state, squad, "ground-shaking-strides", "phase")
		"foebreaker-firestorm":
			_set_buff(state, squad, "foebreaker-firestorm", "phase")
		"fire-shocked":
			transformed["battle_shock_modifier"] = -1
		"neural-lash":
			transformed["battle_shock_cleared"] = true
		"helm-conditioning":
			transformed["bondsman_range"] = 18
		"honoured-to-serve":
			transformed["action_allowed"] = true
		"omnissiahs-grace":
			_set_buff(state, squad, "omnissiahs-grace", "phase")
		"vengeance-of-the-machine-cult":
			var target := int(params.get("target_squad", -1))
			if state.get("squads", {}).has(target):
				var secondary := _ensure_state(state)
				secondary.marked[target] = {"owner": player}
				transformed["marked"] = target
		"in-the-shadow-of-giants":
			transformed["action_allowed"] = true
		"run-them-through":
			_set_buff(state, squad, "run-them-through", "phase")
		"thunderstomp":
			transformed["thunderstomp"] = true
		"full-tilt":
			transformed["move_bonus"] = 2
			transformed["advance_bonus"] = 2
		"vow-of-retribution":
			_set_buff(state, squad, "vow-of-retribution", "phase")
		"tactical-foil":
			transformed["normal_move_inches"] = 6
		"rotate-ion-shields":
			_set_buff(state, squad, "rotate-ion-shields", "phase")
		"virtue-of-courage":
			_set_buff(state, squad, "virtue-of-courage", "phase")
		"exemplars-wisdom":
			transformed["ap_bonus"] = 1
		"mantle-of-the-mentor":
			transformed["shoot_after_fallback"] = true
		"thin-their-ranks":
			transformed["rapid_fire_bonus"] = 1
		"let-duty-be-your-shield":
			_set_buff(state, squad, "let-duty-be-your-shield", "phase")
		"squires-of-the-hunt":
			transformed["strategic_reserves"] = true
	return transformed

static func marked_for(state: Dictionary, target_squad: int) -> bool:
	return not state.get("imperial_knights", {}).get("secondary", {}).get("marked", {}).get(target_squad, {}).is_empty()
