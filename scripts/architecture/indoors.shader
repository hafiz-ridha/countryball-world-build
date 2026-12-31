shader_type spatial;
render_mode unshaded;
// The inside of a building, the same by day and by night: lamps from above, a
// soft shade towards the corners. Worked out per vertex, like world.shader.

void vertex() {
	float up = NORMAL.y;
	float light = 0.86 + 0.14 * up + 0.05 * NORMAL.z - 0.05 * abs(NORMAL.x);
	light *= mix(0.86, 1.0, smoothstep(0.0, 2.6, VERTEX.y) + (1.0 - smoothstep(0.0, 0.1, abs(VERTEX.y))) * step(0.5, up));
	COLOR.rgb *= light * vec3(1.03, 1.0, 0.94);
}

void fragment() {
	ALBEDO = COLOR.rgb;
}
