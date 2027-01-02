// Soft four-point flare billboard for muzzle flashes, hits and explosion cores.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/per_instance.gdshaderinc"

PER_INSTANCE vec3 color : source_color = vec3(1.0, 0.8, 0.5);
PER_INSTANCE float intensity = 1.0;

// Pulled toward the camera so large flares never slice into the deck.
void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	vec4 center = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0);
	POSITION = PROJECTION_MATRIX * (center + vec4(VERTEX.xy * size, 0.6 + size * 1.2, 0.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float disc = pow(max(1.0 - r, 0.0), 3.0);
	float rays = max(1.0 - abs(p.x) * 14.0 - abs(p.y), 0.0) + max(1.0 - abs(p.y) * 14.0 - abs(p.x), 0.0);
	ALBEDO = (color * (disc * 2.2 + rays * 0.8) + vec3(1.0) * pow(disc, 3.0) * 2.5) * intensity;
}
