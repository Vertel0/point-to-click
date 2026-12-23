shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float glitch_amount : hint_range(0.0, 1.0) = 0.0;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float band = floor(uv.y * 22.0);
	float jitter = (hash11(band + floor(TIME * 32.0)) - 0.5) * 0.016 * glitch_amount;
	float shift = 0.0045 * glitch_amount;

	float r = texture(SCREEN_TEXTURE, clamp(uv + vec2(jitter + shift, 0.0), vec2(0.0), vec2(1.0))).r;
	float g = texture(SCREEN_TEXTURE, clamp(uv + vec2(jitter, 0.0), vec2(0.0), vec2(1.0))).g;
	float b = texture(SCREEN_TEXTURE, clamp(uv + vec2(jitter - shift, 0.0), vec2(0.0), vec2(1.0))).b;

	vec3 col = vec3(r, g, b);
	// Crisp Rusty Lake surreal monochrome/flash pulse instead of heavy unreadable rainbow smear
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(lum * 1.08), 0.45 * glitch_amount);
	float scan = sin(uv.y * 300.0 + TIME * 24.0) * 0.035 * glitch_amount;
	col += vec3(scan);
	COLOR = vec4(clamp(col, 0.0, 1.0), glitch_amount > 0.001 ? 1.0 : 0.0);
}
