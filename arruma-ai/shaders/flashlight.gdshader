shader_type canvas_item;
// Darkness with a pixelated, stepped circle of light. Works in art pixels (360x640).
uniform vec2 center = vec2(180.0, 440.0);
uniform float radius = 62.0;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	vec2 p = floor(UV * vec2(360.0, 640.0));
	float d = distance(p, center);
	float a = d < radius ? 0.0 : (d < radius + 5.0 ? 0.35 : (d < radius + 11.0 ? 0.65 : 0.88));
	COLOR = vec4(0.05, 0.04, 0.13, a * tint.a);
}
