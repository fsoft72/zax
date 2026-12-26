// Small procedural noise helpers shared by the ZAX shaders.

// Integer hashing: float hashes lose precision under fast-math and break noise continuity.
uint pcg(uint v) {
	uint state = v * 747796405u + 2891336453u;
	uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
	return (word >> 22u) ^ word;
}

// Hash of the integer cell containing `p`, in [0, 1].
float hash21(vec2 p) {
	ivec2 i = ivec2(floor(p));
	return float(pcg(uint(i.x) + pcg(uint(i.y)))) / 4294967295.0;
}

float hash31(vec3 p) {
	ivec3 i = ivec3(floor(p));
	return float(pcg(uint(i.x) + pcg(uint(i.y) + pcg(uint(i.z))))) / 4294967295.0;
}

// 2D value noise in [0, 1].
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
			mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

// 3D value noise in [0, 1].
float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec2 e = vec2(0.0, 1.0);
	float a = mix(mix(hash31(i), hash31(i + e.yxx), f.x), mix(hash31(i + e.xyx), hash31(i + e.yyx), f.x), f.y);
	float b = mix(mix(hash31(i + e.xxy), hash31(i + e.yxy), f.x), mix(hash31(i + e.xyy), hash31(i + e.yyy), f.x), f.y);
	return mix(a, b, f.z);
}

// Fractal noise, 4 octaves.
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6)) * p;
		a *= 0.5;
	}
	return v;
}
