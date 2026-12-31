shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec4 light : hint_color = vec4(1.0);
// The haze of the environment leaves unshaded materials out.
uniform vec4 haze : hint_color = vec4(0.8, 0.9, 0.95, 1.0);
uniform float haze_end = 1000.0;
varying vec3 world;

void vertex() {
	world = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// The island is roughly a rounded box, so distance to it approximates depth.
	vec2 q = vec2(world.x / 98.0, world.z / 70.0);
	q *= q;
	float shore = sqrt(sqrt(dot(q, q)));
	float ripple = sin(world.x * 1.3 + TIME) * sin(world.z * 1.7 - TIME * 0.7);
	ALBEDO = (mix(vec3(0.42, 0.82, 0.86), vec3(0.2, 0.55, 0.76), smoothstep(0.75, 1.5, shore)) + smoothstep(0.86, 1.0, ripple) * 0.1) * light.rgb;
	ALPHA = mix(0.72, 1.0, smoothstep(0.7, 1.1, shore));
	ALBEDO = mix(ALBEDO, haze.rgb, sqrt(smoothstep(2.0, haze_end, length(VERTEX))));
}
