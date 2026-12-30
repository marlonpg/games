shader_type spatial;
render_mode unshaded;
uniform sampler2D art : source_color, filter_linear_mipmap;
uniform float repeat = 4.0;
uniform float speed = 0.03;
void fragment() {
	vec2 uv = vec2(UV.x * repeat + TIME * speed, UV.y);
	vec3 c = texture(art, fract(uv)).rgb;
	vec2 px = fract(vec2(UV.x * repeat * 512.0, UV.y * 64.0));
	ALBEDO = c * 1.25 * (0.82 + 0.18 * smoothstep(0.0, 0.3, px.x) * smoothstep(0.0, 0.3, px.y));
}
