shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 inside : source_color = vec3(0.60, 0.215, 0.075);
uniform vec3 front : source_color = vec3(0.50, 0.155, 0.05);
uniform vec3 outside : source_color = vec3(0.03, 0.16, 0.19);
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
float band(float d, float half_w) { float a = fwidth(d) + 0.0005; return 1.0 - smoothstep(half_w - a, half_w + a, abs(d)); }
void fragment() {
	vec2 a = abs(w.xz);
	float in_court = step(a.x, 4.5) * step(a.y, 9.0);
	vec3 c = mix(outside, mix(inside, front, step(a.y, 3.0)), in_court);
	float grain = noise(w.xz * vec2(9.0, 90.0)) * 0.5 + noise(w.xz * 260.0) * 0.5;
	c *= 0.90 + 0.16 * grain;
	float line = band(a.x - 4.475, 0.025) * step(a.y, 9.0);
	line = max(line, band(a.y - 8.975, 0.025) * step(a.x, 4.5));
	line = max(line, band(w.z, 0.025) * step(a.x, 4.5));
	line = max(line, band(a.y - 2.975, 0.025) * step(a.x, 4.5));
	line = max(line, band(a.y - 2.975, 0.025) * step(4.5, a.x) * step(a.x, 6.25) * step(fract((a.x - 4.7) / 0.35), 0.43));
	c = mix(c, vec3(0.93), line);
	ALBEDO = c;
	float scuff = noise(w.xz * 1.7) * 0.5 + noise(w.zx * 5.3 + 7.0) * 0.5;
	ROUGHNESS = 0.30 + 0.06 * scuff + 0.05 * grain;
	SPECULAR = 0.42;
}
