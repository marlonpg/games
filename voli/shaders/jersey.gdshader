shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// UV holds the position on the body at rest: x across (0.5 = centre), y up from one metre.
uniform vec3 main_color : source_color = vec3(0.1, 0.2, 0.6);
uniform vec3 trim_color : source_color = vec3(1.0);
uniform vec3 number_color : source_color = vec3(1.0);
uniform sampler2D digits : filter_linear_mipmap_anisotropic, hint_default_black;
uniform int number = 7;
uniform float body_scale = 1.0;
uniform float hip = 1.137;

float digit(int d, vec2 p) {
	if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0) return 0.0;
	return texture(digits, vec2((float(d) + 0.08 + p.x * 0.84) / 10.0, 1.0 - p.y)).r;
}
float number_mask(vec2 p, vec2 centre, float h) {
	float w = h * 0.62;
	vec2 q = (p - centre) / vec2(w, h) + vec2(0.0, 0.5);
	if (number < 10) return digit(number, q + vec2(0.5, 0.0));
	return max(digit(number / 10, q + vec2(1.0, 0.0)), digit(number % 10, q));
}
void fragment() {
	vec2 p = vec2(UV.x - 0.5, 2.0 - UV.y - hip);   // the importer flips V
	bool back = COLOR.r > 0.5;
	vec3 c = main_color;
	float ax = abs(p.x);
	// Side panels, sleeves and a chest line in the trim colour.
	float side = smoothstep(0.150, 0.153, ax) * (1.0 - smoothstep(0.30, 0.31, p.y));
	c = mix(c, trim_color, side * 0.9);
	float yoke = smoothstep(0.0, 0.002, p.y - 0.455 + ax * 0.35) * (1.0 - smoothstep(0.0, 0.002, p.y - 0.475 + ax * 0.35));
	c = mix(c, trim_color, yoke);
	c = mix(c, trim_color, smoothstep(0.345, 0.347, ax));
	vec2 q = back ? vec2(-p.x, p.y) : p;
	float m = back ? number_mask(vec2(q.x, q.y), vec2(0.0, 0.26), 0.25) : number_mask(vec2(q.x, q.y), vec2(0.0, 0.33), 0.13);
	c = mix(c, number_color, m);
	// Fine knit.
	float knit = 0.96 + 0.04 * sin(UV.x * 2600.0) * sin(UV.y * 2600.0);
	ALBEDO = c * knit;
	ROUGHNESS = 0.82;
	SPECULAR = 0.25;
	if (!FRONT_FACING) { NORMAL = -NORMAL; ALBEDO *= 0.6; }
}
