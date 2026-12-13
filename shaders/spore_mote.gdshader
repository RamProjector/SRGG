shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
// Seedrift spore-mote shader.
// Soft additive billboard used by the pooled VFX manager for ambient spores and
// collect bursts. Mobile-safe: one radial falloff, no textures.

uniform vec4 mote_color : source_color = vec4(0.25, 0.08, 0.85, 1.0);
uniform float mote_energy : hint_range(0.0, 4.0) = 1.4;
uniform float softness : hint_range(0.0, 1.0) = 0.6;
uniform float flicker_speed : hint_range(0.0, 8.0) = 2.0;
uniform float flicker_amount : hint_range(0.0, 1.0) = 0.3;

void vertex() {
	// Billboard in the vertex stage (render_mode billboard is not available in
	// the GL Compatibility backend).
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]);
}

void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float alpha = 1.0 - smoothstep(1.0 - softness, 1.0, d);
	float flicker = 1.0 + sin(TIME * flicker_speed + UV.x * 6.0) * flicker_amount;
	ALBEDO = mote_color.rgb * mote_energy * flicker;
	ALPHA = alpha;
}
