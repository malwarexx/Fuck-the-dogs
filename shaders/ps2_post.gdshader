shader_type canvas_item;

// ==============================================================================
// FILTRO PS2 ULTRA-LIGERO (SIN hint_screen_texture -> 0 COPIAS DE FRAMEBUFFER)
// Dithering ordenado Bayer 4x4 sutil + viñeta atmosférica dark fantasy
// Coste mínimo incluso en Intel HD Graphics antigua (60 FPS)
// ==============================================================================

uniform float dither_strength : hint_range(0.0, 0.12) = 0.032;
uniform float vignette_strength : hint_range(0.0, 0.85) = 0.44;
uniform vec3 vignette_color : source_color = vec3(0.03, 0.02, 0.06);

float bayer4x4(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));
	int idx = x + y * 4;
	const float m[16] = float[16](
		0.0,  8.0,  2.0, 10.0,
		12.0, 4.0, 14.0,  6.0,
		3.0, 11.0,  1.0,  9.0,
		15.0, 7.0, 13.0,  5.0
	);
	return (m[idx] / 16.0);
}

void fragment() {
	vec2 uv = SCREEN_UV - 0.5;
	float dist = length(uv * vec2(1.12, 1.05));
	float vig = smoothstep(0.30, 0.88, dist) * vignette_strength;

	// Dithering retro sutil aplicado a la densidad de la viñeta/sombra (sin copiar pantalla)
	float d = bayer4x4(floor(FRAGCOORD.xy * 0.5));
	float grain_alpha = step(0.65, d) * dither_strength * (0.35 + vig * 1.4);

	float alpha = clamp(vig + grain_alpha, 0.0, 0.78);
	COLOR = vec4(vignette_color, alpha);
}
