shader_type canvas_item;
// contorno, brillo arriba-izquierda y sombra abajo-derecha, en píxeles del sprite
void fragment() {
	vec2 p = TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);
	float up = texture(TEXTURE, UV - vec2(0.0, p.y)).a;
	float dn = texture(TEXTURE, UV + vec2(0.0, p.y)).a;
	float lf = texture(TEXTURE, UV - vec2(p.x, 0.0)).a;
	float rt = texture(TEXTURE, UV + vec2(p.x, 0.0)).a;
	if (c.a < 0.5) {
		c = max(max(up, dn), max(lf, rt)) > 0.5 ? vec4(0.03, 0.02, 0.07, 1.0) : vec4(0.0);
	} else {
		if (min(up, lf) < 0.5) c.rgb = c.rgb * 1.25 + vec3(0.07, 0.06, 0.09);
		else if (texture(TEXTURE, UV + p * 3.0).a < 0.5) c.rgb *= vec3(0.62, 0.58, 0.76);
		c.a = 1.0;
	}
	COLOR = c * COLOR;
}
