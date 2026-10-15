shader_type spatial;
// Period (1840s-1920s) surfaces for the v3 town, one shared material, no textures (mobile / web friendly).
// tools/blender/build_town.py paints the vertex colour (period palette) and stores a surface "kind" in the vertex
// alpha; this shader adds soft, low-contrast procedural detail in world space:
//   1.0 plain   0.9 clapboard   0.8 brick   0.7 granite ashlar   0.6 setts / cobbles   0.5 floor planks
//   0.4 vertical planks (doors, shutters)   0.3 small-pane glazing   0.2 awning stripes   0.1 slate roof
// Detail is kept soft (no hard steps) and fades with distance / pixel footprint, so the screen-space ink pass
// (shaders/ink_post.gdshader) doesn't turn it into dashed lines or shimmer.
render_mode diffuse_burley, specular_schlick_ggx;

uniform float detail = 1.0;
uniform float fade_start = 9.0;
uniform float fade_end = 42.0;
uniform vec3 window_glow : source_color = vec3(1.0, 0.62, 0.28);
uniform float window_glow_energy = 0.9;
uniform vec3 stripe_light : source_color = vec3(0.86, 0.82, 0.72);

varying vec3 w_pos;
varying vec3 w_nrm;

float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}
// soft "groove" profile: 1 in the middle of a cell, dips smoothly to 0 at the joints
float groove(float x, float w) { float d = min(x, 1.0 - x); return smoothstep(0.0, w, d); }

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 base = COLOR.rgb;
	int kind = int(floor(COLOR.a * 10.0 + 0.5));
	vec3 n = normalize(w_nrm);
	bool vertical = abs(n.y) < 0.6;
	// 2D coordinates on the surface: walls use (along-wall, height), floors use world xz
	vec2 tang = normalize(vec2(-n.z, n.x) + vec2(1e-4, 0.0));
	vec2 uv = vertical ? vec2(dot(w_pos.xz, tang), w_pos.y) : w_pos.xz;
	float dist = length(w_pos - CAMERA_POSITION_WORLD);
	float fp = length(fwidth(uv));                   // world metres per pixel
	float near_k = (1.0 - smoothstep(fade_start, fade_end, dist)) * detail;
	float shade = 1.0;
	vec3 col = base;
	vec3 emit = vec3(0.0);
	float rough = 0.92;
	if (kind == 9) {            // clapboard: 18 cm laps, darker under each lap, slight per-board tone
		float v = uv.y / 0.18; float b = floor(v);
		float lap = smoothstep(0.62, 1.0, fract(v));
		shade = 1.0 - 0.16 * lap * (1.0 - smoothstep(0.012, 0.03, fp));
		shade *= 0.94 + 0.12 * h21(vec2(b, floor(uv.x / 3.1)));
	} else if (kind == 8) {     // brick, stretcher bond 22 x 7.5 cm, soft lighter mortar
		float v = uv.y / 0.075; float r = floor(v);
		float u = uv.x / 0.22 + 0.5 * mod(r, 2.0);
		float m = groove(fract(v), 0.16) * groove(fract(u), 0.06);
		float k = 1.0 - smoothstep(0.006, 0.02, fp);
		col = mix(vec3(0.42, 0.38, 0.33) * 0.55, base * (0.86 + 0.28 * h21(vec2(floor(u), r))), mix(1.0, m, k));
	} else if (kind == 7) {     // granite ashlar 60 x 32 cm
		float v = uv.y / 0.32; float r = floor(v);
		float u = uv.x / 0.6 + 0.37 * mod(r, 3.0);
		float m = groove(fract(v), 0.07) * groove(fract(u), 0.04);
		float k = 1.0 - smoothstep(0.01, 0.035, fp);
		shade = mix(1.0, 0.72 + 0.28 * m, k) * (0.9 + 0.2 * h21(vec2(floor(u), r))) * (0.92 + 0.16 * vn(uv * 3.0));
	} else if (kind == 6) {     // granite setts in offset rows, domed, wet-dark joints
		float v = uv.y / 0.16; float r = floor(v);
		float u = uv.x / 0.24 + 0.5 * mod(r, 2.0);
		vec2 f = vec2(fract(u), fract(v));
		float dome = groove(f.x, 0.22) * groove(f.y, 0.3);
		float k = 1.0 - smoothstep(0.008, 0.03, fp);
		float tone = 0.86 + 0.24 * h21(vec2(floor(u), r));
		shade = mix(1.0, (0.78 + 0.22 * dome) * tone, k) * (0.94 + 0.12 * vn(uv * 0.7));
		rough = mix(0.55, 0.9, dome);
	} else if (kind == 5) {     // deck / floor planks: 20 cm boards, along the longer world axis
		float v = uv.x / 0.2; float b = floor(v);
		float k = 1.0 - smoothstep(0.008, 0.03, fp);
		shade = mix(1.0, 0.8 + 0.2 * groove(fract(v), 0.08), k) * (0.88 + 0.22 * h21(vec2(b, floor(uv.y / 2.4 + h21(vec2(b)) * 3.0))));
		shade *= 0.93 + 0.14 * vn(vec2(uv.x * 8.0, uv.y * 0.6));
	} else if (kind == 4) {     // vertical boards (doors, warehouse doors, shutters, kiosk)
		float v = uv.x / 0.14; float b = floor(v);
		float k = 1.0 - smoothstep(0.008, 0.03, fp);
		shade = mix(1.0, 0.8 + 0.2 * groove(fract(v), 0.1), k) * (0.9 + 0.18 * h21(vec2(b, 3.0)));
	} else if (kind == 3) {     // small-pane shop / house windows: dark panes in painted timber sashes, a few lamp-lit
		// 24 x 30 cm panes; a heavier timber sash post every 1.2 m and a rail every 1.5 m, so a wide modern glazing
		// band reads as a row of period multi-pane sashes
		vec2 g = vec2(uv.x / 0.24, uv.y / 0.3);
		vec2 f = fract(g);
		float bar = 1.0 - groove(f.x, 0.1) * groove(f.y, 0.08);
		vec2 s2 = fract(vec2(uv.x / 1.2, uv.y / 1.5));
		float post = 1.0 - groove(s2.x, 0.06) * groove(s2.y, 0.05);
		float k = 1.0 - smoothstep(0.01, 0.04, fp);
		vec2 cell = floor(vec2(uv.x / 1.2, uv.y / 1.5));
		float lit = step(0.62, h21(cell + floor(w_pos.xz / 9.0)));
		float sky = 0.6 + 0.4 * smoothstep(0.0, 1.0, f.y);
		vec3 pane = vec3(0.05, 0.065, 0.08) * sky;
		vec3 timber = vec3(0.2, 0.14, 0.09);
		float frame = max(bar * k, post * (0.4 + 0.6 * k));
		col = mix(pane, mix(vec3(0.34, 0.26, 0.18), timber, post), frame);
		emit = window_glow * window_glow_energy * lit * (1.0 - frame) * (0.7 + 0.3 * vn(g * 1.7));
		rough = mix(0.25, 0.85, frame);
	} else if (kind == 2) {     // awning canvas: broad stripes of the paint colour and cream
		float s = fract((vertical ? uv.x : (abs(n.x) > abs(n.z) ? w_pos.z : w_pos.x)) / 0.5);
		float st = smoothstep(0.46, 0.54, s) * (1.0 - smoothstep(0.96, 1.0, s));
		col = mix(base, stripe_light, st * 0.85);
		shade = 0.95 + 0.1 * vn(uv * 4.0);
	} else if (kind == 1) {     // slate courses 12 cm
		float v = w_pos.y / 0.12; float r = floor(v);
		float k = 1.0 - smoothstep(0.006, 0.025, fp);
		shade = mix(1.0, 0.82 + 0.18 * groove(fract(v), 0.2), k) * (0.88 + 0.24 * h21(vec2(floor(uv.x / 0.3 + 0.5 * r), r)));
	}
	shade = mix(1.0, shade, near_k * 0.85 + 0.15);
	ALBEDO = col * shade;
	EMISSION = emit;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
}
