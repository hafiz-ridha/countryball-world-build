shader_type spatial;
render_mode specular_disabled, vertex_lighting;
// The land: the colours of its triangles, broken up by painted patches and
// strokes, with a soft line where the sand of the beach begins.

uniform float night = 0.0;
uniform float wind = 0.6;
uniform float snow = 0.0;
uniform vec4 sand : hint_color = vec4(0.92, 0.85, 0.65, 1.0);
uniform float beach = 1.0;
uniform sampler2D grain : hint_white;
varying vec3 place;
varying float level;

void vertex() {
	place = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
	level = NORMAL.y;
}

void fragment() {
	float patches = texture(grain, place.xz * 0.021).r;
	float strokes = texture(grain, place.xz * 0.17).g;
	vec3 color = COLOR.rgb;
	// The land dips into the sea: dry sand first, then wet.
	float shore = smoothstep(-0.05, -0.2, place.y + patches * 0.22) * smoothstep(0.72, 0.9, level) * beach;
	color = mix(color, sand.rgb, shore);
	color *= mix(vec3(0.9, 0.95, 0.96), vec3(1.1, 1.05, 0.94), patches);
	color *= 0.93 + 0.14 * strokes;
	color *= 1.0 - 0.17 * smoothstep(-0.44, -0.6, place.y) * shore;
	color = mix(color, vec3(0.95, 0.97, 1.0) * (0.95 + 0.06 * strokes), snow * 0.86 * smoothstep(0.45, 0.8, level) * smoothstep(0.1, 0.35, snow * 1.3 - patches * 0.4));
	ALBEDO = color;
}
