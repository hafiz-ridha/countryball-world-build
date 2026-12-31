shader_type spatial;
render_mode unshaded, shadows_disabled;
// The sea without a depth buffer: a small map of the seabed tells how deep the
// water is, so the shallows are clear and foam runs up every beach. The waves
// are the sum of sines, after "Stylized Water" by Patrick Exner (MIT); the
// bands of foam follow the idea of the water of GDQuest (MIT). See docs/CREDITS.md.

uniform vec4 light : hint_color = vec4(1.0);
uniform vec4 haze : hint_color = vec4(0.8, 0.9, 0.95, 1.0);
uniform float haze_end = 1000.0;
uniform vec4 shallow : hint_color = vec4(0.46, 0.87, 0.84, 1.0);
uniform vec4 deep : hint_color = vec4(0.1, 0.42, 0.68, 1.0);
uniform vec4 sky : hint_color = vec4(0.8, 0.92, 1.0, 1.0);
uniform vec3 toward = vec3(0.3, 0.7, 0.3);
uniform float sparkle = 1.0;
uniform sampler2D seabed : hint_black;
uniform sampler2D grain : hint_white;
// Corner of the map in the world and one over its size.
uniform vec4 frame = vec4(-140.0, -146.0, 0.003571, 0.003731);
varying vec3 place;

void vertex() {
	place = (WORLD_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float away = length(VERTEX);
	float close = 1.0 - smoothstep(30.0, 160.0, away);
	vec2 drift = vec2(TIME * 0.012, TIME * 0.008);
	vec3 a = texture(grain, place.xz * 0.028 + drift).rgb;
	vec3 b = texture(grain, place.zx * 0.061 - drift * 1.7).rgb;
	float depth = (0.5 - texture(seabed, (place.xz - frame.xy) * frame.zw).r) * 6.0;
	// Beyond the map there is only open sea.
	vec2 rim = abs((place.xz - frame.xy) * frame.zw - 0.5);
	depth = mix(depth, 3.0, smoothstep(0.44, 0.49, max(rim.x, rim.y)));
	float swell = sin(place.x * 0.42 + place.z * 0.18 + TIME * 0.9) + sin(place.z * 0.55 - place.x * 0.13 + TIME * 0.7);
	// Clear over the sand, then turquoise, then blue.
	float d = depth + (a.r - 0.5) * 0.7;
	vec3 color = mix(shallow.rgb, deep.rgb, smoothstep(0.3, 3.0, d) * 0.75 + smoothstep(120.0, 420.0, away) * 0.25);
	color += swell * 0.018 * close;
	// Patches of light on the shallow floor and foam that comes and goes.
	float cells = a.b * b.b;
	color += vec3(0.75, 0.95, 0.85) * smoothstep(0.42, 0.75, cells) * 0.2 * (1.0 - smoothstep(0.4, 2.4, depth)) * close;
	float wash = depth - 0.1 - 0.12 * sin(TIME * 0.8 + a.r * 6.0);
	float foam = smoothstep(0.2, 0.08, wash + a.g * 0.12) * (0.3 + 0.7 * smoothstep(0.35, 0.62, a.b * 0.6 + b.g * 0.6)) * mix(0.35, 1.0, smoothstep(-0.35, 0.0, sin(TIME * 0.5 + a.r * 5.0)));
	float line = smoothstep(0.07, 0.0, abs(fract(depth * 1.05 + TIME * 0.11 + a.r * 0.55) - 0.5)) * smoothstep(1.5, 0.45, depth) * smoothstep(0.35, 0.6, b.g);
	foam = clamp(foam + line * 0.75, 0.0, 1.0);
	// The sky lies on the water where one looks along it, the sun glitters.
	vec3 eye = normalize((CAMERA_MATRIX * vec4(VERTEX, 0.0)).xyz);
	vec3 bump = normalize(vec3(a.g - 0.5 + (b.r - 0.5) * 0.7, 2.6, b.g - 0.5 + (a.r - 0.5) * 0.7));
	float skim = pow(1.0 - clamp(-eye.y, 0.0, 1.0), 4.0);
	color = mix(color, sky.rgb, skim * 0.4);
	color *= light.rgb;
	color += light.rgb * smoothstep(0.93, 0.985, dot(reflect(eye, bump), toward)) * sparkle * 0.55 * smoothstep(0.42, 0.6, b.g);
	color = mix(color, light.rgb * 0.98, foam * 0.85);
	ALBEDO = mix(color, haze.rgb, sqrt(smoothstep(2.0, haze_end, away)));
	ALPHA = clamp(mix(0.42, 1.0, smoothstep(0.0, 2.2, depth)) + foam * 0.5 + skim * 0.3, 0.0, 1.0);
}
