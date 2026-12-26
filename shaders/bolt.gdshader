// Energy bolts: white-hot core with a saturated rim that feeds the glow pass.
shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 color : source_color = vec3(0.2, 0.8, 1.0);
uniform float energy = 5.0;
uniform float pulse_speed = 0.0;
// Hostile bolts: whiter core and a dark contour, readable on any background.
uniform float contour = 0.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float pulse = 1.0 + 0.35 * sin(TIME * pulse_speed) * step(0.01, pulse_speed);
	vec3 core = mix(color, vec3(1.0), mix(0.45, 1.0, contour)) * energy;
	vec3 body = mix(color * energy, core, pow(facing, mix(9.0, 11.0, contour))) * pulse;
	ALBEDO = body * mix(1.0, smoothstep(0.25, 0.5, facing), contour);
}
