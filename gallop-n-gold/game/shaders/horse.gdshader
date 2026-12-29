shader_type canvas_item;
// Recolours data sprites: R = material*8, G = shade, B = marking coordinate, A = 128 + second pattern.
uniform sampler2D ramps : filter_nearest, repeat_disable;
uniform vec4 socks = vec4(0.0);
uniform float blaze = 0.0; uniform bool snip = false; uniform float tobiano = 0.0; uniform bool flip_pattern = false;
uniform int spots = 0; uniform float dapple = 0.0; uniform int silk = 0; uniform float flash = 0.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
vec3 ramp(int row, int lv) { return texelFetch(ramps, ivec2(clamp(lv, 0, 5), row), 0).rgb; }
void fragment() {
	vec4 d = texture(TEXTURE, UV);
	if (d.a < 0.25) { discard; }
	int m = int(d.r * 255.0 / 8.0 + 0.5); int row = m;
	int lv = int(clamp((d.g - 0.16) / 0.74 * 6.0, 0.0, 5.0)); float a = d.b; float b = clamp((d.a * 255.0 - 128.0) / 127.0, 0.0, 1.0);
	if (m == 1) {
		float n = flip_pattern ? 1.0 - a : a;
		if (tobiano > 0.0 && n > tobiano) { row = 28; }
		else if (spots == 1 && n > 0.40) { row = b < 0.36 ? 1 : 28; }
		else if (spots == 2) { row = b < 0.17 ? 1 : 28; }
		else if (dapple > 0.0 && b < 0.38) { lv += 1; }
	} else if (m == 2) {
		if (blaze > 0.05 && a > 1.0 - blaze * 0.72 && b > 0.12) { row = 28; }
		else if (spots == 2 && a > 0.2) { row = 28; }
	} else if (m == 11) { if (snip && a > 0.35) { row = 27; } }
	else if (m >= 3 && m <= 6) { if (a < socks[m - 3]) { row = 28; } }
	else if (m == 9) { if (socks.x + socks.z > 0.5) { row = 30; } }
	else if (m == 20) {
		bool s = false;
		if (silk == 1) s = fract(a * 3.0) > 0.5; else if (silk == 2) s = fract(b * 4.0) > 0.5; else if (silk == 3) s = abs(a - b) < 0.17;
		else if (silk == 4) s = abs(a - 0.52) * 1.2 + abs(b - 0.5) < 0.30; else if (silk == 5) s = (fract(a * 2.5) > 0.5) != (fract(b * 2.5) > 0.5);
		else if (silk == 6) s = a > 0.5; else if (silk == 7) s = fract(a * 2.5 + abs(b - 0.5) * 1.4) > 0.55; else if (silk == 8) s = length(fract(vec2(a * 3.0, b * 3.0)) - 0.5) < 0.33;
		else if (silk == 9) s = (a > 0.5) != (b > 0.5);
		if (s) row = 29;
	} else if (m == 22) { if ((silk == 6 || silk == 9 || silk == 5) && fract(a * 4.0) > 0.5) row = 29; }
	COLOR = vec4(mix(ramp(row, lv), vec3(1.0), flash), 1.0) * tint;
}
