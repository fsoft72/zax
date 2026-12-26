// Laser barrier sheet: hexagonal field with rising scan bands. World-space so
// neighbouring blocks line up.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.16, 0.72);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Distance to the nearest hexagon edge (0 on the edge).
float hex_edge(vec2 p) {
	const vec2 S = vec2(1.0, 1.7320508);
	vec2 a = mod(p, S) - S * 0.5;
	vec2 b = mod(p - S * 0.5, S) - S * 0.5;
	vec2 g = abs(dot(a, a) < dot(b, b) ? a : b);
	return 0.5 - max(g.x, dot(g, normalize(S)));
}

void fragment() {
	vec2 p = world_pos.xy;
	float e = smoothstep(0.07, 0.0, hex_edge(p * 1.5));
	float n = fbm(p * 0.9 + vec2(0.0, -TIME * 0.8));
	float scan = pow(0.5 + 0.5 * sin(p.y * 2.2 - TIME * 5.0), 8.0);
	ALBEDO = color * (0.07 + n * 0.14 + e * (0.16 + n * 0.5) + scan * 0.16);
}
