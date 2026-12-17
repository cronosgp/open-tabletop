extends RefCounted
## Dependency-free source checks for OC; avoids Morale/Objectives preload cycles.
const Detection = preload("res://scripts/edition_11/detection_rules.gd")
static func honour(state: Dictionary, squad: int) -> int:
 var unit_abilities: Dictionary = state.get("unit_abilities", {})
 if str(unit_abilities.get("implementation", "")) != Detection.ABILITY_IMPLEMENTATION_ID: return 0
 var units: Dictionary = state.get("units", {})
 for model_value: Variant in units.values():
  if not model_value is Dictionary: continue
  var model: Dictionary = model_value
  if int(model.get("squad", -1)) == squad and int(model.get("wounds", 0)) > 0 and bool(model.get("on_battlefield", true)) and str(model.get("definition_id", "")) == "40kdc:11e:adeptus-astartes:ancient": return 1
 return 0
