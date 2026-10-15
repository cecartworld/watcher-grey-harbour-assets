// Full-screen ink pass: depth-edge outlines, shadow hatching, paper grain, sea-fog tint.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, fog_disabled;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 ink : source_color = vec4(0.07, 0.07, 0.08, 1.0);
uniform vec4 fog_col : source_color = vec4(0.62, 0.64, 0.66, 1.0);
uniform float edge_strength = 6.0;
uniform float fog_start = 25.0;
uniform float fog_end = 140.0;
uniform float hatch_density = 140.0;

void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }

float lin_depth(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return -v.z / v.w;
}

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 col = texture(screen_tex, uv).rgb;
	float d = lin_depth(uv, INV_PROJECTION_MATRIX);
	float dl = lin_depth(uv - vec2(px.x, 0), INV_PROJECTION_MATRIX);
	float dr = lin_depth(uv + vec2(px.x, 0), INV_PROJECTION_MATRIX);
	float du = lin_depth(uv - vec2(0, px.y), INV_PROJECTION_MATRIX);
	float dd = lin_depth(uv + vec2(0, px.y), INV_PROJECTION_MATRIX);
	float lap = abs(dl + dr + du + dd - 4.0 * d) / max(d, 0.001);
	float edge = smoothstep(0.02, 0.06, lap * edge_strength);
	float fade = 1.0 - smoothstep(fog_start, fog_end, d); // lighter ink in the distance
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	vec2 sp = FRAGCOORD.xy / hatch_density * 40.0;
	float h1 = step(0.75, fract((sp.x + sp.y) * 0.5));
	float h2 = step(0.75, fract((sp.x - sp.y) * 0.5));
	float hatch = (lum < 0.42 ? h1 : 0.0) + (lum < 0.26 ? h2 : 0.0);
	col = mix(col, ink.rgb, clamp(hatch, 0.0, 1.0) * 0.35 * fade);
	col = mix(col, ink.rgb, edge * mix(0.35, 1.0, fade));
	float sky = step(0.9999, texture(depth_tex, uv).r);
	col = mix(col, fog_col.rgb, smoothstep(fog_start, fog_end * 2.0, d) * 0.65 * (1.0 - sky));
	col *= 0.94 + 0.06 * hash(floor(FRAGCOORD.xy));
	ALBEDO = col;
}
