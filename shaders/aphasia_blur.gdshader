shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	float off = 0.006 * blur_amount;
	vec3 acc = vec3(0.0);
	acc += texture(SCREEN_TEXTURE, clamp(uv + vec2(-off, -off), vec2(0.0), vec2(1.0))).rgb;
	acc += texture(SCREEN_TEXTURE, clamp(uv + vec2(off, -off), vec2(0.0), vec2(1.0))).rgb;
	acc += texture(SCREEN_TEXTURE, clamp(uv + vec2(-off, off), vec2(0.0), vec2(1.0))).rgb;
	acc += texture(SCREEN_TEXTURE, clamp(uv + vec2(off, off), vec2(0.0), vec2(1.0))).rgb;
	acc += texture(SCREEN_TEXTURE, clamp(uv + vec2(off * 1.8 * sin(TIME * 12.0), 0.0), vec2(0.0), vec2(1.0))).rgb;
	vec3 col = acc / 5.0;
	COLOR = vec4(col, blur_amount > 0.001 ? 1.0 : 0.0);
}
