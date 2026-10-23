shader_type spatial;
// harbour-finish (CEC 22 Oct): CEC crosshatched-ink texture layer, cecartist.com style.
// Overlay only (GeometryInstance3D.material_overlay): lays pen hatching (alpha-mixed ink) over whatever is already drawn;
// no mesh / UV / albedo change. World-space triplanar, so it needs no UVs. Hatch layers build up with the
// shade (1 stroke -> cross -> third), the sun direction comes from the scene's DirectionalLight3D.
// gl_compatibility-safe (unshaded, 1 texture, no screen reads); sits under ink_v6 outlines.
render_mode blend_mix, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D hatch_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 sun_dir = vec3(0.3, 0.8, 0.5);      // direction TO the sun, world space
uniform float strength = 0.5;                    // 0 = off
uniform float scale = 0.2;                      // tiles per metre
uniform float base_tone = 0.22;                  // hatching even on lit faces (texture feel)
uniform vec3 ink : source_color = vec3(0.20, 0.18, 0.17);   // warm grey-brown pen, never black
uniform float ground_mult = 0.55;               // up-facing ground (sand, cobbles) stays light
uniform float fade_near = 35.0;
uniform float fade_far = 95.0;
// CEC 22 Oct 9 PM: readable signs baked into the town's single vertex-colour mesh (no own material to skip)
// stay ink-free inside these world-space boxes (set by crosshatch.gd CLEAR_BOXES).
uniform int clear_count = 0;
uniform vec3 clear_min[8];
uniform vec3 clear_max[8];
varying vec3 wpos;
varying vec3 wnrm;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
vec3 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)) + vec3(1e-4); w /= (w.x + w.y + w.z);
	return texture(hatch_tex, p.zy * scale).rgb * w.x + texture(hatch_tex, p.xz * scale).rgb * w.y + texture(hatch_tex, p.xy * scale).rgb * w.z;
}
void fragment() {
	vec3 n = dot(wnrm, wnrm) > 1e-6 ? normalize(wnrm) : vec3(0.0, 1.0, 0.0);
	float shade = clamp(1.0 - (dot(n, normalize(sun_dir)) * 0.5 + 0.5), 0.0, 1.0);   // 0 lit .. 1 away
	shade = max(shade, base_tone);
	vec3 h = tri(wpos, n);
	float a = h.r * smoothstep(0.05, 0.35, shade) + h.g * smoothstep(0.45, 0.7, shade) + h.b * smoothstep(0.7, 0.9, shade);
	float dist = length(wpos - CAMERA_POSITION_WORLD);
	a = clamp(a, 0.0, 1.0) * strength * mix(1.0, ground_mult, smoothstep(0.75, 0.95, n.y)) * (1.0 - smoothstep(fade_near, fade_far, dist));
	a = clamp(a, 0.0, 0.7);
	for (int i = 0; i < 8; i++) {
		if (i >= clear_count) break;
		if (all(greaterThanEqual(wpos, clear_min[i])) && all(lessThanEqual(wpos, clear_max[i]))) a = 0.0;
	}
	ALBEDO = ink; ALPHA = a;   // blend_mix: blend_mul blacks out vertex-colour meshes under gl_compatibility
}
