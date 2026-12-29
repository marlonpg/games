shader_type canvas_item;
// Dark outline around everything that is worn together. The trails of a swing are a little see-through
// (alpha 250), so they get none. "gray" is for the doll of the inventory.

const vec4 LINE = vec4(0.043, 0.035, 0.055, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.95) {
		float a = max(max(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a),
			max(texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a));
		c = a > 0.99 ? LINE : vec4(0.0);
	} else {
		c.a = 1.0;
	}
	COLOR = c;
}
