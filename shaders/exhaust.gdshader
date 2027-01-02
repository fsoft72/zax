// Engine plume on a cone: UV.y runs from nozzle (0) to tip (1).
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/per_instance.gdshaderinc"

PER_INSTANCE vec3 color : source_color = vec3(0.2, 0.75, 1.0);
PER_INSTANCE float power = 1.0;

varying float along;

void vertex() {
	along = UV.y;
	float flicker = 0.85 + 0.25 * vnoise(vec2(TIME * 34.0, MODEL_MATRIX[3].x));
	VERTEX.z *= flicker * power;
}

void fragment() {
	float facing = clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	// MSAA extrapolates varyings past the edge: a negative pow() base would give NaN.
	float rest = clamp(1.0 - along, 0.0, 1.0);
	float n = vnoise(vec2(UV.x * 8.0, along * 5.0 - TIME * 16.0));
	float body = pow(rest, 1.6) * mix(0.6, 1.2, n) * pow(facing, 1.4);
	float core = pow(rest, 5.0) * pow(facing, 3.0);
	ALBEDO = color * body * 2.2 + mix(color, vec3(1.0), 0.6) * core * 1.6;
}
