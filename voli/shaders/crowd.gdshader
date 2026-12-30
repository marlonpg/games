shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform float hype = 0.0;
void vertex() {
	float id = float(INSTANCE_ID);
	float r = fract(sin(id * 12.989) * 43758.5);
	float stand = smoothstep(r * 0.8, r * 0.8 + 0.25, hype);
	float upper = smoothstep(0.25, 0.75, VERTEX.y);
	VERTEX.x += sin(TIME * (0.6 + r) + r * 40.0) * 0.03 * upper;
	VERTEX.y += stand * (0.30 * upper + 0.10 * abs(sin(TIME * (6.0 + r * 3.0) + r * 30.0)));
	// UV.x marks arms: they go up when the crowd is on its feet.
	VERTEX.y += UV.x * stand * (0.55 + 0.12 * sin(TIME * 9.0 + r * 20.0));
}
void fragment() {
	// COLOR: r = skin or cloth switch from the mesh; instance tint in INSTANCE custom via COLOR multiply.
	ALBEDO = COLOR.rgb * 0.30;
	ROUGHNESS = 1.0;
}
