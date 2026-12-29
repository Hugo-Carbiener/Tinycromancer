shader_type canvas_item;

uniform float pixel_size = 64.0;
uniform float opacity_range = 1.0;
uniform vec4 color_a : source_color = vec4(0.32, 0.14, 0.58, 1.0);
uniform vec4 color_b : source_color = vec4(0.88, 0.36, 0.82, 1.0);
uniform float speed = 1.0;
uniform float scale = 5.0;
uniform float swirl = 2.5;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 pUV = floor(UV * pixel_size) / pixel_size;
	vec2 p = (pUV - 0.5) * scale;
	float t = TIME * speed;

	float r = length(p);
	float angle = atan(p.y, p.x) + swirl / (r + 0.5) + t * 0.5;
	p = vec2(cos(angle), sin(angle)) * r;

	float wave = sin(p.x + t + sin(p.y - t));
	vec4 tint = mix(color_a, color_b, wave * 0.5 + 0.5);

	float mask = 1. - step(opacity_range, distance(UV, vec2(0.5, 0.5)) * 2.);

	COLOR = vec4(tex.rgb * tint.rgb, tex.a * tint.a * mask);
}