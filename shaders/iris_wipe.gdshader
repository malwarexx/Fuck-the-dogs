shader_type canvas_item;

uniform float radius : hint_range(0.0, 2.0) = 0.0;
uniform vec4 iris_color : source_color = vec4(0.03, 0.02, 0.05, 1.0);

void fragment() {
	vec2 uv = UV - vec2(0.5);
	// Corregir aspect ratio para que sea un círculo real
	uv.x *= TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x;
	float dist = length(uv);
	// Suavizado en el borde del iris (2px de antialiasing)
	float edge = 0.004;
	float mask = smoothstep(radius - edge, radius + edge, dist);
	COLOR = iris_color * mask;
	// Borde dorado sutil
	float ring = smoothstep(radius + edge, radius + edge + 0.006, dist)
			   * (1.0 - smoothstep(radius - edge - 0.006, radius - edge, dist));
	COLOR.rgb = mix(COLOR.rgb, vec3(0.72, 0.52, 0.18), ring * 0.6);
	COLOR.a = mask * iris_color.a + ring * 0.5;
}
