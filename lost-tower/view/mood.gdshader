shader_type canvas_item;
// The mood of the whole game world: cold stone, deep shadows, and only fire keeps its colour.
// It lies between the world and the menus. See concept/ and docs/GAME_DESIGN.md, Art.

uniform sampler2D world : hint_screen_texture, filter_nearest;
uniform float shadow = 0.8;  // brightness of the dark parts
uniform float cold = 0.8;    // how much colour everything that is not warm loses

void fragment() {
	vec3 c = texture(world, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.30, 0.59, 0.11));
	float warm = smoothstep(0.02, 0.17, c.r - c.b);
	float magic = smoothstep(0.28, 0.45, max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b))); // strong colours stay too
	c = mix(l * vec3(0.87, 1.0, 1.19), c, mix(1.0 - cold, 0.9, max(warm, magic)));
	COLOR = vec4(c * mix(shadow, 1.0, smoothstep(0.05, 0.5, l)), 1.0);
}
