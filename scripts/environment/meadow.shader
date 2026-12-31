shader_type spatial;
render_mode specular_disabled, vertex_lighting, cull_disabled;
// Tufts of grass and flowers round the player. UV.y is 0 at the tip and 1 at
// the root, as in the grass of Walter H. Palladino and of GDQuest (both MIT);
// they bend away from whoever walks there. No textures. See docs/CREDITS.md.

uniform float night = 0.0;
uniform float wind = 0.6;
uniform float snow = 0.0;
// x and z of the player, and of the second player.
uniform vec4 walkers = vec4(0.0);
uniform float reach = 30.0;

void vertex() {
	vec3 at = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float tip = 1.0 - UV.y;
	// Small at the edge of the circle, so nothing springs up.
	float shown = 1.0 - smoothstep(reach * 0.6, reach * 0.95, distance(at.xz, walkers.xy));
	VERTEX.y -= (1.0 - shown) * tip * UV.x + (1.0 - shown) * 0.06;
	float gust = 0.6 + 0.6 * sin(at.x * 0.16 + at.z * 0.11 - TIME * 1.3);
	VERTEX.x += (sin(TIME * 2.1 + at.x * 0.9 + at.z * 0.4) * 0.4 + gust * 0.6) * wind * tip * 0.13;
	VERTEX.z += cos(TIME * 1.7 + at.z * 0.8) * wind * tip * 0.05;
	vec2 one = at.xz - walkers.xy;
	vec2 two = at.xz - walkers.zw;
	float push = (1.0 - smoothstep(0.45, 1.15, length(one))) * tip;
	float push_too = (1.0 - smoothstep(0.45, 1.15, length(two))) * tip;
	VERTEX.xz += normalize(one + vec2(0.001)) * push * 0.34 + normalize(two + vec2(0.001)) * push_too * 0.34;
	VERTEX.y -= (push + push_too) * UV.x * 0.6;
	COLOR.rgb = mix(COLOR.rgb, vec3(0.95, 0.97, 1.0), snow * 0.8 * tip);
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	ALBEDO = COLOR.rgb;
}
