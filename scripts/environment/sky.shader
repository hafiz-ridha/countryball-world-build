shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A dome around the camera: sky, stars and the sun or moon. The sky of the
// engine is baked into a texture for every change, which is too slow here.

uniform vec4 top : hint_color = vec4(0.3, 0.6, 0.85, 1.0);
uniform vec4 horizon : hint_color = vec4(0.8, 0.9, 0.93, 1.0);
uniform vec4 bottom : hint_color = vec4(0.25, 0.5, 0.7, 1.0);
uniform vec4 disc : hint_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec3 toward = vec3(0.0, 1.0, 0.0);
uniform float disc_strength = 1.0;
uniform float stars_strength = 0.0;
uniform sampler2D stars : hint_black;
// Thin high clouds: how many, and their light. 0 leaves them out.
uniform float veil = 0.0;
uniform vec4 veil_light : hint_color = vec4(1.0);
uniform sampler2D grain : hint_black;
varying vec3 direction;

void vertex() {
	direction = VERTEX;
	// Always at the far end, so it only fills what the world leaves open.
	POSITION = PROJECTION_MATRIX * INV_CAMERA_MATRIX * vec4(VERTEX * 50.0 + CAMERA_MATRIX[3].xyz, 1.0);
	POSITION.z = POSITION.w * 0.99999;
}

void fragment() {
	vec3 d = normalize(direction);
	float up = asin(clamp(d.y, -1.0, 1.0)) / 1.5708;
	vec3 color = mix(horizon.rgb, top.rgb, 1.0 - pow(1.0 - max(up, 0.0), 5.0));
	color = mix(color, bottom.rgb, 1.0 - step(-0.02, d.y));
	color += texture(stars, vec2(atan(d.x, d.z) / 6.2832 + 0.5, 0.5 - up * 0.5)).rgb * stars_strength * step(0.0, d.y);
	float near = dot(d, normalize(toward));
	// A warm glow round the sun, wide near the horizon.
	float low = 1.0 - smoothstep(0.0, 0.45, d.y);
	color = mix(color, disc.rgb, pow(max(near, 0.0), 14.0) * 0.32 * disc_strength + pow(max(near, 0.0), 4.0) * low * 0.22 * disc_strength);
	vec2 over = d.xz / (max(d.y, 0.0) + 0.22);
	float wisps = texture(grain, over * vec2(0.09, 0.15) + vec2(TIME * 0.0012, 0.0)).r * 0.65 + texture(grain, over * vec2(0.23, 0.42) - vec2(TIME * 0.002, 0.0)).g * 0.35;
	color = mix(color, veil_light.rgb, smoothstep(0.5, 0.82, wisps) * veil * smoothstep(0.03, 0.25, d.y));
	color = mix(color, disc.rgb, (smoothstep(0.9975, 0.9985, near) + smoothstep(0.985, 0.9975, near) * 0.25) * disc_strength);
	ALBEDO = color;
}
