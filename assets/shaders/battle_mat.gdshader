shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 base_color : source_color = vec3(0.145, 0.165, 0.185);
uniform vec3 secondary_color : source_color = vec3(0.205, 0.220, 0.235);
uniform vec3 grime_color : source_color = vec3(0.085, 0.095, 0.105);
uniform vec3 grid_color : source_color = vec3(0.36, 0.46, 0.54);
uniform vec3 major_grid_color : source_color = vec3(0.52, 0.64, 0.72);
uniform vec3 accent_vein_color : source_color = vec3(0.12, 0.56, 0.44);
uniform float grid_opacity : hint_range(0.0, 1.0) = 0.24;
uniform float mat_roughness : hint_range(0.1, 1.0) = 0.90;
uniform float grain_scale : hint_range(0.1, 8.0) = 1.25;
uniform float detail_strength : hint_range(0.0, 1.0) = 0.55;
uniform vec2 board_size = vec2(60.0, 44.0);
uniform int pattern_kind = 0; // 0=ferrocrete, 1=slate, 2=ash_wastes, 3=desert_outpost, 4=tomb_world

varying vec3 v_world_pos;
varying vec3 v_world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * value_noise(p);
		p = p * 2.03 + vec2(17.1, 31.7);
		amp *= 0.5;
	}
	return v;
}

float sample_height(vec2 xz) {
	vec2 p = xz * grain_scale;
	float macro = fbm(p * 0.18);
	float micro = fbm(p * 1.15);
	float h = macro * 0.65 + micro * 0.35;
	if (pattern_kind == 0) {
		// Ferrocrete slab expansion seams every 12 inches
		vec2 seam = abs(fract(xz / 12.0 - 0.5) - 0.5);
		float joint = 1.0 - smoothstep(0.003, 0.014, min(seam.x, seam.y));
		h -= joint * 0.22;
	} else if (pattern_kind == 2 || pattern_kind == 3) {
		// Wind-sculpted ash/sand ripples
		float ripple = sin(xz.x * 0.95 + xz.y * 0.45 + macro * 4.5) * 0.5 + 0.5;
		h = mix(h, ripple, 0.32);
	} else if (pattern_kind == 4) {
		// Necron tomb-world stepped stone tiles (6" beveled squares)
		vec2 tile = abs(fract(xz / 6.0 - 0.5) - 0.5);
		float bevel = 1.0 - smoothstep(0.004, 0.025, min(tile.x, tile.y));
		h -= bevel * 0.28;
	}
	return h;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 xz = v_world_pos.xz;
	float macro = fbm(xz * grain_scale * 0.16);
	float mid = fbm(xz * grain_scale * 0.85);
	float fine = value_noise(xz * grain_scale * 4.5);

	vec3 col = mix(base_color, secondary_color, smoothstep(0.28, 0.74, macro));
	col = mix(col, grime_color, smoothstep(0.55, 0.88, mid) * detail_strength * 0.55);
	col *= 0.94 + fine * 0.12 * detail_strength;

	float rough = mat_roughness + (mid - 0.5) * 0.10 + (fine - 0.5) * 0.05;
	float metal = 0.0;

	if (pattern_kind == 0) {
		// Ferrocrete slab seams & subtle scorch variation
		vec2 seam = abs(fract(xz / 12.0 - 0.5) - 0.5);
		float joint = 1.0 - smoothstep(0.002, 0.011, min(seam.x, seam.y));
		col = mix(col, grime_color * 0.75, joint * 0.65);
	} else if (pattern_kind == 1) {
		// Tactical slate subtle brushed metallic weave
		vec2 panel = abs(fract(xz / 12.0 - 0.5) - 0.5);
		float seam = 1.0 - smoothstep(0.002, 0.008, min(panel.x, panel.y));
		col = mix(col, grime_color, seam * 0.45);
		metal = 0.08;
	} else if (pattern_kind == 2) {
		// Ash wastes: soot drifts & pale mineral dust
		float ash_drift = smoothstep(0.45, 0.82, fbm(xz * 0.22 + vec2(4.2, -2.8)));
		col = mix(col, secondary_color * 1.12, ash_drift * 0.45);
	} else if (pattern_kind == 3) {
		// Desert outpost: warm wind ripples & exposed stone strata
		float strata = smoothstep(0.55, 0.85, sin(xz.x * 0.7 + xz.y * 0.35 + macro * 4.0) * 0.5 + 0.5);
		col = mix(col, secondary_color, strata * 0.30);
	} else if (pattern_kind == 4) {
		// Tomb world: obsidian geometric tiles + subtle faint energy circuit seams
		vec2 tile = abs(fract(xz / 6.0 - 0.5) - 0.5);
		float groove = 1.0 - smoothstep(0.003, 0.016, min(tile.x, tile.y));
		float circuit_mask = smoothstep(0.62, 0.88, value_noise(floor(xz / 6.0) * 1.7 + vec2(3.1, 7.4)));
		col = mix(col, grime_color * 0.6, groove * 0.75);
		col = mix(col, accent_vein_color, groove * circuit_mask * 0.42);
		EMISSION = accent_vein_color * (groove * circuit_mask * 0.16);
		metal = 0.18;
		rough = clamp(rough - 0.12, 0.35, 0.95);
	}

	// Subtle outer-edge vignette inside the board bounds
	vec2 half_b = max(board_size * 0.5, vec2(1.0));
	vec2 edge_dist = (half_b - abs(xz)) / vec2(3.5);
	float vignette = clamp(min(edge_dist.x, edge_dist.y), 0.0, 1.0);
	col = mix(col * 0.78, col, smoothstep(0.0, 1.0, vignette));

	// Anti-aliased 1" and 6" world-space tactical grid on top face only
	if (v_world_normal.y > 0.75 && grid_opacity > 0.001) {
		vec2 fw1 = max(fwidth(xz), vec2(0.0005));
		vec2 d1 = abs(fract(xz - 0.5) - 0.5) / fw1;
		float line1 = 1.0 - clamp(min(d1.x, d1.y), 0.0, 1.0);

		vec2 xz6 = xz / 6.0;
		vec2 fw6 = max(fwidth(xz6), vec2(0.0005));
		vec2 d6 = abs(fract(xz6 - 0.5) - 0.5) / fw6;
		float line6 = 1.0 - clamp(min(d6.x, d6.y), 0.0, 1.0);

		// Center axes (X=0, Z=0) slightly crisper
		vec2 axis_d = abs(xz) / fw1;
		float axis_line = 1.0 - clamp(min(axis_d.x, axis_d.y), 0.0, 1.0);

		col = mix(col, grid_color, line1 * grid_opacity * 0.45);
		col = mix(col, major_grid_color, max(line6, axis_line * 0.9) * grid_opacity * 0.92);
	}

	// Analytic world-space micro-bump normal on top face
	if (v_world_normal.y > 0.75 && detail_strength > 0.01) {
		float eps = 0.04;
		float hc = sample_height(xz);
		float hx = sample_height(xz + vec2(eps, 0.0));
		float hz = sample_height(xz + vec2(0.0, eps));
		float bump = 0.16 * detail_strength;
		vec3 n_world = normalize(vec3((hc - hx) / eps * bump, 1.0, (hc - hz) / eps * bump));
		NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	}

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.25, 0.98);
	METALLIC = metal;
	SPECULAR = 0.35;
}
