// Fortress deck: Blender-baked armour plating (random 90 degree turns per 8 m tile),
// painted lane markings and running lights. Side faces (cliffs) use the wall plating.
shader_type spatial;

#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/per_instance.gdshaderinc"

uniform sampler2D deck_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D deck_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D deck_mask : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_mask : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 dark_color : source_color = vec3(0.10, 0.118, 0.155);
uniform vec3 light_color : source_color = vec3(0.262, 0.295, 0.368);
uniform vec3 paint_color : source_color = vec3(0.80, 0.83, 0.88);
uniform vec3 hazard_color : source_color = vec3(0.93, 0.62, 0.06);

// Phase mood: plate tint and lamp color.
PER_INSTANCE vec3 tint = vec3(1.0);
PER_INSTANCE vec3 lamp_tint : source_color = vec3(0.2, 0.8, 1.0);

const float TILE = 8.0;
const float LANE = 6.7;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

// Anti-aliased band: 1 inside [a, b].
float band(float x, float a, float b, float aa) {
	return smoothstep(a - aa, a + aa, x) - smoothstep(b - aa, b + aa, x);
}

void fragment() {
	float aa = max(fwidth(world_pos.x), 0.002);
	if (world_normal.y > 0.5) {
		vec2 p = vec2(world_pos.x, -world_pos.z) / TILE;
		vec2 cell = floor(p);
		float turn = floor(hash21(cell + 37.0) * 4.0) * 1.5707963;
		mat2 rot = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
		vec2 uv = rot * (fract(p) - 0.5) + 0.5;
		uv.y = 1.0 - uv.y;
		vec2 dx = rot * dFdx(p);
		vec2 dy = rot * dFdy(p);
		dx.y = -dx.y;
		dy.y = -dy.y;
		vec2 nxy = textureGrad(deck_normal, uv, dx, dy).xy * 2.0 - 1.0;
		nxy *= 0.7;
		vec3 mask = textureGrad(deck_mask, uv, dx, dy).rgb;
		float ao = mix(1.0, textureGrad(deck_ao, uv, dx, dy).r, 0.6);
		// Compressed plate contrast keeps ship, shadows and shots in front.
		float tone = mix(0.55, mask.r, 0.6);
		nxy = transpose(rot) * nxy;
		float nz = sqrt(max(1.0 - dot(nxy, nxy), 0.0));
		NORMAL = normalize((VIEW_MATRIX * vec4(nxy.x, nz, -nxy.y, 0.0)).xyz);

		float ax = abs(world_pos.x);
		float dirt = fbm(world_pos.xz * 0.23);
		float scuff = vnoise(world_pos.xz * vec2(7.0, 1.6)) * 0.6 + vnoise(world_pos.xz * 13.0) * 0.4;
		vec3 col = mix(dark_color, light_color, tone) * mix(0.76, 1.14, dirt);
		col *= mix(0.85, 1.08, hash21(cell)) * tint;
		col *= mix(1.0, 0.62, smoothstep(8.5, 9.5, ax));

		// Painted markings, scuffed and broken by the plate grooves.
		float worn = smoothstep(0.28, 0.5, scuff) * smoothstep(0.12, 0.3, mask.r);
		float dash = band(fract(world_pos.z / 6.0), 0.2, 0.62, aa / 6.0);
		float center = band(ax, -1.0, 0.07, aa) * dash;
		float edge = band(ax, LANE, LANE + 0.09, aa);
		vec2 q = vec2(world_pos.x, fract(-world_pos.z / 40.0) * 40.0 - 20.0);
		float chev = band(q.y + abs(q.x) * 0.8, 1.2, 1.9, aa) + band(q.y + abs(q.x) * 0.8, 2.6, 3.3, aa);
		chev *= step(abs(q.x), 2.2);
		col = mix(col, paint_color * 0.42, clamp(center * 0.6 + edge + chev * 0.4, 0.0, 1.0) * worn);
		float hazard = band(ax, 7.0, 7.62, aa);
		float stripes = smoothstep(-0.06, 0.06, sin((world_pos.x * sign(world_pos.x) + world_pos.z) * 5.2));
		col = mix(col, mix(vec3(0.015), hazard_color * 0.6, stripes), hazard * mix(0.45, 1.0, worn));

		// Lights: plate status lamps plus running lights chasing along the lane edge.
		float lz = world_pos.z / 4.0;
		vec2 lamp = vec2(ax - (LANE - 0.32), (fract(lz) - 0.5) * 4.0);
		float bulb = smoothstep(0.1, 0.05, length(lamp));
		float pool = exp(-dot(lamp, lamp) * 2.2);
		float chase = 0.35 + 1.3 * pow(fract(floor(lz) * 0.125 + TIME * 0.9), 4.0);
		EMISSION = lamp_tint * (bulb * 3.5 + pool * 0.09) * chase;
		vec3 lamp_col = mix(lamp_tint, vec3(1.0, 0.35, 0.05), step(0.55, hash21(cell + 91.0)));
		EMISSION += lamp_col * mask.g * 2.4 * step(0.6, hash21(floor(world_pos.xz * 0.5) + 200.0));

		ALBEDO = col;
		METALLIC = mix(0.25, 0.75, mask.b);
		ROUGHNESS = clamp(mix(0.62, 0.38, mask.b) + (dirt - 0.5) * 0.35, 0.2, 1.0);
		AO = ao;
		AO_LIGHT_AFFECT = 0.75;
	} else {
		vec2 uv = abs(world_normal.z) > 0.5 ? vec2(world_pos.x * sign(world_normal.z), world_pos.y)
				: vec2(-world_pos.z * sign(world_normal.x), world_pos.y);
		uv = vec2(uv.x, -uv.y) / TILE;
		vec3 mask = texture(wall_mask, uv).rgb;
		ALBEDO = mix(dark_color, light_color, mask.r) * 0.55 * smoothstep(-7.0, 0.0, world_pos.y);
		METALLIC = 0.4;
		ROUGHNESS = 0.6;
		AO = texture(wall_ao, uv).r;
		EMISSION = vec3(1.0, 0.45, 0.1) * mask.g * 2.0;
	}
}
