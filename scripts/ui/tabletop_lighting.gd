class_name TabletopLighting
extends RefCounted
## Shared 3D studio/tabletop lighting, environment, and crisp SubViewport preview setup.
## Purely visual; never alters gameplay geometry, rules bases, or match state.

static func configure_board_environment(
	host: Node3D,
	cull_mask: int = -1,
	bg_color: Color = Color("172027"),
	shadow_distance: float = 120.0,
	enable_ssao: bool = true
) -> Dictionary:
	var key_light := DirectionalLight3D.new()
	key_light.name = "KeyLight"
	key_light.rotation_degrees = Vector3(-52.0, -32.0, 0.0)
	key_light.light_energy = 1.45
	key_light.light_color = Color("fffaf0")
	key_light.shadow_enabled = true
	key_light.shadow_bias = 0.012 if shadow_distance > 30.0 else 0.005
	key_light.shadow_normal_bias = 0.65 if shadow_distance > 30.0 else 0.3
	key_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	key_light.directional_shadow_max_distance = shadow_distance
	key_light.directional_shadow_blend_splits = true
	if cull_mask >= 0:
		key_light.light_cull_mask = cull_mask
	host.add_child(key_light)

	var fill_light := DirectionalLight3D.new()
	fill_light.name = "FillLight"
	fill_light.rotation_degrees = Vector3(-34.0, 68.0, 0.0)
	fill_light.light_energy = 0.45
	fill_light.light_color = Color("b6cde6")
	fill_light.shadow_enabled = false
	if cull_mask >= 0:
		fill_light.light_cull_mask = cull_mask
	host.add_child(fill_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.name = "RimLight"
	rim_light.rotation_degrees = Vector3(-24.0, 152.0, 0.0)
	rim_light.light_energy = 0.55
	rim_light.light_color = Color("eef4fc")
	rim_light.shadow_enabled = false
	if cull_mask >= 0:
		rim_light.light_cull_mask = cull_mask
	host.add_child(rim_light)

	var world_env := WorldEnvironment.new()
	world_env.name = "TabletopEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg_color

	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("6b8299")
	sky_mat.sky_horizon_color = Color("364654")
	sky_mat.ground_bottom_color = Color("182028")
	sky_mat.ground_horizon_color = Color("2a3642")
	sky_mat.sun_angle_max = 35.0
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.85
	env.ambient_light_energy = 0.6
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.08
	env.ssao_enabled = enable_ssao
	if enable_ssao:
		env.ssao_radius = 0.42
		env.ssao_intensity = 1.15
		env.ssao_power = 1.4
	world_env.environment = env
	host.add_child(world_env)

	return {
		"key_light": key_light,
		"fill_light": fill_light,
		"rim_light": rim_light,
		"world_environment": world_env,
	}

const BOARD_THEME_LIGHTING: Dictionary = {
	"ferrocrete_ruins": {
		"key_color": Color("fffaf0"),
		"key_energy": 1.45,
		"fill_color": Color("b6cde6"),
		"rim_color": Color("eef4fc"),
		"bg_color": Color("172027"),
		"sky_top": Color("6b8299"),
		"sky_horizon": Color("364654"),
		"ground_bottom": Color("182028"),
		"ground_horizon": Color("2a3642"),
	},
	"tactical_slate": {
		"key_color": Color("f5f9ff"),
		"key_energy": 1.42,
		"fill_color": Color("9fc4e8"),
		"rim_color": Color("ddeeff"),
		"bg_color": Color("141d26"),
		"sky_top": Color("5d7b99"),
		"sky_horizon": Color("2d3e50"),
		"ground_bottom": Color("131b24"),
		"ground_horizon": Color("243240"),
	},
	"ash_wastes": {
		"key_color": Color("f7efe2"),
		"key_energy": 1.40,
		"fill_color": Color("b8b2a6"),
		"rim_color": Color("ebe5d8"),
		"bg_color": Color("1b1a18"),
		"sky_top": Color("7d7870"),
		"sky_horizon": Color("47423c"),
		"ground_bottom": Color("1c1916"),
		"ground_horizon": Color("332e29"),
	},
	"desert_outpost": {
		"key_color": Color("fff2db"),
		"key_energy": 1.50,
		"fill_color": Color("c7c0b0"),
		"rim_color": Color("faeed9"),
		"bg_color": Color("1e1a15"),
		"sky_top": Color("8f816e"),
		"sky_horizon": Color("524637"),
		"ground_bottom": Color("211b14"),
		"ground_horizon": Color("3b3124"),
	},
	"tomb_world": {
		"key_color": Color("edf7f4"),
		"key_energy": 1.38,
		"fill_color": Color("82b8aa"),
		"rim_color": Color("cbeee4"),
		"bg_color": Color("101716"),
		"sky_top": Color("44665e"),
		"sky_horizon": Color("20332e"),
		"ground_bottom": Color("0f1715"),
		"ground_horizon": Color("1b2925"),
	},
}

static func apply_board_theme_lighting(rig: Dictionary, theme_id: String) -> void:
	if rig.is_empty():
		return
	var clean_id := theme_id.strip_edges().to_lower()
	var spec: Dictionary = BOARD_THEME_LIGHTING.get(clean_id, BOARD_THEME_LIGHTING["ferrocrete_ruins"])
	var key_val: Variant = rig.get("key_light", null)
	if key_val is DirectionalLight3D and is_instance_valid(key_val):
		var key_light: DirectionalLight3D = key_val
		key_light.light_color = spec.get("key_color", Color("fffaf0"))
		key_light.light_energy = float(spec.get("key_energy", 1.45))
	var fill_val: Variant = rig.get("fill_light", null)
	if fill_val is DirectionalLight3D and is_instance_valid(fill_val):
		var fill_light: DirectionalLight3D = fill_val
		fill_light.light_color = spec.get("fill_color", Color("b6cde6"))
	var rim_val: Variant = rig.get("rim_light", null)
	if rim_val is DirectionalLight3D and is_instance_valid(rim_val):
		var rim_light: DirectionalLight3D = rim_val
		rim_light.light_color = spec.get("rim_color", Color("eef4fc"))
	var env_node_val: Variant = rig.get("world_environment", null)
	if env_node_val is WorldEnvironment and is_instance_valid(env_node_val):
		var env_node: WorldEnvironment = env_node_val
		var env: Environment = env_node.environment
		if env != null:
			env.background_color = spec.get("bg_color", Color("172027"))
			if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
				var sky_mat: ProceduralSkyMaterial = env.sky.sky_material
				sky_mat.sky_top_color = spec.get("sky_top", Color("6b8299"))
				sky_mat.sky_horizon_color = spec.get("sky_horizon", Color("364654"))
				sky_mat.ground_bottom_color = spec.get("ground_bottom", Color("182028"))
				sky_mat.ground_horizon_color = spec.get("ground_horizon", Color("2a3642"))

static func attach_hi_dpi_preview(container: SubViewportContainer, viewport: SubViewport, supersample: float = 1.5) -> TextureRect:
	container.stretch = false
	container.clip_contents = true
	if viewport.get_parent() == container:
		container.remove_child(viewport)
	var display := TextureRect.new()
	display.name = "PreviewDisplay"
	display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_SCALE
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	container.add_child(display)
	display.add_child(viewport)
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.use_debanding = true
	var sync_callable := Callable(TabletopLighting, "_sync_preview_viewport").bind(
		weakref(container),
		weakref(viewport),
		weakref(display),
		supersample
	)
	container.resized.connect(sync_callable)
	container.tree_entered.connect(sync_callable)
	sync_callable.call_deferred()
	return display

static func _sync_preview_viewport(
	container_ref: WeakRef,
	viewport_ref: WeakRef,
	display_ref: WeakRef,
	supersample: float
) -> void:
	var container_obj: Variant = container_ref.get_ref()
	var viewport_obj: Variant = viewport_ref.get_ref()
	var display_obj: Variant = display_ref.get_ref()
	if container_obj == null or viewport_obj == null or display_obj == null:
		return
	if not is_instance_valid(container_obj) or not is_instance_valid(viewport_obj) or not is_instance_valid(display_obj):
		return
	var container := container_obj as SubViewportContainer
	var viewport := viewport_obj as SubViewport
	var display := display_obj as TextureRect
	if container == null or viewport == null or display == null:
		return
	var logical := container.size
	if logical.x < 16.0 or logical.y < 16.0:
		logical = container.custom_minimum_size
	var scale_factor := 1.0
	if container.is_inside_tree():
		var xform := container.get_viewport().get_final_transform()
		scale_factor = maxf(1.0, maxf(xform.x.length(), xform.y.length()))
	var target_w := clampi(roundi(logical.x * scale_factor * supersample), 256, 1536)
	var target_h := clampi(roundi(logical.y * scale_factor * supersample), 256, 1536)
	if viewport.size.x != target_w or viewport.size.y != target_h:
		viewport.size = Vector2i(target_w, target_h)
	if display.texture == null:
		display.texture = viewport.get_texture()
