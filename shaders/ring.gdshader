// Expanding shockwave drawn on a flat quad. `age` runs 0..1.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/per_instance.gdshaderinc"

PER_INSTANCE vec3 color : source_color = vec3(1.0, 0.5, 0.15);
PER_INSTANCE float age = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float edge = 0.15 + 0.8 * age;
	float width = mix(0.14, 0.03, age);
	float n = vnoise(vec2(atan(p.y, p.x) * 6.0, age * 3.0));
	float front = smoothstep(edge - width, edge, r) * smoothstep(edge + 0.03, edge, r);
	ALBEDO = color * front * smoothstep(age * 0.75, age * 0.75 + 0.35, n) * pow(max(1.0 - age, 0.0), 1.6) * 2.6;
}
