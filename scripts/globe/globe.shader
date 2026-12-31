shader_type spatial;
render_mode specular_disabled;
// The Earth with the playable countries marked; `chosen` picks one of them.

uniform sampler2D map : hint_albedo;
// The place of a country in the list, times nine, and the smooth cover of all.
uniform sampler2D ids;
uniform sampler2D edges;
uniform float chosen = 0.0;
uniform vec4 gold : hint_color = vec4(1.0, 0.72, 0.2, 1.0);

void fragment() {
	vec3 color = texture(map, UV).rgb;
	float any = texture(edges, UV).r;
	float now = any * (1.0 - step(0.5, abs(texture(ids, UV).r * 255.0 / 9.0 - chosen)));
	color = mix(color, vec3(1.0, 0.93, 0.7), smoothstep(0.25, 0.6, any) * 0.34);
	float pulse = 0.78 + 0.22 * sin(TIME * 3.0);
	color = mix(color, gold.rgb, smoothstep(0.25, 0.6, now) * pulse);
	ALBEDO = color;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = gold.rgb * smoothstep(0.25, 0.6, now) * 0.35 * pulse + vec3(0.35, 0.65, 0.95) * rim * 0.6;
}
