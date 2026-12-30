shader_type spatial;
render_mode cull_disabled;
uniform vec2 size = vec2(9.5, 1.0);
uniform float push = 0.0;
uniform vec2 push_at = vec2(0.0);
varying vec2 m;
void vertex() {
	m = UV * size;
	vec2 d = vec2(VERTEX.x - push_at.x, VERTEX.y - push_at.y);
	VERTEX.z += push * exp(-dot(d, d) * 1.4) * sin(UV.y * 3.14159) + 0.015 * sin(TIME * 0.9 + UV.x * 9.0) * (1.0 - UV.y) * UV.y;
}
void fragment() {
	vec2 g = abs(fract(m / 0.10) - 0.5) * 0.10;
	vec2 fw = fwidth(m) + 0.0004;
	vec2 l = 1.0 - smoothstep(vec2(0.0025) - fw * 0.5, vec2(0.0025) + fw, 0.05 - g);
	float mesh = max(l.x, l.y) * clamp(0.005 / max(fw.x, 0.0001) * 0.8, 0.22, 1.0);
	float top = 1.0 - step(0.07, m.y), low = step(size.y - 0.05, m.y);
	float tape = max(max(top, low), step(size.x * 0.5 - 0.05, abs(m.x - size.x * 0.5)));
	ALBEDO = mix(vec3(0.03), vec3(0.9), tape);
	ALPHA = max(mesh, tape);
	ROUGHNESS = 0.9;
}
