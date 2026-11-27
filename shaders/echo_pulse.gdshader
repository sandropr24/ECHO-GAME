shader_type canvas_item;

uniform vec4 pulse_color : source_color = vec4(0.48, 0.78, 1.0, 1.0);
uniform float thickness = 0.008;
uniform float pulse_radius = 0.30;

void fragment() {
	vec2 uv = (UV - vec2(0.5)) * vec2(1.0, 0.75);
	float radius = length(uv);
	float ring = 1.0 - smoothstep(thickness, thickness + 0.018, abs(radius - pulse_radius));
	float wake = 1.0 - smoothstep(pulse_radius - 0.12, pulse_radius, radius);
	COLOR = vec4(pulse_color.rgb, ring * pulse_color.a * 0.9 + wake * pulse_color.a * 0.035);
}
