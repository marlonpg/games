shader_type canvas_item;
// Sharp upscale of the 640x360 world, soft bloom, grade and vignette.
uniform vec2 res = vec2(640.0, 360.0); uniform float bloom = 0.55; uniform vec3 lift = vec3(0.0); uniform vec3 gain = vec3(1.0); uniform float vig = 0.28; uniform float sat = 1.06; uniform float streak = 0.0;
void fragment() {
	vec2 p = UV * res; vec2 w = fwidth(p); vec2 f = fract(p); vec2 q = (floor(p) + clamp(f / max(w, vec2(0.001)), 0.0, 0.5) + clamp((f - 1.0) / max(w, vec2(0.001)) + 0.5, 0.0, 0.5)) / res;
	vec3 c = texture(TEXTURE, q).rgb; vec3 g = vec3(0.0);
	for (int i = 0; i < 12; i++) { float t = float(i) * 0.5236; float r = 2.5 + mod(float(i), 3.0) * 2.6; vec3 s = texture(TEXTURE, UV + vec2(cos(t), sin(t)) * r / res).rgb; g += max(s - 0.72, vec3(0.0)); }
	c += g / 12.0 * bloom * 1.6;
	if (streak > 0.0) { vec2 dv = vec2((UV.x - 0.42) * 0.010 * streak, 0.0); float e = smoothstep(0.22, 0.6, abs(UV.x - 0.42)); vec3 s = (texture(TEXTURE, UV - dv).rgb + texture(TEXTURE, UV - dv * 2.0).rgb + texture(TEXTURE, UV - dv * 3.0).rgb) / 3.0; c = mix(c, s, e * 0.6); }
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, sat) * gain + lift * (1.0 - c);
	c *= 1.0 - vig * smoothstep(0.42, 0.95, length((UV - 0.5) * vec2(1.15, 1.0)));
	COLOR = vec4(c, 1.0);
}
