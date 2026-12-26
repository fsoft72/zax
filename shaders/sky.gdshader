// Studio-like light environment, used only for ambient light and metal reflections.
shader_type sky;

void sky() {
	float up = EYEDIR.y;
	vec3 col = mix(vec3(0.02, 0.028, 0.055), vec3(0.10, 0.15, 0.26), smoothstep(-0.4, 0.9, up));
	col += vec3(1.0, 0.96, 0.9) * smoothstep(0.86, 0.97, up) * 1.6;
	float cool = smoothstep(0.75, 0.96, dot(EYEDIR, normalize(vec3(-0.5, 0.35, 0.8))));
	float warm = smoothstep(0.78, 0.97, dot(EYEDIR, normalize(vec3(0.9, 0.3, 0.1))));
	col += vec3(0.25, 0.55, 1.0) * cool * 1.4 + vec3(1.0, 0.5, 0.22) * warm * 1.3;
	COLOR = col;
}
