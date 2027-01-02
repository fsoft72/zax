// Fortress wall: Blender-baked armour, hazard band on the top edge and around the gap.
shader_type spatial;

#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/per_instance.gdshaderinc"

uniform sampler2D wall_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_mask : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 dark_color : source_color = vec3(0.14, 0.165, 0.215);
uniform vec3 light_color : source_color = vec3(0.40, 0.45, 0.545);
uniform vec3 hazard_color : source_color = vec3(0.93, 0.62, 0.06);
uniform float wall_top = 8.2;
// Gap rectangle (x_min, y_min, x_max, y_max).
PER_INSTANCE vec4 gap = vec4(-3.0, 2.0, 3.0, 4.5);

const float TILE = 8.0;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 n = world_normal;
	vec3 u_axis;
	vec3 v_axis = vec3(0.0, 1.0, 0.0);
	if (abs(n.y) > 0.5) {
		u_axis = vec3(1.0, 0.0, 0.0);
		v_axis = vec3(0.0, 0.0, -n.y);
	} else {
		u_axis = cross(v_axis, n);
	}
	vec2 uv = vec2(dot(world_pos, u_axis), dot(world_pos, v_axis)) / TILE;
	uv.y = -uv.y;
	vec2 nxy = texture(wall_normal, uv).xy * 2.0 - 1.0;
	vec3 mask = texture(wall_mask, uv).rgb;
	float nz = sqrt(max(1.0 - dot(nxy, nxy), 0.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(u_axis * nxy.x + v_axis * nxy.y + n * nz, 0.0)).xyz);

	float dirt = fbm(vec2(world_pos.x + world_pos.z, world_pos.y * 0.45) * 0.8);
	vec3 col = mix(dark_color, light_color, mask.r) * mix(0.7, 1.2, dirt);
	col *= mix(0.6, 1.0, smoothstep(0.0, 2.2, world_pos.y));

	// Hazard paint along the top edge and framing the opening.
	vec2 c = (gap.xy + gap.zw) * 0.5;
	vec2 d = abs(world_pos.xy - c) - (gap.zw - gap.xy) * 0.5;
	float frame = step(max(d.x, d.y), 0.42) * step(abs(n.y), 0.5);
	float top = step(wall_top - 0.4, world_pos.y);
	float stripes = smoothstep(-0.08, 0.08, sin((world_pos.x + world_pos.y + world_pos.z) * 5.6));
	float worn = smoothstep(0.2, 0.42, vnoise(world_pos.xy * 6.0) * 0.6 + vnoise(world_pos.xy * 15.0 + world_pos.z) * 0.4);
	col = mix(col, mix(vec3(0.02), hazard_color, stripes), clamp(frame + top, 0.0, 1.0) * mix(0.55, 1.0, worn));

	ALBEDO = col;
	METALLIC = mix(0.25, 0.7, mask.b);
	ROUGHNESS = clamp(mix(0.6, 0.4, mask.b) + (dirt - 0.5) * 0.3, 0.2, 1.0);
	AO = texture(wall_ao, uv).r;
	AO_LIGHT_AFFECT = 0.7;
	EMISSION = vec3(1.0, 0.5, 0.12) * mask.g * 2.6;
}
