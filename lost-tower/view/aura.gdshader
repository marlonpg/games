shader_type canvas_item;
render_mode blend_add, unshaded;
// The light of an item from +7 on: a burning edge, and a gleam that runs over it.

uniform vec4 tint : source_color = vec4(0.3, 0.56, 0.9, 1.0);
uniform float power = 0.8;

float at(sampler2D t, vec2 uv) { return step(0.5, texture(t, uv).a); }

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);
	float near = max(max(at(TEXTURE, UV + vec2(px.x, 0.0)), at(TEXTURE, UV - vec2(px.x, 0.0))), max(at(TEXTURE, UV + vec2(0.0, px.y)), at(TEXTURE, UV - vec2(0.0, px.y))));
	float far = max(max(at(TEXTURE, UV + 2.0 * vec2(px.x, 0.0)), at(TEXTURE, UV - 2.0 * vec2(px.x, 0.0))), max(at(TEXTURE, UV + 2.0 * vec2(0.0, px.y)), at(TEXTURE, UV - 2.0 * vec2(0.0, px.y))));
	float beat = 0.75 + 0.25 * sin(TIME * 2.6);
	float a;
	if (c.a > 0.5) {
		float where = floor(UV.x / px.x) + floor(UV.y / px.y) * 1.3;
		float gleam = smoothstep(0.86, 1.0, sin(where * 0.055 - TIME * 2.4));
		a = 0.02 + (0.1 + dot(c.rgb, vec3(0.4))) * (0.10 * beat + 0.8 * gleam);
	} else {
		a = near * 0.5 * beat + far * 0.16 * beat;
	}
	COLOR = vec4(tint.rgb * a * power, 1.0);
}
