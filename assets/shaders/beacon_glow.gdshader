shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 glow_color : source_color = vec4(0.95, 0.87, 0.51, 1.0);
uniform float emission_energy : hint_range(0.0, 4.0) = 0.95;
uniform float alpha_level : hint_range(0.0, 1.0) = 0.92;
uniform float pulse_speed : hint_range(0.0, 12.0) = 2.4;
uniform float pulse_amplitude : hint_range(0.0, 0.75) = 0.25;

void fragment() {
	float wave = 1.0 + sin(TIME * pulse_speed) * pulse_amplitude;
	ALBEDO = glow_color.rgb;
	ROUGHNESS = 0.35;
	METALLIC = 0.2;
	EMISSION = glow_color.rgb * emission_energy * max(0.25, wave);
	ALPHA = alpha_level;
}
