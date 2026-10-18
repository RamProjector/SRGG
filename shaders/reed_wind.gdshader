shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// Seedrift veil-reed wind shader.
// Sways only the upper part of the reed so the base stays planted, and tints
// the tip toward the bioluminescent glow colour. Mobile-safe: vertex-only motion.

uniform vec4 base_color : source_color = vec4(0.08, 0.46, 0.42, 1.0);
uniform vec4 tip_color : source_color = vec4(0.18, 0.95, 0.76, 1.0);
uniform float wind_strength : hint_range(0.0, 1.0) = 0.18;
uniform float wind_speed : hint_range(0.0, 6.0) = 1.6;
uniform float wind_frequency : hint_range(0.0, 4.0) = 0.7;
uniform float height_falloff : hint_range(0.1, 4.0) = 1.4;
uniform float tip_glow : hint_range(0.0, 2.0) = 0.35;

void vertex() {
	float h = clamp(VERTEX.y, 0.0, 1.0);
	float sway = sin(TIME * wind_speed + VERTEX.x * wind_frequency + VERTEX.z * wind_frequency)
		* wind_strength * pow(h, height_falloff);
	VERTEX.x += sway;
	VERTEX.z += sway * 0.6;
}

void fragment() {
	float h = clamp(UV.y, 0.0, 1.0);
	ALBEDO = mix(base_color.rgb, tip_color.rgb, h);
	ROUGHNESS = 0.6;
	EMISSION = tip_color.rgb * tip_glow * h;
}
