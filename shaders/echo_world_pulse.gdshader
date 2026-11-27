shader_type spatial;

render_mode unshaded, cull_disabled, depth_draw_always, blend_add;

uniform vec4 pulse_color : source_color = vec4(0.10, 0.78, 1.0, 1.0);
uniform float pulse_strength = 1.0;
uniform vec3 pulse_origin = vec3(0.0);
uniform float pulse_radius = 0.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(1.0 - clamp(facing, 0.0, 1.0), 2.0);
	float radial_error = abs(distance(world_position, pulse_origin) - pulse_radius);
	float wavefront = 1.0 - smoothstep(0.0, 0.16, radial_error);
	float intensity = wavefront * pulse_strength;
	float alpha = intensity * (0.12 + fresnel * 0.42);
	ALBEDO = pulse_color.rgb;
	EMISSION = pulse_color.rgb * intensity * (0.85 + fresnel * 2.0);
	ALPHA = alpha;
}
