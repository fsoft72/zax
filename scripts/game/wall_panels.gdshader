// Fortress wall: world-space armor panels with hazard stripes along the top edge.
shader_type spatial;

uniform vec3 base_color : source_color = vec3(0.36, 0.40, 0.50);
uniform vec3 dark_color : source_color = vec3(0.2, 0.22, 0.29);
uniform vec3 stripe_a : source_color = vec3(0.95, 0.72, 0.1);
uniform float wall_top = 8.2;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = vec2(world_pos.x + world_pos.z, world_pos.y);
	vec2 f = abs(fract(p / vec2(2.0, 1.4)) - 0.5);
	float seam = smoothstep(0.46, 0.49, max(f.x, f.y));
	vec3 col = mix(base_color, dark_color, seam);
	float band = step(wall_top - 0.45, world_pos.y);
	float stripes = step(0.5, fract((world_pos.x + world_pos.y + world_pos.z) * 0.9));
	col = mix(col, mix(stripe_a, dark_color, stripes), band);
	ALBEDO = col;
	ROUGHNESS = 0.75;
	METALLIC = 0.3;
}
