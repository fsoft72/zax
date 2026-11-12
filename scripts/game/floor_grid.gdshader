// Fortress deck: world-space plating grid with faint glowing seams.
shader_type spatial;

uniform vec3 base_color : source_color = vec3(0.22, 0.25, 0.32);
uniform vec3 plate_color : source_color = vec3(0.28, 0.31, 0.39);
uniform vec3 line_color : source_color = vec3(0.13, 0.15, 0.2);
uniform vec3 glow_color : source_color = vec3(0.2, 0.7, 0.9);
uniform float cell = 2.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz / cell;
	vec2 f = abs(fract(p) - 0.5);
	float line = 1.0 - smoothstep(0.44, 0.48, max(f.x, f.y));
	vec2 big = abs(fract(world_pos.xz / (cell * 4.0)) - 0.5);
	float seam = smoothstep(0.485, 0.495, max(big.x, big.y));
	vec2 cid = floor(p);
	float checker = mod(cid.x + cid.y, 2.0);
	vec3 col = mix(base_color, plate_color, checker * 0.6);
	col = mix(line_color, col, line);
	// Side faces (cliff edges) get a darker tone.
	float top = step(0.5, NORMAL.y * 0.5 + 0.5);
	ALBEDO = mix(base_color * 0.45, col, top);
	EMISSION = glow_color * seam * 0.35 * top;
	ROUGHNESS = 0.8;
	METALLIC = 0.2;
}
