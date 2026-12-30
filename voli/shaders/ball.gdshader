shader_type spatial;
// Eighteen-panel volleyball: six faces of a cube, three curved strips on each.
varying vec3 dir;
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir), a = abs(d);
	vec2 uv; float face;
	if (a.x >= a.y && a.x >= a.z) { uv = d.yz / a.x; face = d.x > 0.0 ? 0.0 : 1.0; }
	else if (a.y >= a.z) { uv = d.zx / a.y; face = d.y > 0.0 ? 2.0 : 3.0; }
	else { uv = d.xy / a.z; face = d.z > 0.0 ? 4.0 : 5.0; }
	uv.x += 0.16 * sin(uv.y * 1.5);
	float strip = clamp(floor((uv.x + 1.0) * 1.5), 0.0, 2.0);
	vec3 yellow = vec3(0.92, 0.66, 0.02), blue = vec3(0.015, 0.06, 0.34);
	vec3 c = strip == 1.0 ? blue : yellow;
	float seam = min(abs(fract((uv.x + 1.0) * 1.5) - 0.0), abs(1.0 - fract((uv.x + 1.0) * 1.5))) / 1.5;
	seam = min(seam, 1.0 - max(abs(uv.x), abs(uv.y)) + 0.02);
	float groove = smoothstep(0.0, 0.035, seam);
	ALBEDO = c * mix(0.35, 1.0, groove);
	ROUGHNESS = 0.55;
	SPECULAR = 0.4;
}
