shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_disabled;
// Seedrift dissolve shader.
// Used for scan/sample materialisation and structure placement. A cheap hash
// noise drives the clip threshold and a hot edge band. Mobile-safe: no textures.

uniform vec4 base_color : source_color = vec4(0.10, 0.30, 0.30, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.30, 0.0, 1.0);
uniform float dissolve_amount : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.0, 0.3) = 0.06;
uniform float noise_scale : hint_range(0.1, 20.0) = 6.0;
uniform float edge_energy : hint_range(0.0, 8.0) = 3.0;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void fragment() {
	float n = hash(floor(VERTEX * noise_scale));
	if (n - dissolve_amount < 0.0) {
		discard;
	}
	float edge = 1.0 - smoothstep(0.0, edge_width, n - dissolve_amount);
	ALBEDO = base_color.rgb;
	ROUGHNESS = 0.7;
	EMISSION = edge_color.rgb * edge * edge_energy;
}
