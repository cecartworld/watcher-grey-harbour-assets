shader_type spatial;
// Grey Harbour v6 look: an in-game stand-in for Ops' Blender compositor (world-expansion-v6/AESTHETIC_REFERENCE.md):
//  * depth Sobel-style outline (depth step + depth crease) with a depth fade: full ink near, `far_ink` far away,
//  * luminance-threshold parallel hatching in the darks and cross-hatching in the deepest darks (procedural lines,
//    the same 45 deg pattern as Ops' gh_hatch / gh_crosshatch images, so no textures to ship or sample),
//  * a light static paper grain.
// Drawn on a full-screen quad (MeshInstance3D, scripts/look_v6.gd) as the FIRST transparent object
// (render_priority -128): it reads the opaque frame (hint_screen_texture) and the depth buffer (hint_depth_texture),
// both of which the Compatibility renderer provides; the revenant ghost, mist, spout and UI draw after it, untouched.
// The v5 canvas ink (shaders/ink_post.gdshader) still does the colour grade, vignette and the light luminance lines.
// Cost: one screen copy + one depth copy (Godot makes them once per frame), 5 depth taps + 1 colour tap per pixel,
// all ALU otherwise. `quality` 0 drops the crease term and the cross-hatch (3 depth taps) for weak phones.
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, skip_vertex_transform, fog_disabled, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float ink_strength : hint_range(0.0, 1.0) = 0.9;
uniform float edge_lo = 0.035;          // relative depth step where a line starts
uniform float edge_hi = 0.09;
uniform float crease_lo = 0.012;        // relative depth crease (2nd derivative) = fold / corner lines
uniform float crease_hi = 0.04;
uniform float line_px = 1.0;            // tap offset in pixels at 720p (scales with the screen height)
uniform float near_full = 8.0;          // metres: full ink up to here
uniform float far_fade = 120.0;         // ... fading to far_ink by here
uniform float far_ink = 0.35;
uniform vec3 ink_color : source_color = vec3(0.035, 0.035, 0.045);
uniform float hatch_lum = 0.2;          // sRGB luminance below which parallel hatching starts
uniform float cross_lum = 0.1;          // ... and cross-hatching
uniform float hatch_strength = 0.45;
uniform float cross_strength = 0.4;
uniform float hatch_px = 5.0;           // line spacing in pixels at 720p
uniform float grain_amount = 0.06;
uniform int quality = 1;
uniform bool screen_srgb = false;       // checked on screen (2 Oct): the Compatibility screen copy is already in the same space as ALBEDO; true = treat it as sRGB
// soft masks (main.gd sets them every frame, same as on the canvas ink): keep the Watcher's face clean
uniform vec2 face_uv = vec2(-10.0, -10.0);
uniform float face_radius = 0.0;
uniform float face_ink = 0.1;

float lin_depth(vec2 uv, mat4 inv_proj) {
	float d = textureLod(depth_tex, uv, 0.0).r;
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return -v.z / v.w;
}
vec3 to_lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
// anti-aliased line pattern: 1 on a line, 0 between
float lines(float t, float spacing, float width) {
	float f = abs(fract(t / spacing) - 0.5) * spacing;   // distance in px to the nearest line centre
	return 1.0 - smoothstep(width * 0.5 - 0.6, width * 0.5 + 0.6, f);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 vp = 1.0 / VIEWPORT_SIZE;
	float sc = VIEWPORT_SIZE.y / 720.0;
	vec2 o = vp * line_px * max(sc, 0.75);
	vec3 c = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	float dc = lin_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	float dl = lin_depth(SCREEN_UV - vec2(o.x, 0.0), INV_PROJECTION_MATRIX);
	float dr = lin_depth(SCREEN_UV + vec2(o.x, 0.0), INV_PROJECTION_MATRIX);
	float dmin = min(dc, min(dl, dr));
	float step_ = max(abs(dl - dc), abs(dr - dc));
	float crease = abs(dl + dr - 2.0 * dc);
	if (quality > 0) {
		float du = lin_depth(SCREEN_UV - vec2(0.0, o.y), INV_PROJECTION_MATRIX);
		float dd = lin_depth(SCREEN_UV + vec2(0.0, o.y), INV_PROJECTION_MATRIX);
		dmin = min(dmin, min(du, dd));
		step_ = max(step_, max(abs(du - dc), abs(dd - dc)));
		crease = max(crease, abs(du + dd - 2.0 * dc));
	}
	float rel = step_ / max(dmin, 0.05);
	float ink = smoothstep(edge_lo, edge_hi, rel);
	if (quality > 0) ink = max(ink, smoothstep(crease_lo, crease_hi, crease / max(dmin, 0.05)) * 0.8);
	ink *= mix(1.0, far_ink, smoothstep(near_full, far_fade, dmin));
	if (face_radius > 0.0) {
		vec2 d = (SCREEN_UV - face_uv) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
		d.y *= 0.8;
		ink *= mix(1.0, face_ink, smoothstep(face_radius, face_radius * 0.55, length(d)));
	}
	ink *= ink_strength;

	// hatching in the darks, cross-hatching in the deepest darks (screen space, like a drawn page)
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	vec2 fp = FRAGCOORD.xy / max(sc, 0.75);
	float far_k = mix(1.0, 0.5, smoothstep(near_full, far_fade, dc));
	float h = lines(fp.x + fp.y, hatch_px * 1.414, 1.3) * smoothstep(hatch_lum, hatch_lum * 0.45, l) * hatch_strength * far_k;
	float x = 0.0;
	if (quality > 0) x = lines(fp.x - fp.y, hatch_px * 1.414, 1.2) * smoothstep(cross_lum, cross_lum * 0.4, l) * cross_strength * far_k;
	vec3 g = c * (1.0 - h) * (1.0 - x);
	g = mix(g, ink_color, clamp(ink, 0.0, 0.95));
	// paper grain: static, soft, two octaves of value noise (overlay-like: darkens and lightens a touch)
	float n = vnoise(fp * 0.55) * 0.6 + vnoise(fp * 1.7) * 0.4;
	g *= 1.0 + (n - 0.5) * grain_amount * 2.0;
	ALBEDO = screen_srgb ? to_lin(clamp(g, 0.0, 1.0)) : g;
}
