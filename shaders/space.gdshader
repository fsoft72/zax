// Full-screen deep space backdrop: nebula, ringed planet and parallax stars.
shader_type spatial;
// Transparent pass on purpose: pixels covered by the fortress are rejected by the depth test.
// Starfield gives it the lowest render priority so every effect draws over it.
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

// Screen-space travel in screen heights.
uniform vec2 scroll = vec2(0.0);
uniform vec2 planet_pos = vec2(0.45, 0.1);
uniform float planet_radius = 0.42;

const vec3 SUN = vec3(-0.62, 0.62, 0.48);

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.0000001, 1.0);
}

// One layer of round stars.
vec3 stars(vec2 p, float density, float size) {
	vec2 cell = floor(p * density);
	vec2 f = fract(p * density) - 0.5;
	float h = hash21(cell);
	vec2 o = (vec2(hash21(cell + vec2(71.0, 5.0)), hash21(cell + vec2(33.0, 91.0))) - 0.5) * 0.7;
	float d = length(f - o);
	float mag = pow(hash21(cell + vec2(17.0, 43.0)), 6.0);
	float twinkle = 0.8 + 0.2 * sin(TIME * (1.0 + h * 3.0) + h * 40.0);
	vec3 tint = mix(vec3(0.65, 0.8, 1.0), vec3(1.0, 0.78, 0.55), step(0.7, h));
	return tint * smoothstep(size * (0.5 + mag), 0.0, d) * (0.18 + mag * 2.4) * twinkle * step(0.35, h);
}

void fragment() {
	float aspect = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec2 s = (SCREEN_UV - 0.5) * vec2(aspect, -1.0);

	// Domain-warped nebula.
	vec2 p = s * 1.5 + scroll * 0.12;
	vec2 w = vec2(fbm(p * 1.6 + 4.0), fbm(p * 1.6 + 19.0));
	float n = fbm(p * 1.9 + w * 1.7);
	float m = fbm(p * 1.1 - w * 1.2 + 31.0);
	float dust = fbm(p * 4.5 + w * 2.6 + 60.0);
	vec3 col = vec3(0.004, 0.006, 0.016);
	col += vec3(0.02, 0.085, 0.17) * smoothstep(0.4, 0.85, n) * 1.5;
	col += vec3(0.20, 0.035, 0.15) * smoothstep(0.45, 0.8, m) * smoothstep(0.35, 0.75, n) * 1.5;
	col += vec3(0.50, 0.17, 0.05) * smoothstep(0.62, 0.85, n * 0.6 + m * 0.5) * 0.8;
	col *= mix(0.28, 1.15, smoothstep(0.3, 0.7, dust));

	vec3 star = stars(s + scroll * 0.10, 30.0, 0.075) + stars(s + scroll * 0.20 + 5.0, 17.0, 0.055) + stars(s + scroll * 0.34 + 9.0, 9.0, 0.036) * 1.5;

	// Planet with banded clouds, terminator and thin atmosphere.
	vec2 q = (s - planet_pos) / planet_radius;
	float r = length(q);
	float px = 2.0 / (VIEWPORT_SIZE.y * planet_radius);
	vec3 sun = normalize(SUN);
	float body = smoothstep(1.0 + px, 1.0 - px, r);
	if (r < 1.0 + px) {
		vec3 nn = vec3(q, sqrt(max(1.0 - r * r, 0.0)));
		float lat = dot(nn, normalize(vec3(0.35, 1.0, 0.2)));
		float swirl = fbm(vec2(lat * 7.0, nn.x * 1.6 + TIME * 0.004) + fbm(nn.xy * 4.0) * 0.9);
		vec3 land = mix(vec3(0.10, 0.045, 0.05), vec3(0.62, 0.30, 0.16), swirl);
		land = mix(land, vec3(0.80, 0.58, 0.40), smoothstep(0.62, 0.78, fbm(vec2(lat * 16.0, nn.x * 2.2 + 8.0))));
		float light = smoothstep(-0.12, 0.85, dot(nn, sun));
		float rim = pow(1.0 - nn.z, 3.0);
		col = mix(col, land * light * 0.8 + vec3(0.25, 0.5, 0.9) * rim * smoothstep(-0.2, 0.5, dot(nn, sun)) * 0.8, body);
	}
	float halo = exp(-max(r - 1.0, 0.0) * 14.0) * (1.0 - body) * smoothstep(-0.3, 0.9, dot(normalize(vec3(q, 0.001)), sun));
	col += vec3(0.18, 0.4, 0.8) * halo * 0.5;

	// Ring: a tilted disc, hidden behind the upper half of the planet.
	vec2 t = mat2(vec2(0.92, 0.39), vec2(-0.39, 0.92)) * q;
	float rr = length(vec2(t.x, t.y * 4.2));
	float ring = smoothstep(1.35, 1.42, rr) * smoothstep(2.15, 2.05, rr) * (0.35 + 0.65 * vnoise(vec2(rr * 26.0, 1.0)));
	ring *= 1.0 - smoothstep(1.62, 1.65, rr) * smoothstep(1.72, 1.69, rr) * 0.85;
	ring *= mix(1.0, step(t.y, 0.0), body);
	col = mix(col, vec3(0.52, 0.42, 0.36) * 0.55, ring * 0.6);
	col += star * (1.0 - body) * (1.0 - ring * 0.6);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// The Compatibility tonemapper crushes dim colors: lift them to keep the nebula visible.
	col *= mix(2.6, 1.0, smoothstep(0.0, 0.6, max(col.r, max(col.g, col.b))));
#endif
	ALBEDO = col;
}
