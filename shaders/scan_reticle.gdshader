shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
// Seedrift scan reticle shader.
// Additive ring with a progress sweep and tick marks, drawn on a billboard quad
// at the scan target. Mobile-safe: pure UV maths, no textures.

uniform vec4 ring_color : source_color = vec4(0.35, 1.0, 0.86, 1.0);
uniform float ring_radius : hint_range(0.0, 1.0) = 0.42;
uniform float ring_width : hint_range(0.0, 0.5) = 0.06;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float energy : hint_range(0.0, 4.0) = 1.6;
uniform float spin_speed : hint_range(0.0, 8.0) = 1.2;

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
	vec2 p = UV - vec2(0.5);
	float d = length(p);
	float ring = 1.0 - smoothstep(ring_width, ring_width * 1.6, abs(d - ring_radius));
	float angle = atan(p.y, p.x) / 6.2831853 + 0.5;
	float sweep = step(angle, progress);
	float tick = 0.5 + 0.5 * sin(angle * 48.0 + TIME * spin_speed);
	ALBEDO = ring_color.rgb * energy * ring * (0.35 + sweep * 0.65) * (0.7 + tick * 0.3);
	ALPHA = ring;
}
