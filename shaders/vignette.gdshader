// Subtle lens vignette over the 3D view, under the HUD.
shader_type canvas_item;

uniform float strength = 0.42;

void fragment() {
	vec2 p = (UV - 0.5) * 1.35;
	COLOR = vec4(0.0, 0.005, 0.02, smoothstep(0.42, 1.0, length(p)) * strength);
}
