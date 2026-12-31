shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
// Running water: UV.y follows the current, UV.x runs across it.

uniform vec4 tint : hint_color = vec4(0.5, 0.86, 0.92, 1.0);
uniform vec4 light : hint_color = vec4(1.0);
uniform float speed = 0.9;
uniform float opacity = 0.8;

uniform vec4 haze : hint_color = vec4(0.8, 0.9, 0.95, 1.0);
uniform float haze_end = 1000.0;

void fragment() {
	float along = UV.y - TIME * speed;
	float streak = sin(along * 5.0 + sin(UV.x * 9.0) * 1.4) * sin(along * 2.3 + UV.x * 14.0);
	float edge = smoothstep(0.32, 0.5, abs(UV.x - 0.5));
	ALBEDO = (tint.rgb + smoothstep(0.55, 0.9, streak) * 0.18 + edge * 0.12) * light.rgb;
	ALPHA = opacity;
	ALBEDO = mix(ALBEDO, haze.rgb, sqrt(smoothstep(2.0, haze_end, length(VERTEX))));
}
