shader_type spatial;
render_mode specular_disabled, vertex_lighting;
// Shared by every procedural model. The vertex alpha says what a part is:
// 1 = plain, 0.75 = wall under floodlights, 0.5 = foliage that sways, 0.25 = window lit at night, 0 = lamp.
// All of it is worked out per vertex, so that a handheld fills the screen cheaply.

uniform float night = 0.0;
uniform float wind = 0.6;
// Snow that lies on everything that looks up.
uniform float snow = 0.0;
// 0 leaves out the soft light from the sky and the ground.
uniform float finish = 1.0;
uniform vec4 sky_tint : hint_color = vec4(0.8, 0.92, 1.0, 1.0);
varying vec3 shine;

void vertex() {
	float lamp = 1.0 - step(0.125, COLOR.a);
	float window = step(0.125, COLOR.a) * (1.0 - step(0.375, COLOR.a));
	float leaf = step(0.375, COLOR.a) * (1.0 - step(0.625, COLOR.a));
	float flood = step(0.625, COLOR.a) * (1.0 - step(0.875, COLOR.a));
	shine = (COLOR.rgb * lamp + vec3(0.95, 0.56, 0.2) * window + COLOR.rgb * vec3(0.5, 0.45, 0.36) * flood) * night;
	vec3 at = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 facing = normalize((WORLD_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float up = facing.y;
	float side = 1.0 - abs(up);
	// Light from the sky above and the warm ground below, and a soft shade
	// where walls stand on the ground.
	vec3 soft_light = mix(vec3(0.8, 0.77, 0.84), vec3(1.05, 1.04, 1.0), up * 0.5 + 0.5);
	soft_light *= 1.0 - 0.2 * side * (1.0 - smoothstep(0.0, 2.4, at.y));
	soft_light *= mix(vec3(1.0), mix(vec3(0.86, 0.94, 0.98), vec3(1.12, 1.08, 0.88), smoothstep(-0.3, 0.9, up)), leaf);
	COLOR.rgb *= mix(vec3(1.0), soft_light, finish * (1.0 - lamp));
	// Edges that turn away from the eye catch the sky.
	vec3 eye = normalize(CAMERA_MATRIX[3].xyz - at);
	float rim = 1.0 - abs(dot(eye, facing));
	shine += sky_tint.rgb * rim * rim * rim * 0.14 * finish * side * (1.0 - night * 0.8);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.95, 0.97, 1.0), snow * 0.82 * smoothstep(0.45, 0.8, up) * (1.0 - lamp) * (1.0 - window));
	// Gusts roll over the land; everything tall sways with its own place in them.
	float gust = 0.65 + 0.5 * sin(at.x * 0.07 + at.z * 0.05 - TIME * 0.9);
	float phase = at.x * 0.31 + at.z * 0.23;
	float reach = leaf * wind * 0.04 * gust * clamp(VERTEX.y, 0.0, 5.0);
	VERTEX.x += sin(TIME * 1.7 + phase + VERTEX.y * 0.6) * reach;
	VERTEX.z += cos(TIME * 1.3 + phase + VERTEX.x * 0.5) * reach * 0.7;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = shine;
}
