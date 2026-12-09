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
	key_light.shadow_bias = 0.015 if shadow_distance > 30.0 else 0.005
	key_light.shadow_normal_bias = 0.9 if shadow_distance > 30.0 else 0.3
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
