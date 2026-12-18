shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec3 albedo_primary : source_color = vec3(0.45, 0.48, 0.50);
uniform vec3 albedo_secondary : source_color = vec3(0.32, 0.35, 0.37);
uniform vec3 accent_tint : source_color = vec3(0.68, 0.55, 0.28);
uniform vec3 state_tint : source_color = vec3(0.90, 0.77, 0.28);
uniform float state_tint_mix : hint_range(0.0, 1.0) = 0.0;
uniform float base_roughness : hint_range(0.1, 1.0) = 0.86;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.0;
uniform float grime_strength : hint_range(0.0, 1.0) = 0.55;
uniform float wear_strength : hint_range(0.0, 1.0) = 0.45;
uniform int surface_kind = 0; // 0=stone_wall, 1=metal_deck, 2=area_mat, 3=industrial_metal, 4=rubble_ground

varying vec3 v_world_pos;
varying vec3 v_world_normal;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, u.x);
	float nx10 = mix(n010, n110, u.x);
	float nx01 = mix(n001, n101, u.x);
	float nx11 = mix(n011, n111, u.x);
	float nxy0 = mix(nx00, nx10, u.y);
	float nxy1 = mix(nx01, nx11, u.y);
	return mix(nxy0, nxy1, u.z);
}

float fbm3(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * noise3d(p);
		p = p * 2.07 + vec3(13.1, 7.7, 19.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wp = v_world_pos;
	vec3 wn = normalize(v_world_normal);
	float n_macro = fbm3(wp * 0.65);
	float n_fine = fbm3(wp * 3.2);
	float n_micro = noise3d(wp * 11.0);

	vec3 col = mix(albedo_secondary, albedo_primary, smoothstep(0.25, 0.78, n_macro));
	float rough = base_roughness + (n_fine - 0.5) * 0.12;
	float metal = base_metallic;

	if (surface_kind == 0) {
		// Stone / ferrocrete masonry wall: horizontal block courses & staggered vertical joints
		float course_coord = wp.y * 1.45;
		float course_idx = floor(course_coord);
		float course_f = abs(fract(course_coord) - 0.5);
		float h_coord = (wp.x + wp.z) * 0.75 + mod(course_idx, 2.0) * 0.5;
		float v_seam = abs(fract(h_coord) - 0.5);
		float mortar_h = 1.0 - smoothstep(0.42, 0.49, course_f);
		float mortar_v = 1.0 - smoothstep(0.45, 0.495, v_seam);
		float is_wall = 1.0 - smoothstep(0.65, 0.9, abs(wn.y));
		float mortar = clamp((1.0 - mortar_h * mortar_v) * is_wall, 0.0, 1.0);

		// Per-block subtle value variation
		float block_tone = hash31(vec3(floor(h_coord), course_idx, floor((wp.x - wp.z) * 0.3)));
		col *= 0.90 + block_tone * 0.18;
		col = mix(col, albedo_secondary * 0.68, mortar * 0.55);

		// Pitted weathering & micro grain
		col *= 0.91 + n_fine * 0.18;
		// Ground-contact grime near y = 0
		float ground_ao = 1.0 - smoothstep(0.0, 0.75, wp.y);
		col = mix(col, albedo_secondary * 0.48, ground_ao * grime_strength * 0.72);
		// Subtle highlight on top cap / upward surfaces
		float top_wear = smoothstep(0.55, 0.9, wn.y) * wear_strength;
		col = mix(col, albedo_primary * 1.18, top_wear * 0.45);
		rough = clamp(rough + mortar * 0.08, 0.4, 0.98);
	} else if (surface_kind == 1) {
		// Elevated metal deck / grating: diamond-plate & panel ribbing
		vec2 deck_uv = wp.xz * 2.5;
		vec2 cell = abs(fract(deck_uv) - 0.5);
		float plate_seam = 1.0 - smoothstep(0.44, 0.495, max(cell.x, cell.y));
		float tread = smoothstep(0.18, 0.32, abs(sin((wp.x + wp.z) * 14.0)) * abs(sin((wp.x - wp.z) * 14.0)));
		col = mix(col * 0.85, col * 1.12, tread * 0.45);
		col = mix(col, albedo_secondary * 0.55, (1.0 - plate_seam) * 0.5);
		// Subtle edge wear
		col = mix(col, accent_tint, smoothstep(0.65, 0.92, n_fine) * 0.18 * wear_strength);
		metal = max(base_metallic, 0.62);
		rough = clamp(0.44 + n_fine * 0.16, 0.25, 0.85);
	} else if (surface_kind == 2) {
		// Ground terrain area mat: subtle cracked ground / rubble scatter
		float crack = 1.0 - smoothstep(0.02, 0.09, abs(n_fine - 0.5));
		col = mix(col, albedo_secondary * 0.62, crack * 0.38);
		col *= 0.92 + n_micro * 0.16;
		rough = 0.94;
		metal = 0.0;
	} else if (surface_kind == 3) {
		// Industrial metal (pipes, generators, wrecked hulls, brass trims)
		float rib = sin((wp.x + wp.z) * 9.0 + wp.y * 6.0) * 0.5 + 0.5;
		float rust_mask = smoothstep(0.56, 0.82, n_macro) * grime_strength;
		col = mix(col * 0.88, col * 1.10, rib * 0.35);
		col = mix(col, accent_tint * 0.72, rust_mask * 0.45);
		metal = mix(max(base_metallic, 0.70), 0.25, rust_mask);
		rough = mix(0.42, 0.88, rust_mask);
	} else {
		// Rubble / debris cluster
		col = mix(albedo_secondary * 0.75, albedo_primary * 1.08, smoothstep(0.3, 0.75, n_fine));
		col *= 0.88 + n_micro * 0.24;
		rough = 0.95;
		metal = 0.02;
	}

	if (state_tint_mix > 0.001) {
		col = mix(col, state_tint, state_tint_mix);
	}

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.2, 0.98);
	METALLIC = clamp(metal, 0.0, 1.0);
	SPECULAR = 0.42;
}
