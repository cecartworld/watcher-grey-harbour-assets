shader_type canvas_item;
// Halftone-dot staring eye overlay for GHThoughtEyePushIn. amount fades it, pulse breathes the iris.
uniform float amount = 0.0;
uniform float pulse = 0.0;
uniform float cell_px = 14.0;
uniform vec2 screen_px = vec2(1280.0, 720.0);
uniform vec4 paper : source_color = vec4(0.78, 0.80, 0.82, 1.0);
uniform vec4 ink : source_color = vec4(0.035, 0.04, 0.05, 1.0);

float eye_dark(vec2 p) { // p: centred, aspect-corrected, ~-1..1
	float lid = abs(p.y) - 0.42 * (1.0 - p.x * p.x / 1.1);  // almond
	float outside = smoothstep(-0.02, 0.06, lid);
	float r = length(p);
	float iris_r = 0.30 + pulse * 0.05;
	float iris = 1.0 - smoothstep(iris_r - 0.02, iris_r + 0.02, r);
	float pupil = 1.0 - smoothstep(0.11 - pulse * 0.03, 0.13 - pulse * 0.03, r);
	float glint = 1.0 - smoothstep(0.03, 0.05, length(p - vec2(-0.09, 0.09)));
	float lidline = 1.0 - smoothstep(0.0, 0.05, abs(lid));
	float d = mix(0.12 + 0.55 * iris * (0.6 + 0.4 * r / iris_r) + pupil, 0.35, outside);
	d = max(d, lidline);
	return clamp(d - glint, 0.0, 1.0);
}

void fragment() {
	vec2 px = UV * screen_px;
	vec2 cell = floor(px / cell_px);
	vec2 cc = (cell + 0.5) * cell_px;
	vec2 p = (cc - screen_px * 0.5) / (screen_px.y * 0.5);
	float d = eye_dark(p / (0.7 + 0.3 * amount));
	float rad = sqrt(d) * 0.62 * cell_px;
	float dotm = 1.0 - smoothstep(rad - 0.8, rad + 0.8, length(px - cc));
	COLOR = vec4(mix(paper.rgb, ink.rgb, dotm), amount);
}
