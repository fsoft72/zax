// Ground ring with four ticks marking the point right below the ship.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/per_instance.gdshaderinc"

PER_INSTANCE vec3 color : source_color = vec3(0.25, 0.85, 1.0);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ring = smoothstep(0.045, 0.02, abs(r - 0.82));
	float axis = min(abs(p.x), abs(p.y));
	float ticks = smoothstep(0.035, 0.015, axis) * step(0.6, r) * step(r, 0.97);
	float dot_mark = smoothstep(0.09, 0.05, r);
	ALBEDO = color * 1.5;
	ALPHA = clamp(ring + ticks + dot_mark, 0.0, 1.0) * 0.85;
}
