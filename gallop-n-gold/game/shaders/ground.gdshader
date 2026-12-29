shader_type canvas_item;
// Pixel-art ranch ground in one pass: meadow, worn paths, pond, crop rows and seasons. Tile = 64x32 px.
uniform sampler2D mask : filter_linear, repeat_disable; // R path, G worn earth
uniform vec2 origin; uniform vec2 extent; uniform float season = 0.0; uniform float wet = 0.0; uniform float still = 0.0;
varying vec2 wp;
void vertex() { wp = VERTEX + origin; }
float h(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float box(vec2 p, vec2 a, vec2 b) { vec2 q = step(a, p) * step(p, b); return q.x * q.y; }
vec3 pick(vec3 a, vec3 b, vec3 c, vec3 d, float t) { return t < 0.27 ? a : (t < 0.52 ? b : (t < 0.78 ? c : d)); }
void fragment() {
	vec2 p = floor(wp); vec2 t = vec2(p.x / 64.0 + p.y / 32.0, p.y / 32.0 - p.x / 64.0);
	float big = n(p / vec2(90.0, 48.0)) * 0.62 + n(p / vec2(23.0, 12.0) + 7.0) * 0.38; float fine = h(p); float T = still > 0.5 ? 0.0 : floor(TIME * 6.0) / 6.0;
	vec3 g0 = vec3(0.200, 0.482, 0.251), g1 = vec3(0.275, 0.576, 0.267), g2 = vec3(0.388, 0.671, 0.290), g3 = vec3(0.541, 0.773, 0.337);
	if (season > 0.5 && season < 1.5) { g0 = vec3(0.243, 0.482, 0.220); g1 = vec3(0.357, 0.573, 0.231); g2 = vec3(0.490, 0.671, 0.263); g3 = vec3(0.643, 0.769, 0.325); }
	else if (season > 1.5 && season < 2.5) { g0 = vec3(0.290, 0.369, 0.196); g1 = vec3(0.416, 0.459, 0.212); g2 = vec3(0.549, 0.545, 0.243); g3 = vec3(0.702, 0.624, 0.302); }
	else if (season > 2.5) { g0 = vec3(0.243, 0.408, 0.361); g1 = vec3(0.353, 0.518, 0.435); g2 = vec3(0.494, 0.635, 0.541); g3 = vec3(0.655, 0.761, 0.690); }
	vec3 c = pick(g0, g1, g2, g3, clamp(big * 1.25 - 0.12 + (fine - 0.5) * 0.10, 0.0, 1.0));
	vec2 cell = floor(p / vec2(9.0, 6.0)); vec2 q = p - cell * vec2(9.0, 6.0); float r = h(cell + 3.7); // tufts, blades and tiny blooms
	if (r > 0.50) { float x = floor(r * 97.0); x = mod(x, 6.0) + 1.0; float sway = step(0.6, sin(T * 1.6 + cell.x * 0.35 + cell.y * 0.2));
		if ((q.x == x && q.y >= 2.0 && q.y < 5.0) || (q.x == x + 1.0 + sway && q.y == 2.0) || (q.x == x - 1.0 && q.y == 3.0)) c = q.y < 3.5 ? mix(c, g3, 0.75) : mix(c, g0, 0.6); }
	if (r < 0.022 && season < 2.5 && q.x > 3.0 && q.x < 6.0 && q.y > 2.0 && q.y < 5.0 && (q.x == 4.0 || q.y == 3.0)) c = r < 0.008 ? vec3(0.98, 0.95, 0.88) : (r < 0.015 ? vec3(0.96, 0.80, 0.30) : vec3(0.90, 0.60, 0.80));
	if (season > 1.5 && season < 2.5 && h(p + 9.0) > 0.988) c = h(p) > 0.5 ? vec3(0.86, 0.45, 0.17) : vec3(0.93, 0.68, 0.22);
	// crops beyond the fence line
	float wheat = box(t, vec2(43.0, 8.0), vec2(60.0, 34.0)); float lav = box(t, vec2(-16.0, 6.0), vec2(1.0, 34.0)); vec2 e = t + (n(p / 7.0) - 0.5) * 0.25;
	if (wheat + lav > 0.5) { float row = fract(t.x * 1.5 + (n(p / 11.0) - 0.5) * 0.12); vec3 a = wheat > 0.5 ? vec3(0.93, 0.74, 0.34) : vec3(0.62, 0.45, 0.80); vec3 b = wheat > 0.5 ? vec3(0.74, 0.51, 0.23) : vec3(0.40, 0.28, 0.60); vec3 s = wheat > 0.5 ? vec3(0.45, 0.32, 0.20) : vec3(0.26, 0.37, 0.24);
		if (season > 2.5) { a = vec3(0.80, 0.84, 0.88); b = vec3(0.60, 0.54, 0.50); s = vec3(0.42, 0.36, 0.36); } c = row < 0.24 ? s : (row < 0.55 ? b : a); if (row > 0.24 && fine > 0.72) c *= 1.14; if (row > 0.24 && fine < 0.2) c *= 0.86; }
	vec2 uv = (t + vec2(16.0)) / 76.0; vec2 wob = vec2(n(p / 9.0) - 0.5, n(p / 9.0 + 40.0) - 0.5) * 0.010; vec4 m = texture(mask, uv + wob);
	float path = m.r + (fine - 0.5) * 0.06; float worn = m.g + (n(p / 5.0) - 0.5) * 0.7;
	vec3 d0 = vec3(0.475, 0.333, 0.243), d1 = vec3(0.624, 0.455, 0.310), d2 = vec3(0.757, 0.584, 0.404), d3 = vec3(0.855, 0.702, 0.506); if (season > 2.5) { d1 = mix(d1, vec3(0.75, 0.76, 0.80), 0.35); d2 = mix(d2, vec3(0.86, 0.88, 0.92), 0.45); d3 = mix(d3, vec3(0.95), 0.5); }
	if (worn > 0.62) c = mix(c, pick(d0, d1, d2, d2, big + (fine - 0.5) * 0.3), worn > 0.8 ? 0.5 : 0.2);
	if (path > 0.40) { c = pick(d1, d1, d2, d3, n(p / vec2(17.0, 9.0)) + (fine - 0.5) * 0.22 + 0.12); vec2 pc = floor(p / vec2(7.0, 5.0)); vec2 pq = p - pc * vec2(7.0, 5.0); float pr = h(pc + 11.0);
		if (pr > 0.86 && pq.x > 1.0 && pq.x < 5.0 && pq.y > 1.0 && pq.y < 4.0) c = pq.y < 2.5 ? d3 * 1.06 : d0; if (path < 0.47) c = d0; }
	else if (path > 0.33) c = g0;
	// pond
	vec2 k = (t - vec2(12.5, 30.5)) / vec2(4.3, 3.3); float d = length(k) + (n(p / vec2(26.0, 14.0)) - 0.5) * 0.24;
	if (d < 1.07) c = d > 1.02 ? g0 : (d > 0.93 ? pick(d1, d2, d3, d3, fine) : c);
	if (d < 0.93) { float wv = sin(p.y * 0.55 + sin(p.x * 0.06 + T * 1.3) * 2.2 + T * 1.7) * 0.5 + 0.5; c = d > 0.89 ? vec3(0.25, 0.45, 0.52) : mix(vec3(0.16, 0.42, 0.62), vec3(0.24, 0.58, 0.72), smoothstep(0.2, 0.9, d)); if (season > 2.5) c = mix(c, vec3(0.72, 0.86, 0.94), 0.55);
		if (wv > 0.90 && n(p / vec2(13.0, 5.0) + T * 0.4) > 0.55) c = mix(c, vec3(0.75, 0.93, 0.96), 0.7); if (h(floor(p / 2.0) + floor(T * 2.0)) > 0.9975) c = vec3(1.0);
		vec2 lc = floor(p / vec2(22.0, 12.0)); vec2 lq = (p - lc * vec2(22.0, 12.0) - vec2(11.0, 6.0)) / vec2(6.0, 3.0); if (h(lc + 5.0) > 0.76 && d < 0.8 && length(lq) < 1.0 && !(lq.x > 0.1 && abs(lq.y) < 0.25)) c = lq.y < 0.0 ? vec3(0.42, 0.70, 0.34) : vec3(0.26, 0.54, 0.32); }
	if (season > 2.5) { float sn = n(p / vec2(38.0, 20.0) + 3.0) * 0.7 + n(p / vec2(9.0, 5.0)) * 0.3; if (d > 0.95 && path < 0.4 && sn > 0.46) c = sn > 0.52 ? mix(vec3(0.84, 0.90, 0.97), vec3(0.97, 0.98, 1.0), step(0.35, fine)) : vec3(0.70, 0.79, 0.90); }
	COLOR = vec4(mix(c, c * vec3(0.72, 0.78, 0.86), wet), 1.0);
}
