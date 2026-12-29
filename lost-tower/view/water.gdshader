shader_type canvas_item;
render_mode unshaded;
// Still black water that stands in a basin. It lies over everything in the basin: what is below the surface is seen
// dark and shaking, and the room above it is mirrored, so the torches show where the water is.

uniform sampler2D world : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 size = vec2(100.0, 34.0); // width, and depth + 4
uniform float left = 0.0;              // where the basin starts, in the world
uniform float now = 0.0;
uniform float pool = 0.0;              // 1: a pool to swim in. The light goes further down
uniform float roofed = 0.0;            // 1: it has no surface, there is rock above
uniform vec4 rings[8];                 // x, age in ticks, force
const float AIR = 4.0;                 // the waves need some room above the surface
const vec2 PIXEL = vec2(1.0 / 640.0, 1.0 / 360.0);

void fragment() {
	vec2 p = floor(UV * size);
	float x = p.x + left;
	float wave = 0.7 * sin(x * 0.055 + now * 0.021) + 0.5 * sin(x * 0.13 - now * 0.034);
	for (int i = 0; i < 8; i++) {
		float away = abs(x - rings[i].x);
		float front = rings[i].y * 1.1; // how far the ring has come
		wave += rings[i].z * exp(-rings[i].y * 0.035) * exp(-abs(away - front) * 0.13) * cos((away - front) * 0.42);
	}
	float d = p.y - AIR - floor(clamp(wave, -3.4, 3.4) + 0.5); // below the surface
	if (roofed > 0.5) { d = p.y - AIR; if (d < 0.0) discard; d += 70.0; }
	if (d < 0.0) discard;
	float shake = floor(1.3 * sin(d * 0.55 + now * 0.05 + x * 0.03) + wave * 0.6 + 0.5);
	vec3 under = texture(world, SCREEN_UV + vec2(shake, 0.0) * PIXEL).rgb;
	vec3 deep = vec3(0.022, 0.036, 0.040);
	float dark = clamp(0.36 + d * 0.021, 0.0, 0.86);
	if (pool > 0.5) dark = clamp(0.08 + d * 0.0009, 0.0, 0.26);
	vec3 c = mix(under * (pool > 0.5 ? vec3(0.86, 1.22, 1.2) : vec3(0.62, 0.88, 0.86)), deep, dark);
	// the mirror is pressed together, so even shallow water shows the torches
	float up = d * 2.0 + 1.0 + d * clamp(4.6 - size.y * 0.06, 2.0, 4.2);
	float wide = floor((1.0 + d * 0.16) * sin(d * 1.35 - now * 0.06 + x * 0.05) + 0.5);
	vec2 at = SCREEN_UV + vec2(wide, -up) * PIXEL;
	vec3 mirror = at.y > 0.0 ? texture(world, at).rgb : vec3(0.0);
	if (pool > 0.5) mirror *= max(0.0, 1.0 - d / 26.0);
	c += mirror * vec3(0.86, 0.98, 0.96) * (0.95 - 0.5 * clamp(d / 30.0, 0.0, 1.0));
	// short pale lines that move, more of them near the surface
	float line = sin(x * 0.045 + floor(d * 0.5) * 2.4 + now * 0.013) + 0.6 * sin(x * 0.11 - floor(d * 0.5) * 1.7 - now * 0.021);
	c += vec3(0.050, 0.085, 0.085) * step(1.18 + d * 0.02, line) * step(0.5, fract(d * 0.5));
	if (d < 1.0) c = c * 1.3 + vec3(0.105, 0.165, 0.160) + vec3(0.14, 0.21, 0.20) * smoothstep(0.5, 1.6, abs(wave));
	COLOR = vec4(c, 1.0);
}
