shader_type spatial;

uniform vec4 charcoal : source_color = vec4(0.018, 0.023, 0.027, 1.0);
uniform vec4 bruised_oxide : source_color = vec4(0.052, 0.032, 0.035, 1.0);
uniform vec4 pale_scar : source_color = vec4(0.075, 0.061, 0.056, 1.0);
uniform float fiber_scale = 18.0;

float hash21(vec2 point) {
	point = fract(point * vec2(127.1, 311.7));
	point += dot(point, point + 19.19);
	return fract(point.x * point.y);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 local = fract(point);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}

void fragment() {
	vec2 fibers_uv = UV * vec2(fiber_scale * 0.7, fiber_scale * 2.4);
	float mottling = value_noise(fibers_uv * 0.42);
	float grain = value_noise(fibers_uv * vec2(1.7, 0.65));
	float scar = smoothstep(0.78, 0.91, value_noise(fibers_uv * vec2(0.65, 5.2)));
	vec3 hide_color = mix(charcoal.rgb, bruised_oxide.rgb, mottling * 0.58);
	hide_color *= 0.84 + grain * 0.28;
	ALBEDO = mix(hide_color, pale_scar.rgb, scar * 0.22);
	METALLIC = 0.015;
	ROUGHNESS = 0.94;
}
