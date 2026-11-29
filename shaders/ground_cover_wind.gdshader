shader_type spatial;
render_mode cull_disabled;

void vertex() {
	float blade_id = float(INSTANCE_ID);
	float phase = fract(blade_id * 0.6180339) * 6.2831853;
	float amplitude = 0.8 + fract(blade_id * 0.41421356) * 0.2;
	VERTEX.x += sin(TIME * 1.35 + phase) * VERTEX.y * 0.08 * amplitude;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
	EMISSION = COLOR.rgb * 0.035;
}
