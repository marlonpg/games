shader_type canvas_item;
render_mode unshaded;
// Molten iron: it glows from below, and plates of black crust swim on it. size: in pixels. now: ticks.
uniform vec2 size = vec2(100.0, 40.0);
uniform vec2 corner = vec2(0.0);
uniform float now = 0.0;
uniform float shallow = 0.0; // 1: a thin layer on the floor, no waves

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 p = floor(UV * size);
	float x = p.x + corner.x;
	float t = floor(now / 4.0) * 4.0;
	float top = shallow > 0.5 ? 0.0 : floor(2.5 + 1.6 * sin(x * 0.05 + t * 0.02) + 1.2 * sin(x * 0.13 - t * 0.031));
	float d = p.y - top;
	if (d < 0.0) discard;
	vec2 q = vec2(x + 7.0 * sin(t * 0.006), p.y * 2.2);
	float n = noise(q / 17.0 + vec2(t * 0.004, -t * 0.002)) * 0.65 + noise(q / 6.0 - vec2(t * 0.005, 0.0)) * 0.35;
	float hot = 1.0 - smoothstep(0.42, 0.62, n);              // between the plates it shines
	float heat = hot + 0.55 * exp(-d * 0.3) - d * 0.006 + 0.08 * sin(t * 0.05 + x * 0.03);
	vec3 c = vec3(0.075, 0.03, 0.03);
	if (heat > 0.10) c = vec3(0.24, 0.06, 0.035);
	if (heat > 0.30) c = vec3(0.45, 0.115, 0.04);
	if (heat > 0.52) c = vec3(0.68, 0.225, 0.06);
	if (heat > 0.76) c = vec3(0.86, 0.40, 0.11);
	if (heat > 1.02) c = vec3(0.96, 0.62, 0.22);
	if (heat > 1.32) c = vec3(1.0, 0.83, 0.50);
	if (d < 1.0 && shallow < 0.5) c = vec3(1.0, 0.74, 0.36);
	COLOR = vec4(c, 1.0);
}
