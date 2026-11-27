shader_type spatial;

render_mode unshaded, cull_disabled, depth_draw_opaque, blend_add;

uniform vec3 pulse_origin = vec3(0.0);
uniform float pulse_radius = 0.0;
uniform float reveal_strength = 0.0;
uniform vec4 echo_color : source_color = vec4(0.05, 0.82, 1.0, 1.0);
uniform float reveal_width = 2.8;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float distance_to_origin = distance(world_position, pulse_origin);
	float behind_front = pulse_radius - distance_to_origin;
	float band = 1.0 - smoothstep(reveal_width * 0.45, reveal_width, behind_front);
	band *= 1.0 - smoothstep(0.0, reveal_width, max(behind_front, 0.0));
	float reached = 1.0 - step(pulse_radius + 0.35, distance_to_origin);
	float intensity = band * reached * reveal_strength;

	if (intensity <= 0.001) {
		discard;
	}

	float edge = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.2);
	ALBEDO = echo_color.rgb * 0.35;
	EMISSION = echo_color.rgb * (intensity * 2.2 + edge * intensity);
	ALPHA = clamp(intensity * 0.9 + edge * intensity * 0.35, 0.0, 0.95);
}
