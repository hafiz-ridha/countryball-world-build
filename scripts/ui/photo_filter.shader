shader_type canvas_item;
// Photo filters: 0 none, 1 warm, 2 cool, 3 old print, 4 black and white.

uniform int kind = 0;

void fragment() {
	vec3 c = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;
	float grey = dot(c, vec3(0.3, 0.59, 0.11));
	if (kind == 1) {
		c = mix(c, c * vec3(1.14, 1.02, 0.84) + vec3(0.03, 0.01, 0.0), 0.9);
	} else if (kind == 2) {
		c = mix(c, c * vec3(0.86, 1.0, 1.16) + vec3(0.0, 0.01, 0.03), 0.9);
	} else if (kind == 3) {
		c = mix(vec3(grey) * vec3(1.08, 0.94, 0.74) + vec3(0.05, 0.03, 0.0), c, 0.18);
		c *= 1.0 - 0.45 * smoothstep(0.45, 0.85, length(SCREEN_UV - vec2(0.5)));
	} else if (kind == 4) {
		c = vec3(smoothstep(0.02, 0.98, grey));
	}
	COLOR = vec4(c, 1.0);
}
