shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Soft lamp light on the ground. Far cheaper than a real light per lamp.

uniform float night = 0.0;
uniform vec4 tint : hint_color = vec4(1.0, 0.74, 0.38, 1.0);

void fragment() {
	float away = length(UV - vec2(0.5)) * 2.0;
	float glow = 1.0 - smoothstep(0.0, 1.0, away);
	ALBEDO = tint.rgb * glow * glow * night * 0.5;
}
