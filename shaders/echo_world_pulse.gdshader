shader_type spatial;

render_mode unshaded, cull_disabled, depth_draw_always, blend_add;

uniform vec4 pulse_color : source_color = vec4(0.10, 0.78, 1.0, 1.0);
uniform float pulse_strength = 1.0;

void fragment() {
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.4);
	float alpha = fresnel * 0.38 * pulse_strength;
	ALBEDO = pulse_color.rgb;
	EMISSION = pulse_color.rgb * 3.0 * pulse_strength;
	ALPHA = alpha;
}
