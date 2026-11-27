shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.20, 0.24, 0.26, 1.0);
uniform vec4 wear_color : source_color = vec4(0.075, 0.09, 0.10, 1.0);
uniform float pattern_scale = 18.0;
uniform float wear_amount = 0.22;
uniform float metallic_value = 0.55;
uniform float roughness_value = 0.68;
uniform float scratch_amount = 0.12;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = UV * pattern_scale;
	float broad_wear = value_noise(uv * 0.34);
	float fine_grain = value_noise(uv * 2.4);
	float scratches = smoothstep(0.91, 0.99, value_noise(vec2(UV.x * pattern_scale * 0.22, UV.y * pattern_scale * 8.0)));
	float wear_mask = smoothstep(0.34, 0.78, broad_wear + (fine_grain - 0.5) * 0.24);
	vec3 color = mix(base_color.rgb, wear_color.rgb, wear_mask * wear_amount);
	color *= 0.92 + fine_grain * 0.16;
	color = mix(color, wear_color.rgb * 0.78, scratches * scratch_amount);
	ALBEDO = color;
	METALLIC = metallic_value;
	ROUGHNESS = clamp(roughness_value + (fine_grain - 0.5) * 0.16 + wear_mask * 0.12, 0.18, 1.0);
}
