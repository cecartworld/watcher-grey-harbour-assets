shader_type spatial;
// GHThoughtCloud head. Phone-light: one low-poly sphere, unshaded, no raymarching.
// Line boil = boil_step (an integer the script bumps at ~10 fps), never the built-in clock, so lines jitter, not drift.
render_mode unshaded, cull_back, depth_draw_opaque;

uniform vec4 fog_light : source_color = vec4(0.80, 0.82, 0.84, 1.0);
uniform vec4 fog_shadow : source_color = vec4(0.40, 0.45, 0.52, 1.0);
uniform vec4 ink : source_color = vec4(0.035, 0.04, 0.05, 1.0);
uniform float boil_step = 0.0;
uniform float lump_count = 7.0;
uniform float lump_depth = 0.17;
uniform float boil_amount = 0.035;
uniform float line_width = 0.26;
uniform float hatch_px = 6.0;
// flipbook projection
uniform sampler2D flipbook : source_color, filter_linear, repeat_disable;
uniform vec2 grid = vec2(4.0, 2.0);
uniform float frame = 0.0;
uniform float projection = 0.0;   // 0 = pure fog, 1 = fully formed
uniform float proj_radius = 0.5;  // object-space radius the movie fills

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float h31(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float vn2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}
float vn3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(h31(i), h31(i + vec3(1,0,0)), f.x), mix(h31(i + vec3(0,1,0)), h31(i + vec3(1,1,0)), f.x), f.y);
	float b = mix(mix(h31(i + vec3(0,0,1)), h31(i + vec3(1,0,1)), f.x), mix(h31(i + vec3(0,1,1)), h31(i + vec3(1,1,1)), f.x), f.y);
	return mix(a, b, f.z);
}

void vertex() {
	vec3 d = normalize(VERTEX);
	float r = length(VERTEX);
	// scalloped thought-bubble lumps around the equator and over the crown
	float ang = atan(d.z, d.x);
	float lump = pow(abs(sin(ang * lump_count * 0.5)), 0.6) * (1.0 - abs(d.y) * 0.6);
	lump += pow(abs(sin(d.y * 4.0 + ang * 2.0)), 2.0) * 0.4 * step(0.0, d.y);
	float jit = (vn3(d * 3.0 + vec3(boil_step * 1.37)) - 0.5) * boil_amount * 2.0;
	vec3 v = d * r * (1.0 + lump * lump_depth + jit);
	v.y *= 0.82;
	VERTEX = v;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec2 sp = FRAGCOORD.xy;
	float bs = boil_step;
	// soft fog value: lit from above-front, darker under the lumps
	float lit = clamp(wn.y * 0.55 + 0.5 + (vn2(sp / 40.0 + bs * 7.1) - 0.5) * 0.18, 0.0, 1.0);
	vec3 col = mix(fog_shadow.rgb, fog_light.rgb, smoothstep(0.25, 0.85, lit));
	// pen hatching under the lumps (screen-space diagonals, wobble re-drawn every boil step)
	float hw = (vn2(sp / 18.0 + vec2(bs * 3.3, bs * 1.9)) - 0.5) * 0.6;
	float hl = fract((sp.x + sp.y) / hatch_px + hw);
	float hatch = step(hl, 0.28) * (1.0 - smoothstep(0.30, 0.48, lit));
	col = mix(col, ink.rgb, hatch * 0.75);
	// flipbook "movie on dense fog": view-facing planar projection through the cloud centre
	vec3 c = (VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float sc = length(MODEL_MATRIX[0].xyz) * proj_radius;
	vec2 uv = (VERTEX.xy - c.xy) / (sc * 2.0) + 0.5;
	uv.y = 1.0 - uv.y;
	if (projection > 0.001 && uv.x > 0.0 && uv.x < 1.0 && uv.y > 0.0 && uv.y < 1.0) {
		vec2 cell = vec2(mod(frame, grid.x), floor(frame / grid.x));
		vec4 fb = texture(flipbook, (cell + uv) / grid);
		float fog = vn2(uv * 7.0 + bs * 0.21) * 0.7 + vn2(uv * 19.0) * 0.3;
		float form = smoothstep(fog - 0.12, fog + 0.12, projection * 1.25 - 0.12);
		float vig = smoothstep(0.5, 0.32, length(uv - 0.5)) * smoothstep(0.15, 0.45, nv);
		float a = fb.a * form * vig;
		col = mix(col, mix(fog_shadow.rgb * 0.75, fog_light.rgb, 0.15) * 0.9, projection * vig * 0.18); // the fog dims like a screen
		col = mix(col, ink.rgb, a * 0.92);
	}
	// boiling ink contour
	float w = line_width + (vn2(sp / 9.0 + vec2(bs * 5.7, bs * 2.3)) - 0.5) * 0.16;
	float rim = smoothstep(w + 0.03, w - 0.03, nv);
	col = mix(col, ink.rgb, rim);
	ALBEDO = col;
}
