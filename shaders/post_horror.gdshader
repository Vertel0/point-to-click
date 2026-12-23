shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform float warm_tint : hint_range(0.0, 1.0) = 0.0;

float rand2d(vec2 co) {
	return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

// Signed distance to a rounded box for the signature Rusty Lake cinema-cube matte frame
float sd_rounded_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + vec2(r);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	// Subtle organic hand-drawn boil (very delicate)
	float boil = sin(TIME * 5.0 + uv.y * 36.0) * 0.00018 * intensity;
	vec3 col = texture(SCREEN_TEXTURE, clamp(uv + vec2(boil, 0.0), vec2(0.0), vec2(1.0))).rgb;

	// Very fine archival paper grain (keeps colors clean & vibrant, never muddy)
	float grain = (rand2d(uv * vec2(1920.0, 1080.0) + fract(TIME * 12.0)) - 0.5) * 0.022 * intensity;
	col += vec3(grain);

	// Slight warm golden glow for Box 7 (true memory), otherwise preserve true rich artwork colors
	vec3 warm = vec3(min(1.0, col.r * 1.08 + 0.04), min(1.0, col.g * 1.04 + 0.02), col.b * 0.92);
	col = mix(col, warm, warm_tint);

	// Signature Rusty Lake soft rounded dark vignette border (subtle, never obscures UI or floor)
	vec2 p = (uv - vec2(0.5)) * vec2(1.7778, 1.0);
	float d = sd_rounded_box(p, vec2(0.84, 0.475), 0.14);
	float frame_mask = smoothstep(-0.02, 0.085, d) * (0.62 * clamp(intensity, 0.35, 1.0));
	col *= (1.0 - frame_mask);

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
