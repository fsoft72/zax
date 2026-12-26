// Billboard puff for explosions and smoke. Burns from white-hot to soot over its
// life (INSTANCE_CUSTOM.y). COLOR.rgb tints the fire, COLOR.a scales heat (0 = plain smoke).
shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec3 smoke_color : source_color = vec3(0.24, 0.235, 0.25);
uniform float smoke_density = 0.6;

varying float life;
varying float seed;
varying vec4 tint;

void vertex() {
	life = INSTANCE_CUSTOM.y;
	seed = fract(float(INSTANCE_ID) * 0.618 + MODEL_MATRIX[3].x * 0.13) * 40.0;
	tint = COLOR;
	float size = length(MODEL_MATRIX[0].xyz);
	float a = seed + INSTANCE_CUSTOM.x;
	vec2 v = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy * size;
	vec4 center = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0);
	// Pulled toward the camera so the puff never slices into the deck.
	POSITION = PROJECTION_MATRIX * (center + vec4(v, size * 1.2, 0.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float n = fbm(p * 1.7 + seed + vec2(0.0, life * 1.2));
	float detail = fbm(p * 4.0 - seed + life * 2.0);
	float shape = 1.0 - r + (n - 0.5) * 1.1 + (detail - 0.5) * 0.35;
	float mask = smoothstep(0.12 + life * 0.5, 0.45 + life * 0.65, shape);
	float heat = clamp((shape * 1.25 - life * 1.75) * tint.a, 0.0, 1.0);
	vec3 fire = tint.rgb * smoothstep(0.02, 0.45, heat) * 2.6;
	fire += mix(tint.rgb, vec3(1.0, 0.92, 0.75), 0.8) * smoothstep(0.4, 0.95, heat) * 4.0;
	float fade = 1.0 - smoothstep(0.55, 1.0, life);
	float soot = mask * fade * smoke_density;
	ALBEDO = smoke_color * (0.55 + n * 0.8) * soot + fire * mask * fade;
	ALPHA = clamp(soot + smoothstep(0.1, 0.5, heat) * mask * 0.5, 0.0, 1.0);
}
