shader_type canvas_item;
uniform vec3 top : source_color = vec3(0.25, 0.5, 0.85); uniform vec3 mid : source_color = vec3(0.55, 0.78, 0.95); uniform vec3 low : source_color = vec3(0.95, 0.9, 0.75);
uniform float stars = 0.0; uniform vec2 sun = vec2(0.72, 0.25); uniform vec3 sun_col : source_color = vec3(1.0, 0.95, 0.8); uniform float horizon = 0.5; uniform float sun_size = 0.02;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.55); }
void fragment() {
	vec2 px = floor(UV * vec2(640.0, 360.0)); float t = clamp(px.y / 360.0 / horizon, 0.0, 1.0);
	float dither = (mod(px.x + px.y * 2.0, 4.0) / 4.0 - 0.375) * 0.06; float bands = floor((t + dither) * 22.0) / 22.0;
	vec3 c = bands < 0.55 ? mix(top, mid, bands / 0.55) : mix(mid, low, (bands - 0.55) / 0.45);
	vec2 d = (px / vec2(640.0, 360.0) - sun) * vec2(1.78, 1.0); float r = length(d);
	c += sun_col * (floor(max(0.0, 1.0 - r / 0.42) * 7.0) / 7.0) * 0.22; if (r < sun_size) c = mix(sun_col, vec3(1.0), 0.45);
	if (stars > 0.0) { float s = h(px); if (s > 0.9965 && t < 0.85) c += vec3(stars * (0.45 + 0.55 * sin(TIME * (1.0 + s * 900.0 - 896.0) + px.x)) * (1.0 - t)); }
	COLOR = vec4(c, 1.0);
}
