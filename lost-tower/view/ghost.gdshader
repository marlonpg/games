shader_type canvas_item;
render_mode unshaded;
// The army of the dead: only light, green, and nothing under the knees.
uniform float now = 0.0;
uniform float seed = 0.0;
uniform float rows = 1.0;   // how many rows of drawings the sheet has
uniform float cols = 8.0;
uniform float foot = 0.9;   // where the feet are in one drawing, 0 to 1
uniform float strong = 1.0; // a boss is thicker
uniform vec4 tint = vec4(1.0); // white when it is struck
uniform float gone = 0.0;   // 1: nothing is left of it

void fragment() {
	vec2 cell = 1.0 / TEXTURE_PIXEL_SIZE / vec2(cols, rows);
	float y = fract(UV.y * rows);
	float x = fract(UV.x * cols);
	vec4 c = texture(TEXTURE, UV);
	float l = dot(c.rgb, vec3(0.36, 0.46, 0.18));
	vec2 p = floor(vec2(x, y) * cell / 2.0); // in steps of two pixels
	float mist = 0.5 + 0.5 * sin(p.y * 0.45 + now * 0.05 + seed + 1.4 * sin(p.x * 0.31 - now * 0.021 + seed));
	vec3 dark = vec3(0.0, 0.17, 0.08);
	vec3 mid = vec3(0.05, 0.62, 0.30);
	vec3 light = vec3(0.52, 1.0, 0.68);
	float k = clamp(l * 1.35 + 0.12 * mist, 0.0, 1.0);
	vec3 g = k < 0.45 ? mix(dark, mid, k / 0.45) : mix(mid, light, (k - 0.45) / 0.55);
	float low = smoothstep(foot + 0.01, foot - 0.26, y);
	float a = c.a * mix(0.22, 0.60 + 0.24 * k, low) * (0.80 + 0.26 * mist) * strong;
	float hole = fract(sin(dot(p, vec2(12.9898, 78.233)) + seed) * 43758.5453);
	a *= step(gone * 1.02, hole + 0.0001);
	if (c.a < 0.3) { // a rim of light around it
		float rim = 0.0;
		for (int i = 1; i <= 3; i++) {
			float d = float(i);
			float near = max(max(texture(TEXTURE, UV + vec2(d, 0.0) * TEXTURE_PIXEL_SIZE).a, texture(TEXTURE, UV - vec2(d, 0.0) * TEXTURE_PIXEL_SIZE).a), max(texture(TEXTURE, UV + vec2(0.0, d) * TEXTURE_PIXEL_SIZE).a, texture(TEXTURE, UV - vec2(0.0, d) * TEXTURE_PIXEL_SIZE).a));
			rim = max(rim, near * (0.44 - 0.12 * d));
		}
		vec2 edge = min(vec2(x, y), 1.0 - vec2(x, y)) * cell;
		g = vec3(0.15, 0.95, 0.45);
		a = rim * low * (0.7 + 0.5 * mist) * (1.0 - gone) * step(4.0, min(edge.x, edge.y));
	}
	COLOR = vec4(g * (1.0 + 0.7 * gone) * tint.rgb, clamp(a, 0.0, 1.0) * tint.a);
}
