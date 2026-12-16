shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform float warm_tint : hint_range(0.0, 1.0) = 0.0;

float rand2d(vec2 co) {
	return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float boil = sin(TIME * 7.5 + uv.y * 45.0) * 0.0005 * intensity;
	vec3 col = texture(SCREEN_TEXTURE, clamp(uv + vec2(boil, 0.0), vec2(0.0), vec2(1.0))).rgb;

	// Film grain
	float grain = (rand2d(uv * vec2(1920.0, 1080.0) + fract(TIME * 17.0)) - 0.5) * 0.055 * intensity;
	col += vec3(grain);

	// Vignette
	vec2 centered = uv - vec2(0.5);
	float dist = dot(centered, centered);
	float vig = smoothstep(0.18, 0.72, dist) * 0.52 * intensity;
	col *= (1.0 - vig);

	// Slight cold horror grade when intensity > 0, overridden by warm_tint for Box 7
	vec3 cold = vec3(col.r * 0.94, col.g * 0.96, col.b * 1.03);
	col = mix(col, cold, 0.35 * intensity * (1.0 - warm_tint));
	vec3 warm = vec3(min(1.0, col.r * 1.12 + 0.05), min(1.0, col.g * 1.05 + 0.03), col.b * 0.88);
	col = mix(col, warm, warm_tint);

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
