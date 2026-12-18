extends RefCounted
## Purely visual PBR shader-material and theme palette registry for terrain and battle mats.
## Zero rules-engine dependencies; changing visual themes never alters battlefield_rules_hash.

const BATTLE_MAT_SHADER: Shader = preload("res://assets/shaders/battle_mat.gdshader")
const TERRAIN_SURFACE_SHADER: Shader = preload("res://assets/shaders/terrain_surface.gdshader")
const BEACON_GLOW_SHADER: Shader = preload("res://assets/shaders/beacon_glow.gdshader")

const BOARD_THEME_ORDER: Array[String] = [
	"ferrocrete_ruins",
	"tactical_slate",
	"ash_wastes",
	"desert_outpost",
	"tomb_world",
]

const BOARD_THEMES: Dictionary = {
	"ferrocrete_ruins": {
		"label": "Ferrocrete Ruins",
		"pattern_kind": 0,
		"base_color": Color("32383e"),
		"secondary_color": Color("444b52"),
		"grime_color": Color("1e2328"),
		"grid_color": Color("657b8c"),
		"major_grid_color": Color("8ea6b8"),
		"accent_vein_color": Color("82d6bc"),
		"frame_color": Color("1b2026"),
		"bracket_color": Color("9e844b"),
		"grid_opacity": 0.24,
		"roughness": 0.90,
		"grain_scale": 1.25,
		"detail_strength": 0.62,
		"default_visual_style": "imperial_stone",
	},
	"tactical_slate": {
		"label": "Tactical Slate",
		"pattern_kind": 1,
		"base_color": Color("283440"),
		"secondary_color": Color("354454"),
		"grime_color": Color("18212b"),
		"grid_color": Color("587794"),
		"major_grid_color": Color("82a5c7"),
		"accent_vein_color": Color("56c8e8"),
		"frame_color": Color("161d24"),
		"bracket_color": Color("768c9e"),
		"grid_opacity": 0.28,
		"roughness": 0.82,
		"grain_scale": 1.10,
		"detail_strength": 0.48,
		"default_visual_style": "forged_iron",
	},
	"ash_wastes": {
		"label": "Ash Wastes",
		"pattern_kind": 2,
		"base_color": Color("3b3632"),
		"secondary_color": Color("524a44"),
		"grime_color": Color("24201d"),
		"grid_color": Color("7d7369"),
		"major_grid_color": Color("a69889"),
		"accent_vein_color": Color("c7873b"),
		"frame_color": Color("1a1816"),
		"bracket_color": Color("8c7152"),
		"grid_opacity": 0.22,
		"roughness": 0.94,
		"grain_scale": 1.35,
		"detail_strength": 0.70,
		"default_visual_style": "ashen_ruin",
	},
	"desert_outpost": {
		"label": "Desert Outpost",
		"pattern_kind": 3,
		"base_color": Color("69543b"),
		"secondary_color": Color("856b4d"),
		"grime_color": Color("453625"),
		"grid_color": Color("9c8566"),
		"major_grid_color": Color("c7ad87"),
		"accent_vein_color": Color("c9a227"),
		"frame_color": Color("261f17"),
		"bracket_color": Color("b89342"),
		"grid_opacity": 0.22,
		"roughness": 0.93,
		"grain_scale": 1.20,
		"detail_strength": 0.65,
		"default_visual_style": "desert_sandstone",
	},
	"tomb_world": {
		"label": "Tomb World",
		"pattern_kind": 4,
		"base_color": Color("1e2b28"),
		"secondary_color": Color("2b3d39"),
		"grime_color": Color("111917"),
		"grid_color": Color("437367"),
		"major_grid_color": Color("60a392"),
		"accent_vein_color": Color("2ee098"),
		"frame_color": Color("0e1413"),
		"bracket_color": Color("42947b"),
		"grid_opacity": 0.24,
		"roughness": 0.70,
		"grain_scale": 1.05,
		"detail_strength": 0.58,
		"default_visual_style": "tomb_world",
	},
}

const VISUAL_STYLE_ORDER: Array[String] = [
	"imperial_stone",
	"forged_iron",
	"ashen_ruin",
	"desert_sandstone",
	"tomb_world",
	"sector_mechanicus",
]

const STYLE_PALETTES: Dictionary = {
	"imperial_stone": {
		"label": "Imperial Stone",
		"wall_primary": Color("7d868c"),
		"wall_secondary": Color("545c62"),
		"light_primary": Color("8e836f"),
		"light_secondary": Color("5f5648"),
		"mat_dense": Color("33443f"),
		"mat_light": Color("474032"),
		"mat_exposed": Color("3e3a33"),
		"deck_primary": Color("5a6369"),
		"deck_secondary": Color("383f44"),
		"stone_trim": Color("8a949a"),
		"metal_trim": Color("566269"),
		"brass_accent": Color("b89848"),
		"rubble": Color("6e6254"),
		"rusted_steel": Color("735244"),
	},
	"forged_iron": {
		"label": "Forged Iron",
		"wall_primary": Color("5e6870"),
		"wall_secondary": Color("3c434a"),
		"light_primary": Color("756b5d"),
		"light_secondary": Color("4a433b"),
		"mat_dense": Color("2d383d"),
		"mat_light": Color("40392e"),
		"mat_exposed": Color("36332f"),
		"deck_primary": Color("4c565e"),
		"deck_secondary": Color("2e353b"),
		"stone_trim": Color("5c676e"),
		"metal_trim": Color("414e57"),
		"brass_accent": Color("c7873b"),
		"rubble": Color("544a42"),
		"rusted_steel": Color("8a4d36"),
	},
	"ashen_ruin": {
		"label": "Ashen Ruin",
		"wall_primary": Color("636466"),
		"wall_secondary": Color("3e3f42"),
		"light_primary": Color("736d65"),
		"light_secondary": Color("4a4640"),
		"mat_dense": Color("2f3634"),
		"mat_light": Color("3d3831"),
		"mat_exposed": Color("35322f"),
		"deck_primary": Color("4f5357"),
		"deck_secondary": Color("323538"),
		"stone_trim": Color("6a6d70"),
		"metal_trim": Color("484c50"),
		"brass_accent": Color("9b8756"),
		"rubble": Color("4f4b47"),
		"rusted_steel": Color("614a44"),
	},
	"desert_sandstone": {
		"label": "Desert Sandstone",
		"wall_primary": Color("bfa886"),
		"wall_secondary": Color("8a7559"),
		"light_primary": Color("cfb793"),
		"light_secondary": Color("947f63"),
		"mat_dense": Color("5c5340"),
		"mat_light": Color("6e5e44"),
		"mat_exposed": Color("63533c"),
		"deck_primary": Color("857a68"),
		"deck_secondary": Color("595145"),
		"stone_trim": Color("c4ae8d"),
		"metal_trim": Color("857a68"),
		"brass_accent": Color("d4ab2c"),
		"rubble": Color("a38a66"),
		"rusted_steel": Color("8f6046"),
	},
	"tomb_world": {
		"label": "Tomb World",
		"wall_primary": Color("4e615c"),
		"wall_secondary": Color("2d3835"),
		"light_primary": Color("5d706a"),
		"light_secondary": Color("384541"),
		"mat_dense": Color("243832"),
		"mat_light": Color("32453e"),
		"mat_exposed": Color("2b3632"),
		"deck_primary": Color("465954"),
		"deck_secondary": Color("283330"),
		"stone_trim": Color("536b64"),
		"metal_trim": Color("62756f"),
		"brass_accent": Color("30de97"),
		"rubble": Color("454f4b"),
		"rusted_steel": Color("4c695e"),
	},
	"sector_mechanicus": {
		"label": "Sector Mechanicus",
		"wall_primary": Color("784d42"),
		"wall_secondary": Color("4a322d"),
		"light_primary": Color("85644c"),
		"light_secondary": Color("543f31"),
		"mat_dense": Color("333638"),
		"mat_light": Color("453930"),
		"mat_exposed": Color("3b342f"),
		"deck_primary": Color("5a5e63"),
		"deck_secondary": Color("373a3e"),
		"stone_trim": Color("706a65"),
		"metal_trim": Color("575c61"),
		"brass_accent": Color("cc9842"),
		"rubble": Color("5c4c43"),
		"rusted_steel": Color("8f4933"),
	},
}

static var _battle_mat_cache: Dictionary = {}
static var _terrain_mat_cache: Dictionary = {}
static var _unlit_mat_cache: Dictionary = {}
static var _pulse_mat_cache: Dictionary = {}
static var _standard_mat_cache: Dictionary = {}
static var _reduced_motion: bool = false


static func normalize_board_theme(theme_id: String) -> String:
	var cleaned := theme_id.strip_edges().to_lower()
	return cleaned if BOARD_THEMES.has(cleaned) else "ferrocrete_ruins"


static func normalize_visual_style(style_id: String) -> String:
	var cleaned := style_id.strip_edges().to_lower()
	return cleaned if STYLE_PALETTES.has(cleaned) else "imperial_stone"


static func board_theme_spec(theme_id: String) -> Dictionary:
	return BOARD_THEMES[normalize_board_theme(theme_id)]


static func style_palette(style_id: String) -> Dictionary:
	return STYLE_PALETTES[normalize_visual_style(style_id)]


## Deterministic cosmetic theme assignment for official 11e boards so each
## Force Disposition / deployment family feels visually distinct out of the box
## while remaining 100% overridable via board_theme or local visual settings.
static func official_board_cosmetics(board_id: String, deployment_map_id: String = "") -> Dictionary:
	var lower_id := board_id.to_lower()
	var theme := "ferrocrete_ruins"
	var style := "imperial_stone"
	if "purge-the-foe" in lower_id:
		theme = "ash_wastes"
		style = "ashen_ruin"
	elif "disruption" in lower_id:
		theme = "tactical_slate"
		style = "forged_iron"
	elif "reconnaissance" in lower_id:
		theme = "desert_outpost"
		style = "desert_sandstone"
	elif "priority-assets" in lower_id:
		theme = "tomb_world"
		style = "tomb_world"
	elif "take-and-hold" in lower_id or "skirmish" in lower_id:
		theme = "ferrocrete_ruins"
		style = "imperial_stone"
	elif not deployment_map_id.is_empty():
		match deployment_map_id:
			"search-and-destroy":
				theme = "ash_wastes"
				style = "ashen_ruin"
			"crucible-of-battle":
				theme = "desert_outpost"
				style = "desert_sandstone"
			"sweeping-engagement":
				theme = "tactical_slate"
				style = "forged_iron"
			"tipping-point":
				theme = "ferrocrete_ruins"
				style = "sector_mechanicus"
			_:
				theme = "ferrocrete_ruins"
				style = "imperial_stone"
	return {"board_theme": theme, "visual_style": style}


static func battle_mat_material(theme_id: String, board_size: Vector2, grid_opacity_override: float = -1.0) -> ShaderMaterial:
	var norm_id := normalize_board_theme(theme_id)
	var spec: Dictionary = BOARD_THEMES[norm_id]
	var resolved_grid := float(spec.get("grid_opacity", 0.24)) if grid_opacity_override < 0.0 else clampf(grid_opacity_override, 0.0, 1.0)
	var cache_key := "%s|%d|%d|%d" % [norm_id, roundi(board_size.x * 10.0), roundi(board_size.y * 10.0), roundi(resolved_grid * 100.0)]
	if _battle_mat_cache.has(cache_key):
		var cached: Variant = _battle_mat_cache[cache_key]
		if cached is ShaderMaterial:
			var typed_mat: ShaderMaterial = cached
			return typed_mat
	var mat := ShaderMaterial.new()
	mat.shader = BATTLE_MAT_SHADER
	mat.set_shader_parameter(&"base_color", spec.base_color)
	mat.set_shader_parameter(&"secondary_color", spec.secondary_color)
	mat.set_shader_parameter(&"grime_color", spec.grime_color)
	mat.set_shader_parameter(&"grid_color", spec.grid_color)
	mat.set_shader_parameter(&"major_grid_color", spec.major_grid_color)
	mat.set_shader_parameter(&"accent_vein_color", spec.accent_vein_color)
	mat.set_shader_parameter(&"grid_opacity", resolved_grid)
	mat.set_shader_parameter(&"mat_roughness", float(spec.roughness))
	mat.set_shader_parameter(&"grain_scale", float(spec.grain_scale))
	mat.set_shader_parameter(&"detail_strength", float(spec.detail_strength))
	mat.set_shader_parameter(&"board_size", board_size)
	mat.set_shader_parameter(&"pattern_kind", int(spec.pattern_kind))
	_battle_mat_cache[cache_key] = mat
	return mat


static func terrain_material(style_id: String, surface_kind: int, feature_category: String = "dense", state_flag: String = "") -> ShaderMaterial:
	var norm_style := normalize_visual_style(style_id)
	var norm_cat := feature_category.strip_edges().to_lower()
	var cache_key := "%s|%d|%s|%s" % [norm_style, surface_kind, norm_cat, state_flag]
	if _terrain_mat_cache.has(cache_key):
		var cached: Variant = _terrain_mat_cache[cache_key]
		if cached is ShaderMaterial:
			var typed_mat: ShaderMaterial = cached
			return typed_mat
	var pal: Dictionary = STYLE_PALETTES[norm_style]
	var primary: Color = pal.wall_primary
	var secondary: Color = pal.wall_secondary
	var accent: Color = pal.brass_accent
	var roughness := 0.88
	var metallic := 0.0
	var grime := 0.55
	var wear := 0.48
	match surface_kind:
		0:
			if norm_cat == "light":
				primary = pal.light_primary
				secondary = pal.light_secondary
			elif norm_cat == "exposed":
				primary = pal.rubble
				secondary = pal.mat_exposed
		1:
			primary = pal.deck_primary
			secondary = pal.deck_secondary
			roughness = 0.48
			metallic = 0.62
		2:
			var mat_col: Color = pal.mat_dense if norm_cat == "dense" else (pal.mat_light if norm_cat == "light" else pal.mat_exposed)
			primary = mat_col
			secondary = mat_col.darkened(0.28)
			roughness = 0.94
			grime = 0.40
		3:
			primary = pal.metal_trim
			secondary = pal.rusted_steel
			roughness = 0.46
			metallic = 0.72
		4:
			var rubble_col: Color = pal.rubble
			primary = rubble_col
			secondary = rubble_col.darkened(0.32)
			roughness = 0.95
			metallic = 0.02

	var mat := ShaderMaterial.new()
	mat.shader = TERRAIN_SURFACE_SHADER
	mat.set_shader_parameter(&"albedo_primary", primary)
	mat.set_shader_parameter(&"albedo_secondary", secondary)
	mat.set_shader_parameter(&"accent_tint", accent)
	mat.set_shader_parameter(&"base_roughness", roughness)
	mat.set_shader_parameter(&"base_metallic", metallic)
	mat.set_shader_parameter(&"grime_strength", grime)
	mat.set_shader_parameter(&"wear_strength", wear)
	mat.set_shader_parameter(&"surface_kind", surface_kind)
	if state_flag == "error":
		mat.set_shader_parameter(&"state_tint", Color("d94c42"))
		mat.set_shader_parameter(&"state_tint_mix", 0.58)
	elif state_flag == "selected":
		mat.set_shader_parameter(&"state_tint", Color("e8c547"))
		mat.set_shader_parameter(&"state_tint_mix", 0.30)
	else:
		mat.set_shader_parameter(&"state_tint_mix", 0.0)
	_terrain_mat_cache[cache_key] = mat
	return mat


static func prop_material(style_id: String, color_role: String, state_flag: String = "") -> Material:
	var norm_style := normalize_visual_style(style_id)
	var role := color_role.strip_edges().to_lower()
	if role in ["metal_trim", "rusted_steel", "brass_accent"]:
		var pal: Dictionary = STYLE_PALETTES[norm_style]
		var cache_key := "prop_pbr|%s|%s|%s" % [norm_style, role, state_flag]
		if _standard_mat_cache.has(cache_key):
			var cached_std: Variant = _standard_mat_cache[cache_key]
			if cached_std is StandardMaterial3D:
				var typed_std: StandardMaterial3D = cached_std
				return typed_std
		var base_col: Color = pal.get(role, pal.metal_trim)
		if state_flag == "error":
			base_col = base_col.lerp(Color("d94c42"), 0.55)
		elif state_flag == "selected":
			base_col = base_col.lerp(Color("e8c547"), 0.28)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = base_col
		mat.metallic = 0.84 if role == "brass_accent" else (0.72 if role == "metal_trim" else 0.42)
		mat.roughness = 0.34 if role == "brass_accent" else (0.46 if role == "metal_trim" else 0.72)
		if norm_style == "tomb_world" and role == "brass_accent":
			mat.emission_enabled = true
			mat.emission = base_col
			mat.emission_energy_multiplier = 0.45
		_standard_mat_cache[cache_key] = mat
		return mat
	var kind := 4 if role == "rubble" else 0
	return terrain_material(norm_style, kind, "dense", state_flag)


static func glow_material(color: Color, emission_energy: float = 0.85, alpha: float = 1.0) -> StandardMaterial3D:
	var key := "glow|%d|%d|%d" % [color.to_rgba32(), roundi(emission_energy * 100.0), roundi(alpha * 100.0)]
	if _unlit_mat_cache.has(key):
		var cached_unlit: Variant = _unlit_mat_cache[key]
		if cached_unlit is StandardMaterial3D:
			var typed_unlit: StandardMaterial3D = cached_unlit
			return typed_unlit
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, alpha)
	mat.roughness = 0.35
	mat.metallic = 0.2
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = emission_energy
	if alpha < 0.999:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_unlit_mat_cache[key] = mat
	return mat


static func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	for key: Variant in _pulse_mat_cache:
		var mat_var: Variant = _pulse_mat_cache[key]
		if mat_var is ShaderMaterial:
			var smat: ShaderMaterial = mat_var
			var base_amp := float(smat.get_meta(&"base_pulse_amplitude", 0.25))
			smat.set_shader_parameter(&"pulse_amplitude", 0.0 if enabled else base_amp)


static func pulse_glow_material(color: Color, emission_energy: float = 0.95, alpha: float = 0.92, pulse_speed: float = 2.4, pulse_amplitude: float = 0.25) -> ShaderMaterial:
	var key := "pulse|%d|%d|%d|%d|%d" % [
		color.to_rgba32(),
		roundi(emission_energy * 100.0),
		roundi(alpha * 100.0),
		roundi(pulse_speed * 100.0),
		roundi(pulse_amplitude * 100.0),
	]
	if _pulse_mat_cache.has(key):
		var cached_pulse: Variant = _pulse_mat_cache[key]
		if cached_pulse is ShaderMaterial:
			var typed_pulse: ShaderMaterial = cached_pulse
			return typed_pulse
	var mat := ShaderMaterial.new()
	mat.shader = BEACON_GLOW_SHADER
	mat.set_shader_parameter(&"glow_color", Color(color.r, color.g, color.b, 1.0))
	mat.set_shader_parameter(&"emission_energy", emission_energy)
	mat.set_shader_parameter(&"alpha_level", alpha)
	mat.set_shader_parameter(&"pulse_speed", pulse_speed)
	mat.set_shader_parameter(&"pulse_amplitude", 0.0 if _reduced_motion else pulse_amplitude)
	mat.set_meta(&"base_pulse_amplitude", pulse_amplitude)
	_pulse_mat_cache[key] = mat
	return mat
