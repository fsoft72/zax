// Shared material of every Blender model. The look travels in vertex data:
// COLOR.rgb linear albedo, COLOR.a baked AO, UV = (metallic, roughness),
// UV2 = (emission strength, blink flag).
shader_type spatial;

#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/per_instance.gdshaderinc"

uniform float emission_scale = 1.0;
uniform vec3 rim_color : source_color = vec3(0.45, 0.62, 1.0);
uniform float rim_strength = 0.22;

// Darkens background scenery so the corridor keeps the focus.
PER_INSTANCE float shade = 1.0;
PER_INSTANCE float glow_boost = 1.0;
PER_INSTANCE vec3 tint = vec3(1.0);

varying vec3 model_pos;
varying float blink_offset;

void vertex() {
	model_pos = VERTEX;
	blink_offset = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.11;
}

void fragment() {
	float glow = UV2.x;
	float grime = vnoise3(model_pos * 5.0) * 0.6 + vnoise3(model_pos * 17.0) * 0.4;
	float lit = step(glow, 0.01);
	ALBEDO = COLOR.rgb * mix(0.74, 1.12, grime) * mix(0.05, 1.0, lit) * shade * tint;
	METALLIC = UV.x;
	ROUGHNESS = clamp(UV.y + (0.5 - grime) * 0.3, 0.05, 1.0);
	AO = COLOR.a;
	AO_LIGHT_AFFECT = 0.65;
	float blink = mix(1.0, 0.08 + smoothstep(0.55, 0.7, fract(TIME * 0.8 + blink_offset)), step(0.5, UV2.y));
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = COLOR.rgb * glow * blink * emission_scale * glow_boost * mix(0.5, 1.0, shade) + rim_color * fresnel * rim_strength * lit * COLOR.a * shade;
}
