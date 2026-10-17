shader_type canvas_item;
// Binocular mask (GHLens): black outside two overlapping circles, soft inked rim. aspect = width / height.
uniform float aspect = 1.7778;
uniform float radius = 0.42;
uniform float sep = 0.29;
uniform vec4 ink : source_color = vec4(0.086, 0.071, 0.059, 1.0);
void fragment() {
	vec2 q = (UV - 0.5) * vec2(aspect, 1.0);
	float d = min(length(q - vec2(-sep, 0.0)), length(q - vec2(sep, 0.0)));
	float a = smoothstep(radius - 0.012, radius, d);
	float rim = smoothstep(radius - 0.05, radius - 0.012, d) * (1.0 - a) * 0.55;
	COLOR = vec4(ink.rgb, max(a, rim));
}
