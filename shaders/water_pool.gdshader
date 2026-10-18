shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert, specular_disabled;
// Seedrift luminous pool shader.
// Gentle vertex ripples plus a fresnel-driven shallow/deep blend and a soft
// bioluminescent glow. Mobile-safe: one sine pair in the vertex stage.

uniform vec4 shallow_color : source_color = vec4(0.04, 0.42, 0.50, 0.72);
uniform vec4 deep_color : source_color = vec4(0.01, 0.12, 0.24, 0.90);
uniform vec4 glow_color : source_color = vec4(0.02, 0.75, 0.85, 1.0);
uniform float wave_speed : hint_range(0.0, 4.0) = 0.6;
uniform float wave_scale : hint_range(0.0, 8.0) = 2.5;
uniform float wave_height : hint_range(0.0, 0.5) = 0.06;
uniform float glow_energy : hint_range(0.0, 4.0) = 1.2;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;

void vertex() {
	float w = sin(VERTEX.x * wave_scale + TIME * wave_speed)
		* cos(VERTEX.z * wave_scale + TIME * wave_speed * 0.8);
	VERTEX.y += w * wave_height;
}

void fragment() {
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
	ALBEDO = mix(deep_color.rgb, shallow_color.rgb, fres);
	ALPHA = mix(deep_color.a, shallow_color.a, fres);
	ROUGHNESS = 0.12;
	EMISSION = glow_color.rgb * glow_energy * (0.4 + fres);
}
