shader_type spatial;
// GHThoughtCloud head. Phone-light: one low-poly sphere, unshaded, no raymarching.
// Line boil = boil_step (an integer the script bumps at ~10 fps), never the built-in clock, so lines jitter, not drift.
render_mode unshaded, cull_back, depth_draw_opaque;

// opaque comic shell: warm off-white, never pure white
uniform vec4 shell_light : source_color = vec4(0.90, 0.88, 0.84, 1.0);
uniform vec4 shell_shadow : source_color = vec4(0.66, 0.64, 0.61, 1.0);
// inner "movie on dense fog" face
uniform vec4 fog_light : source_color = vec4(0.72, 0.77, 0.82, 1.0);
uniform vec4 fog_shadow : source_color = vec4(0.40, 0.46, 0.54, 1.0);
uniform float fog_mix = 0.0;      // 0 = solid shell, 1 = centre fully turned to fog (script leads projection)
uniform float fog_face = 0.55;    // nv threshold where the fog window opens
uniform vec4 ink : source_color = vec4(0.035, 0.04, 0.05, 1.0);
uniform float boil_step = 0.0;
uniform float lump_count = 9.0;
uniform float lump_depth = 0.30;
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
	// mesh already carries the big comic lobes; add bold scallops along each lobe normal + stepped boil
	vec3 n = normalize(NORMAL);
	float ang = atan(n.z, n.x);
	float scal = sqrt(abs(sin(ang * lump_count * 0.5))) * sqrt(abs(sin(n.y * lump_count * 0.35 + 0.7)));
	float jit = (vn3(VERTEX * 4.0 + vec3(boil_step * 1.37)) - 0.5) * boil_amount * 2.0;
	VERTEX += n * (scal * lump_depth * 0.22 + jit * 0.6);
	VERTEX.y *= 0.86;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec2 sp = FRAGCOORD.xy;
	float bs = boil_step;
	float lit = clamp(wn.y * 0.6 + 0.55, 0.0, 1.0);
	// opaque shell: flat comic two-tone with a soft step
	vec3 col = mix(shell_shadow.rgb, shell_light.rgb, smoothstep(0.30, 0.42, lit));
	// ink hatching on the underside only
	float hw = (vn2(sp / 18.0 + vec2(bs * 3.3, bs * 1.9)) - 0.5) * 0.6;
	float hl = fract((sp.x + sp.y) / hatch_px + hw);
	float under = 1.0 - smoothstep(0.22, 0.40, lit);
	float hatch = step(hl, 0.30) * under;
	float hl2 = fract((sp.x - sp.y) / hatch_px + hw);
	hatch = max(hatch, step(hl2, 0.25) * (1.0 - smoothstep(0.05, 0.18, lit)));
	col = mix(col, ink.rgb, hatch * 0.8);
	// centre window: shell turns to soft translucent-looking fog (noisy, boiling edge)
	vec3 c = (VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float sc = length(MODEL_MATRIX[0].xyz) * proj_radius;
	vec2 uv = (VERTEX.xy - c.xy) / (sc * 2.0) + 0.5;
	uv.y = 1.0 - uv.y;
	float edge_n = vn2(uv * 9.0 + bs * 0.37) * 0.22;
	float face = smoothstep(fog_face - 0.08, fog_face + 0.12, nv + edge_n - 0.11);
	face *= smoothstep(0.56, 0.36, length(uv - 0.5) + edge_n * 0.5);  // only the central face, shell lobes stay solid
	float fm = face * smoothstep(0.0, 1.0, fog_mix);
	if (fm > 0.001) {
		float swirl = vn2(uv * 5.0 + vec2(bs * 0.11, -bs * 0.07)) * 0.6 + vn2(uv * 13.0 - bs * 0.05) * 0.4;
		vec3 fogc = mix(fog_shadow.rgb, fog_light.rgb, swirl * 0.8 + nv * 0.25);
		fogc = mix(fogc, shell_light.rgb, 0.12 * (1.0 - nv)); // shell shows through the thin edge
		col = mix(col, fogc, fm);
		// flipbook forms inside the fog only
		if (projection > 0.001 && uv.x > 0.0 && uv.x < 1.0 && uv.y > 0.0 && uv.y < 1.0) {
			vec2 cell = vec2(mod(frame, grid.x), floor(frame / grid.x));
			vec4 fb = texture(flipbook, (cell + uv) / grid);
			float fog = vn2(uv * 7.0 + bs * 0.21) * 0.7 + vn2(uv * 19.0) * 0.3;
			float form = smoothstep(fog - 0.12, fog + 0.12, projection * 1.25 - 0.12);
			float vig = smoothstep(0.5, 0.32, length(uv - 0.5));
			col = mix(col, ink.rgb * 1.6 + fog_shadow.rgb * 0.2, fb.a * form * vig * fm * 0.9);
		}
		// inked boiling lip around the fog window
		float lip = smoothstep(0.10, 0.0, abs(face - 0.5) - 0.0) * smoothstep(0.05, 0.4, fog_mix);
		col = mix(col, ink.rgb, lip * 0.55 * step(0.5, vn2(sp / 5.0 + bs)));
	}
	// bold boiling ink contour
	float w = line_width + (vn2(sp / 9.0 + vec2(bs * 5.7, bs * 2.3)) - 0.5) * 0.16;
	float rim = smoothstep(w + 0.03, w - 0.03, nv);
	col = mix(col, ink.rgb, rim);
	ALBEDO = col;
}
