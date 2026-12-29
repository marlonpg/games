shader_type canvas_item;
// Coloured 1-art-pixel outline around an opaque sprite.
uniform vec4 line_color : source_color = vec4(1.0, 0.95, 0.75, 0.0);
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) {
		vec2 p = TEXTURE_PIXEL_SIZE;
		float n = max(max(texture(TEXTURE, UV + vec2(p.x, 0.0)).a, texture(TEXTURE, UV - vec2(p.x, 0.0)).a),
			max(texture(TEXTURE, UV + vec2(0.0, p.y)).a, texture(TEXTURE, UV - vec2(0.0, p.y)).a));
		c = vec4(line_color.rgb, line_color.a * step(0.5, n));
	}
	COLOR = c * tint; // COLOR already contains the texture here, so use the vertex tint
}
