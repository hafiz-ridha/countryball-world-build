shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// One box of streaks that wraps around the camera. All streaks are one mesh:
// a vertex sits at the middle of its streak and UV holds its corner.

uniform float amount = 0.0;
uniform float brightness = 1.0;
// 0 for rain, 1 for snow.
uniform float flakes = 0.0;

void vertex() {
	vec3 box = vec3(30.0, 16.0, 30.0);
	float pick = fract(VERTEX.x * 13.7 + VERTEX.z * 7.3);
	vec3 middle = CAMERA_MATRIX[3].xyz;
	float sway = sin(TIME * 1.1 + pick * 40.0) * 0.6;
	vec3 at = VERTEX - mix(vec3(TIME * 1.6, TIME * 17.0, 0.0), vec3(TIME * 0.5 + sway, TIME * (1.3 + pick), sway), flakes);
	at = middle + mod(at - middle, box) - box * 0.5;
	vec3 side = normalize(CAMERA_MATRIX[0].xyz);
	VERTEX = at + (side * UV.x * mix(0.011, 0.035, flakes) + vec3(0.0, UV.y * mix(0.3, 0.035, flakes), 0.0)) * step(pick, amount);
}

void fragment() {
	ALBEDO = mix(vec3(0.78, 0.87, 0.95), vec3(1.0), flakes) * brightness;
	ALPHA = mix(0.34, 0.9, flakes);
}
