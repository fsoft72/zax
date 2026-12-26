// Swirling energy core inside capsules.
shader_type spatial;
render_mode unshaded, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.6, 0.1);

void fragment() {
	float n = vnoise(vec2(UV.x * 10.0 + TIME * 1.5, UV.y * 4.0 - TIME * 2.0));
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = color * mix(1.0, 3.2, n * facing) + vec3(1.0) * pow(facing, 6.0) * n * 0.8;
}
