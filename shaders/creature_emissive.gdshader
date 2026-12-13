shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_back;
// Seedrift creature / crystal emissive shader.
// Adds a pulsing bioluminescent core plus a fresnel rim so grazer antlers,
// lumen-moth wings and tideglass shards read against dark biomes.
// Mobile-safe: no texture fetches, no per-pixel loops.

uniform vec4 albedo_color : source_color = vec4(0.10, 0.30, 0.30, 1.0);
uniform vec4 emissive_color : source_color = vec4(0.10, 0.90, 0.80, 1.0);
uniform float emissive_energy : hint_range(0.0, 8.0) = 2.0;
uniform float rim_strength : hint_range(0.0, 4.0) = 1.2;
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float pulse_speed : hint_range(0.0, 8.0) = 1.5;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.25;
// 0 = day, 1 = night. Bioluminescence brightens after dusk.
uniform float night_boost : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_amount;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), rim_power);
	ALBEDO = albedo_color.rgb;
	ROUGHNESS = 0.45;
	EMISSION = emissive_color.rgb * emissive_energy * pulse * (0.6 + night_boost)
		+ emissive_color.rgb * rim * rim_strength;
}
