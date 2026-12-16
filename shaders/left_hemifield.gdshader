shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float cutoff_x : hint_range(0.0, 1.0) = 0.3333;

void fragment() {
	float edge_noise = sin(UV.y * 24.0 + TIME * 4.0) * 0.008 * intensity;
	float mask = 1.0 - smoothstep(cutoff_x - 0.045 + edge_noise, cutoff_x + 0.035 + edge_noise, UV.x);
	COLOR = vec4(0.02, 0.025, 0.035, mask * intensity * 0.96);
}
