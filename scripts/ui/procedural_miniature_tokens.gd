extends RefCounted
## Upgraded procedural 3D miniature silhouettes (M12-B) for users without local ForceOrg.json meshes.
## Purely visual child overlays attached inside the footprint without altering rules base geometry.

const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")

static var _mesh_cache: Dictionary = {}

static func role_kind(unit_data: Dictionary) -> String:
	var keywords := str(unit_data.get("keywords", [])).to_upper()
	var def_id := str(unit_data.get("definition_id", unit_data.get("unit_id", ""))).to_lower()
	var fp_shape := str(unit_data.get("base_geometry", ""))
	if "VEHICLE" in keywords or "MONSTER" in keywords or "TITANIC" in keywords or fp_shape == "hull":
		return "vehicle"
	if "TERMINATOR" in keywords or "MEGA" in keywords or "terminat" in def_id:
		return "terminator"
	if "CHARACTER" in keywords or bool(unit_data.get("warlord", false)) or "captain" in def_id or "overlord" in def_id or "chaplain" in def_id or "warboss" in def_id:
		return "character"
	return "infantry"

static func model_role_kind(unit_data: Dictionary) -> String:
	var keywords := str(unit_data.get("keywords", [])).to_upper()
	var model_role := str(unit_data.get("model_role", "")).to_lower()
	for key: Variant in unit_data:
		var ks := str(key)
		if ks.ends_with("_role") and unit_data[key] is String and not str(unit_data[key]).is_empty():
			model_role += " " + str(unit_data[key]).to_lower()
	if "ancient" in model_role or "ANCIENT" in keywords:
		return "ancient"
	if "champion" in model_role or "CHAMPION" in keywords:
		return "champion"
	if "apothecary" in model_role or "medic" in model_role or "helix" in model_role or bool(unit_data.get("helix_gauntlet", false)):
		return "apothecary"
	if bool(unit_data.get("sergeant", false)) or "sergeant" in model_role or "pack_leader" in model_role or "pack-leader" in model_role:
		return "sergeant"
	if role_kind(unit_data) == "character":
		return "character"
	return ""


static func _weapon_signature(unit_data: Dictionary) -> String:
	var ranged := Array(_collect_weapon_names(unit_data, "ranged_weapons"))
	var melee := Array(_collect_weapon_names(unit_data, "melee_weapons"))
	ranged.sort()
	melee.sort()
	return "|".join(ranged) + "||" + "|".join(melee)


## Determine whether an imported miniature on the board should show a subtle
## tabletop base-rim marker (gold for Sergeant/Leader/Champion/Ancient, cyan
## for a Special/Heavy weapon bearer or specialist). Purely visual.
static func role_rim_spec(unit_data: Dictionary, squad_units: Array = []) -> Dictionary:
	var role := model_role_kind(unit_data)
	if role in ["sergeant", "champion", "ancient"]:
		return {"kind": role, "color": Color("e8bc62"), "label": role.capitalize()}
	if role == "apothecary":
		return {"kind": "specialist", "color": Color("56c8e8"), "label": "Apothecary"}
	if bool(unit_data.get("intercessor_grenade_launcher", false)) \
		or bool(unit_data.get("heavy_intercessor_bolter", false)) \
		or bool(unit_data.get("outrider_plasma_pistol", false)) \
		or bool(unit_data.get("invader_atv_multi_melta", false)):
		return {"kind": "special_weapon", "color": Color("56c8e8"), "label": "Special weapon"}
	if squad_units.size() > 1 and role != "character":
		var counts: Dictionary = {}
		for member_val: Variant in squad_units:
			if not member_val is Dictionary: continue
			var member: Dictionary = member_val
			if model_role_kind(member) in ["sergeant", "champion", "ancient", "character"]: continue
			var sig := _weapon_signature(member)
			counts[sig] = int(counts.get(sig, 0)) + 1
		if counts.size() > 1:
			var majority_sig := ""
			var majority_count := -1
			for sig: String in counts:
				var c := int(counts[sig])
				if c > majority_count:
					majority_count = c
					majority_sig = sig
			var my_sig := _weapon_signature(unit_data)
			if not my_sig.is_empty() and my_sig != majority_sig:
				return {"kind": "special_weapon", "color": Color("56c8e8"), "label": "Special weapon"}
	return {}

static func _collect_weapon_names(unit_data: Dictionary, category: String) -> PackedStringArray:
	var names: PackedStringArray = []
	for weapon: Variant in unit_data.get(category, []):
		if not weapon is Dictionary: continue
		if not str(weapon.get("name", "")).is_empty(): names.append(str(weapon.name).to_lower())
		if not str(weapon.get("id", "")).is_empty(): names.append(str(weapon.id).to_lower().replace("-", " "))
		for profile: Variant in weapon.get("profiles", {}).values():
			if profile is Dictionary and not str(profile.get("name", "")).is_empty():
				names.append(str(profile.name).to_lower())
	return names

static func weapon_visual_profile(unit_data: Dictionary) -> Dictionary:
	var ranged_names := _collect_weapon_names(unit_data, "ranged_weapons")
	var melee_names := _collect_weapon_names(unit_data, "melee_weapons")
	var ranged_joined := " | ".join(ranged_names)
	var melee_joined := " | ".join(melee_names)
	var combined := ranged_joined + " | " + melee_joined
	var def_id := str(unit_data.get("definition_id", unit_data.get("unit_id", ""))).to_lower()

	var ranged_kind := "none"
	if bool(unit_data.get("intercessor_grenade_launcher", false)) or "grenade launcher" in ranged_joined or "grenade-launcher" in ranged_joined:
		ranged_kind = "grenade_launcher"
	elif "sniper" in ranged_joined or "las fusil" in ranged_joined or ("eliminator" in def_id and "carbine" in ranged_joined):
		ranged_kind = "sniper"
	elif "plasma" in ranged_joined or "exterminator" in ranged_joined or "incinerator" in ranged_joined:
		ranged_kind = "plasma"
	elif "flamer" in ranged_joined or "melta" in ranged_joined or "pyrecannon" in ranged_joined or "flamestorm" in ranged_joined or "inferno" in ranged_joined:
		ranged_kind = "flamer_melta"
	elif "tesla" in ranged_joined:
		ranged_kind = "tesla"
	elif "gauss" in ranged_joined or "reaper" in ranged_joined or "flayer" in ranged_joined or "scalpel" in ranged_joined or "doomsday" in ranged_joined:
		ranged_kind = "gauss"
	elif "heavy bolter" in ranged_joined or "lascannon" in ranged_joined or "autocannon" in ranged_joined or "assault cannon" in ranged_joined or "missile" in ranged_joined or "lancer" in ranged_joined or "destroyer" in ranged_joined or "cannon" in ranged_joined:
		ranged_kind = "heavy"
	elif not ranged_names.is_empty():
		var only_pistol := true
		for rn: String in ranged_names:
			if "pistol" not in rn:
				only_pistol = false
				break
		ranged_kind = "pistol" if only_pistol else "rifle"

	var melee_kind := "none"
	if "hammer" in melee_joined or "crozius" in melee_joined or "maul" in melee_joined:
		melee_kind = "thunder_hammer"
	elif "claw" in melee_joined:
		melee_kind = "claws"
	elif "fist" in melee_joined or "gauntlet" in melee_joined:
		melee_kind = "power_fist"
	elif "power" in melee_joined or "relic" in melee_joined or "force" in melee_joined or "phase" in melee_joined or "voidblade" in melee_joined or "xenophase" in melee_joined or "halberd" in melee_joined or "glaive" in melee_joined:
		melee_kind = "power_weapon"
	elif "chainsword" in melee_joined or "eviscerator" in melee_joined or "chainblade" in melee_joined:
		melee_kind = "chainsword"

	var extra_wargear := str(unit_data.get("wargear", [])).to_lower() + " " + str(unit_data.get("equipment", [])).to_lower()
	var has_shield := bool(unit_data.get("storm_shield", false)) or bool(unit_data.get("bladeguard_storm_shield", false)) or "shield" in combined or "shield" in extra_wargear
	return {
		"ranged": ranged_kind,
		"melee": melee_kind,
		"shield": has_shield,
	}

static func build_silhouette(unit_data: Dictionary, player_color: Color, base_top_y: float, radius: float, hl: float, hw: float) -> Node3D:
	var kind := role_kind(unit_data)
	var role := model_role_kind(unit_data)
	var weapons := weapon_visual_profile(unit_data)
	var ranged_kind := str(weapons.ranged)
	var melee_kind := str(weapons.melee)
	var has_shield := bool(weapons.shield)

	var root := Node3D.new()
	root.name = "ProceduralSilhouette"
	root.set_meta("silhouette_kind", kind)
	root.set_meta("silhouette_role", role)
	root.set_meta("silhouette_ranged", ranged_kind)
	root.set_meta("silhouette_melee", melee_kind)
	root.set_meta("silhouette_shield", has_shield)

	var body_color := player_color.lerp(Color("d6dee5"), 0.12)
	var trim_color := Color("e8bc62") if kind == "character" or role in ["sergeant", "ancient", "champion"] else player_color.darkened(0.28)
	var metal_color := Color("8b98a6")
	var accent_color := Color("f0f4f8") if role == "apothecary" else player_color.lightened(0.24)
	var s := clampf(minf(hl, hw) if hw > 0.0 else radius, 0.25, 1.45)
	var keywords := str(unit_data.get("keywords", [])).to_upper()
	var def_id := str(unit_data.get("definition_id", unit_data.get("unit_id", ""))).to_lower()
	var is_walker := "WALKER" in keywords or "DREADNOUGHT" in keywords or "BATTLESUIT" in keywords or "dreadnought" in def_id or "warsuit" in def_id
	var is_mounted := "MOUNTED" in keywords or "BIKER" in keywords or "outrider" in def_id or "bike" in def_id or "atv" in def_id or "cavalry" in def_id
	var is_jump := "JUMP PACK" in keywords or ("INFANTRY" in keywords and "FLY" in keywords)

	match kind:
		"vehicle":
			if is_walker:
				var leg_l := _box_node(Vector3(0.22 * s, 0.34 * s, 0.20 * s), Vector3(-0.12 * s, base_top_y + 0.17 * s, -0.22 * s), trim_color)
				var leg_r := _box_node(Vector3(0.22 * s, 0.34 * s, 0.20 * s), Vector3(-0.12 * s, base_top_y + 0.17 * s, 0.22 * s), trim_color)
				var hull := _box_node(Vector3(0.56 * s, 0.44 * s, 0.56 * s), Vector3(0.0, base_top_y + 0.54 * s, 0.0), body_color)
				var cowl := _box_node(Vector3(0.30 * s, 0.22 * s, 0.34 * s), Vector3(0.14 * s, base_top_y + 0.64 * s, 0.0), accent_color)
				root.add_child(leg_l)
				root.add_child(leg_r)
				root.add_child(hull)
				root.add_child(cowl)
				_attach_ranged_weapon(root, ranged_kind, base_top_y + 0.52 * s, s, Vector3(0.26 * s, 0.0, 0.38 * s), metal_color)
				_attach_melee_weapon(root, melee_kind, base_top_y + 0.50 * s, s, Vector3(0.20 * s, 0.0, -0.38 * s), metal_color, trim_color)
			else:
				var chassis := _box_node(Vector3(hl * 1.45, 0.28 * s, hw * 1.3), Vector3(0.0, base_top_y + 0.14 * s, 0.0), body_color)
				var turret := _box_node(Vector3(hl * 0.68, 0.20 * s, hw * 0.72), Vector3(-hl * 0.08, base_top_y + 0.34 * s, 0.0), accent_color)
				var barrel_color := _ranged_accent_color(ranged_kind, metal_color)
				var barrel := _cyl_node(0.055 * s, 0.065 * s, hl * 0.82, Vector3(hl * 0.42, base_top_y + 0.35 * s, 0.0), barrel_color, Vector3(0.0, 0.0, -PI * 0.5))
				root.add_child(chassis)
				root.add_child(turret)
				root.add_child(barrel)
		"character":
			var torso := _cyl_node(0.22 * s, 0.27 * s, 0.56 * s, Vector3(0.0, base_top_y + 0.28 * s, 0.0), body_color)
			var halo := _box_node(Vector3(0.06 * s, 0.30 * s, 0.36 * s), Vector3(-0.14 * s, base_top_y + 0.62 * s, 0.0), trim_color)
			var crest := _cyl_node(0.11 * s, 0.13 * s, 0.18 * s, Vector3(0.0, base_top_y + 0.65 * s, 0.0), accent_color)
			root.add_child(torso)
			root.add_child(halo)
			root.add_child(crest)
			if is_jump:
				_attach_jump_pack(root, base_top_y, s, trim_color)
			_attach_ranged_weapon(root, ranged_kind, base_top_y + 0.32 * s, s, Vector3(0.20 * s, 0.0, 0.18 * s), metal_color)
			_attach_melee_weapon(root, melee_kind if melee_kind != "none" else "power_weapon", base_top_y + 0.40 * s, s, Vector3(0.18 * s, 0.0, -0.24 * s), metal_color, trim_color)
		"terminator":
			var armor := _box_node(Vector3(0.42 * s, 0.52 * s, 0.58 * s), Vector3(0.0, base_top_y + 0.26 * s, 0.0), body_color)
			var hood := _box_node(Vector3(0.26 * s, 0.20 * s, 0.42 * s), Vector3(0.0, base_top_y + 0.58 * s, 0.0), accent_color)
			root.add_child(armor)
			root.add_child(hood)
			_attach_ranged_weapon(root, ranged_kind if ranged_kind != "none" else "heavy", base_top_y + 0.34 * s, s, Vector3(0.24 * s, 0.0, 0.32 * s), metal_color)
			_attach_melee_weapon(root, melee_kind if melee_kind != "none" else "power_fist", base_top_y + 0.32 * s, s, Vector3(0.20 * s, 0.0, -0.34 * s), metal_color, trim_color)
		_:
			if is_mounted:
				var cycle := _box_node(Vector3(hl * 1.45, 0.22 * s, hw * 0.78), Vector3(0.0, base_top_y + 0.14 * s, 0.0), trim_color)
				var rider := _cyl_node(0.16 * s, 0.20 * s, 0.38 * s, Vector3(-0.08 * s, base_top_y + 0.42 * s, 0.0), body_color)
				var helm := _cyl_node(0.10 * s, 0.11 * s, 0.14 * s, Vector3(-0.06 * s, base_top_y + 0.67 * s, 0.0), accent_color)
				root.add_child(cycle)
				root.add_child(rider)
				root.add_child(helm)
				_attach_ranged_weapon(root, ranged_kind, base_top_y + 0.28 * s, s, Vector3(0.36 * s, 0.0, 0.14 * s), metal_color)
				_attach_melee_weapon(root, melee_kind, base_top_y + 0.46 * s, s, Vector3(0.08 * s, 0.0, -0.24 * s), metal_color, trim_color)
			else:
				var torso := _cyl_node(0.19 * s, 0.24 * s, 0.48 * s, Vector3(0.0, base_top_y + 0.24 * s, 0.0), body_color)
				var helm := _cyl_node(0.11 * s, 0.12 * s, 0.16 * s, Vector3(0.0, base_top_y + 0.56 * s, 0.0), accent_color)
				var pack := _box_node(Vector3(0.16 * s, 0.26 * s, 0.26 * s), Vector3(-0.18 * s, base_top_y + 0.30 * s, 0.0), trim_color)
				root.add_child(torso)
				root.add_child(helm)
				root.add_child(pack)
				if is_jump:
					_attach_jump_pack(root, base_top_y, s, trim_color)
				_attach_ranged_weapon(root, ranged_kind, base_top_y + 0.30 * s, s, Vector3(0.22 * s, 0.0, 0.16 * s), metal_color)
				_attach_melee_weapon(root, melee_kind, base_top_y + 0.34 * s, s, Vector3(0.16 * s, 0.0, -0.22 * s), metal_color, trim_color)

	if has_shield and kind != "vehicle":
		var shield := _box_node(Vector3(0.06 * s, 0.42 * s, 0.28 * s), Vector3(0.22 * s, base_top_y + 0.30 * s, -0.24 * s), Color("d7b96d"))
		var shield_face := _box_node(Vector3(0.07 * s, 0.34 * s, 0.20 * s), Vector3(0.23 * s, base_top_y + 0.30 * s, -0.24 * s), body_color)
		root.add_child(shield)
		root.add_child(shield_face)

	# Role-distinct heraldry accents
	if role == "ancient":
		var pole := _cyl_node(0.025 * s, 0.025 * s, 0.85 * s, Vector3(-0.18 * s, base_top_y + 0.72 * s, 0.0), metal_color)
		var pennant := _box_node(Vector3(0.04 * s, 0.38 * s, 0.26 * s), Vector3(-0.18 * s, base_top_y + 0.96 * s, 0.12 * s), Color("e8bc62"))
		root.add_child(pole)
		root.add_child(pennant)
	elif role == "sergeant" and kind != "character":
		var banner := _box_node(Vector3(0.04 * s, 0.24 * s, 0.16 * s), Vector3(-0.12 * s, base_top_y + 0.66 * s, 0.0), Color("e8bc62"))
		root.add_child(banner)
	elif role == "champion" and kind != "character":
		var crest := _box_node(Vector3(0.14 * s, 0.12 * s, 0.06 * s), Vector3(0.0, base_top_y + 0.68 * s, 0.0), Color("e8bc62"))
		root.add_child(crest)

	return root

static func _attach_jump_pack(root: Node3D, base_top_y: float, s: float, color: Color) -> void:
	for z_sign: float in [-1.0, 1.0]:
		var pod := _cyl_node(0.07 * s, 0.09 * s, 0.28 * s, Vector3(-0.22 * s, base_top_y + 0.38 * s, z_sign * 0.16 * s), color, Vector3(z_sign * 0.22, 0.0, 0.35))
		root.add_child(pod)

static func _ranged_accent_color(ranged_kind: String, metal_color: Color) -> Color:
	match ranged_kind:
		"plasma": return Color("49d6ff")
		"flamer_melta": return Color("f08a3c")
		"gauss": return Color("44e38c")
		"tesla": return Color("68f0e8")
		_: return metal_color

static func _attach_ranged_weapon(root: Node3D, ranged_kind: String, y: float, s: float, offset: Vector3, metal_color: Color) -> void:
	if ranged_kind == "none": return
	var pos := Vector3(offset.x, y, offset.z)
	match ranged_kind:
		"pistol":
			root.add_child(_box_node(Vector3(0.22 * s, 0.08 * s, 0.07 * s), pos, metal_color))
		"sniper":
			root.add_child(_box_node(Vector3(0.68 * s, 0.06 * s, 0.07 * s), pos + Vector3(0.12 * s, 0.0, 0.0), metal_color))
			root.add_child(_cyl_node(0.025 * s, 0.025 * s, 0.20 * s, pos + Vector3(0.05 * s, 0.06 * s, 0.0), Color("58b4e8"), Vector3(0.0, 0.0, -PI * 0.5)))
		"grenade_launcher":
			root.add_child(_box_node(Vector3(0.46 * s, 0.08 * s, 0.08 * s), pos, metal_color))
			root.add_child(_cyl_node(0.055 * s, 0.055 * s, 0.16 * s, pos + Vector3(0.06 * s, -0.06 * s, 0.0), Color("d7b96d"), Vector3(0.0, 0.0, -PI * 0.5)))
		"plasma":
			root.add_child(_box_node(Vector3(0.40 * s, 0.10 * s, 0.09 * s), pos, metal_color))
			root.add_child(_box_node(Vector3(0.22 * s, 0.06 * s, 0.10 * s), pos + Vector3(0.02 * s, 0.05 * s, 0.0), Color("49d6ff")))
		"flamer_melta":
			root.add_child(_box_node(Vector3(0.38 * s, 0.09 * s, 0.09 * s), pos, metal_color))
			root.add_child(_cyl_node(0.05 * s, 0.05 * s, 0.12 * s, pos + Vector3(0.20 * s, 0.0, 0.0), Color("f08a3c"), Vector3(0.0, 0.0, -PI * 0.5)))
		"gauss":
			root.add_child(_box_node(Vector3(0.46 * s, 0.07 * s, 0.08 * s), pos, metal_color))
			root.add_child(_cyl_node(0.03 * s, 0.03 * s, 0.30 * s, pos + Vector3(0.08 * s, 0.03 * s, 0.0), Color("44e38c"), Vector3(0.0, 0.0, -PI * 0.5)))
		"tesla":
			root.add_child(_box_node(Vector3(0.42 * s, 0.08 * s, 0.10 * s), pos, metal_color))
			root.add_child(_box_node(Vector3(0.14 * s, 0.14 * s, 0.14 * s), pos + Vector3(0.20 * s, 0.0, 0.0), Color("68f0e8")))
		"heavy":
			root.add_child(_box_node(Vector3(0.58 * s, 0.13 * s, 0.14 * s), pos + Vector3(0.08 * s, 0.0, 0.0), metal_color))
			root.add_child(_cyl_node(0.04 * s, 0.04 * s, 0.36 * s, pos + Vector3(0.26 * s, 0.02 * s, 0.0), Color("b7c3cf"), Vector3(0.0, 0.0, -PI * 0.5)))
		_:
			root.add_child(_box_node(Vector3(0.42 * s, 0.08 * s, 0.08 * s), pos, metal_color))

static func _attach_melee_weapon(root: Node3D, melee_kind: String, y: float, s: float, offset: Vector3, metal_color: Color, trim_color: Color) -> void:
	if melee_kind == "none": return
	var pos := Vector3(offset.x, y, offset.z)
	match melee_kind:
		"thunder_hammer":
			var haft := _cyl_node(0.025 * s, 0.025 * s, 0.52 * s, pos + Vector3(0.0, 0.12 * s, 0.0), metal_color, Vector3(0.25, 0.0, 0.0))
			var head := _box_node(Vector3(0.16 * s, 0.14 * s, 0.22 * s), pos + Vector3(0.02 * s, 0.34 * s, -0.06 * s), Color("70d6ff"))
			root.add_child(haft)
			root.add_child(head)
		"power_fist":
			root.add_child(_box_node(Vector3(0.22 * s, 0.18 * s, 0.18 * s), pos, trim_color))
		"claws":
			root.add_child(_box_node(Vector3(0.20 * s, 0.16 * s, 0.14 * s), pos, trim_color))
			root.add_child(_box_node(Vector3(0.28 * s, 0.04 * s, 0.12 * s), pos + Vector3(0.14 * s, 0.0, 0.0), Color("9fe4ff")))
		"power_weapon":
			var blade := _box_node(Vector3(0.05 * s, 0.48 * s, 0.08 * s), pos + Vector3(0.0, 0.16 * s, 0.0), Color("88e4ff"))
			blade.rotation.x = 0.25
			root.add_child(blade)
		"chainsword":
			var cs := _box_node(Vector3(0.06 * s, 0.44 * s, 0.09 * s), pos + Vector3(0.0, 0.14 * s, 0.0), Color("c45b4a"))
			cs.rotation.x = 0.25
			root.add_child(cs)

static func _box_node(sz: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var key := "box:%s" % var_to_str(sz.snapped(Vector3(0.01, 0.01, 0.01)))
	var mesh: BoxMesh
	if _mesh_cache.has(key):
		mesh = _mesh_cache[key]
	else:
		mesh = BoxMesh.new()
		mesh.size = sz
		_mesh_cache[key] = mesh
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = BoardPrimitives.material(color)
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return inst

static func _cyl_node(r_top: float, r_bot: float, h: float, pos: Vector3, color: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var key := "cyl:%.2f:%.2f:%.2f" % [r_top, r_bot, h]
	var mesh: CylinderMesh
	if _mesh_cache.has(key):
		mesh = _mesh_cache[key]
	else:
		mesh = CylinderMesh.new()
		mesh.top_radius = r_top
		mesh.bottom_radius = r_bot
		mesh.height = h
		mesh.radial_segments = 12
		_mesh_cache[key] = mesh
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.rotation = rot
	inst.material_override = BoardPrimitives.material(color)
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return inst
