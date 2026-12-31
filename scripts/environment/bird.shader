shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 plumage : hint_color = vec4(0.95, 0.955, 0.96, 1.0);

void vertex() {
	float flap = sin(TIME * 9.0 + INSTANCE_CUSTOM.x * 6.28) * step(0.3, fract(TIME * 0.17 + INSTANCE_CUSTOM.x));
	VERTEX.y += abs(VERTEX.x) * (0.25 + flap * 0.8);
}

void fragment() {
	ALBEDO = plumage.rgb;
}
