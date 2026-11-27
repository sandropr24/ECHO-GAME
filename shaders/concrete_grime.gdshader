shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.24, 0.26, 0.26, 1.0);
uniform vec4 stain_color : source_color = vec4(0.105, 0.12, 0.12, 1.0);
uniform float texture_scale = 30.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	float grime = noise(UV * texture_scale * 0.18);
	float grain = noise(UV * texture_scale);
	float flecks = smoothstep(0.82, 0.96, noise(UV * texture_scale * 2.1));
	float stain = smoothstep(0.24, 0.76, grime) * 0.46;
	ALBEDO = mix(base_color.rgb, stain_color.rgb, stain) * (0.82 + grain * 0.30);
	ALBEDO = mix(ALBEDO, stain_color.rgb * 0.68, flecks * 0.32);
	ROUGHNESS = 0.92;
}
