shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;
// Seedrift terrain biome shader.
// Blends the sampler-driven vertex colours into readable biome bands and fades
// micro-detail with distance so clipmap / cube-sphere LOD seams stay hidden.
// Mobile-safe: all blending happens in the vertex stage; the fragment stage only
// does cheap lambert lighting plus one emissive term.

// Tint multiplied over the vertex-colour biome palette.
uniform vec4 base_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// How hard adjacent biome palettes are separated (1 = soft, 8 = banded).
uniform float biome_blend_sharpness : hint_range(1.0, 8.0) = 2.0;
// Distance (metres) where detail fade begins / completes.
uniform float detail_fade_start : hint_range(0.0, 200.0) = 18.0;
uniform float detail_fade_end : hint_range(0.0, 400.0) = 46.0;
// Steepness at which terrain blends toward the rock palette.
uniform float slope_rock_start : hint_range(0.0, 1.0) = 0.55;
uniform vec4 rock_tint : source_color = vec4(0.09, 0.13, 0.16, 1.0);
// Bioluminescent emissive that strengthens at night.
uniform vec4 emissive_tint : source_color = vec4(0.10, 0.90, 0.80, 1.0);
uniform float emissive_strength : hint_range(0.0, 2.0) = 0.12;
// 0 = day, 1 = night. Driven by SeedriftPlanetaryWorld time-of-day.
uniform float night_glow : hint_range(0.0, 1.0) = 0.0;

varying float v_detail_fade;
varying float v_slope;

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dist = length(world_pos - CAMERA_POSITION_WORLD);
	v_detail_fade = 1.0 - smoothstep(detail_fade_start, detail_fade_end, dist);
	v_slope = 1.0 - clamp(NORMAL.y, 0.0, 1.0);
}

void fragment() {
	vec3 biome = COLOR.rgb;
	// Sharpen the biome blend so adjacent palettes read as distinct bands.
	biome = mix(vec3(dot(biome, vec3(0.3333))), biome, biome_blend_sharpness);
	vec3 rock = mix(biome, rock_tint.rgb, smoothstep(slope_rock_start, 1.0, v_slope));
	vec3 albedo = mix(base_tint.rgb, rock, v_detail_fade);
	ALBEDO = albedo;
	ROUGHNESS = 0.92;
	EMISSION = emissive_tint.rgb * emissive_strength * (0.35 + night_glow);
}
