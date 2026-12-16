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
	float band = floor(uv.y * 28.0);
	float jitter = (hash11(band + floor(TIME * 40.0)) - 0.5) * 0.06 * glitch_amount;
	float shift = 0.014 * glitch_amount;

	float r = texture(SCREEN_TEXTURE, clamp(uv + vec2(jitter + shift, 0.0), vec2(0.0), vec2(1.0))).r;
	float g = texture(SCREEN_TEXTURE, clamp(uv + vec2(jitter, 0.0), vec2(0.0), vec2(1.0))).g;
	float b = texture(SCREEN_TEXTURE, clamp(uv + vec2(jitter - shift, 0.0), vec2(0.0), vec2(1.0))).b;

	float scan = sin(uv.y * 360.0 + TIME * 30.0) * 0.08 * glitch_amount;
	vec3 col = vec3(r, g, b) + vec3(scan);
	COLOR = vec4(clamp(col, 0.0, 1.0), glitch_amount > 0.001 ? 1.0 : 0.0);
}
