shader_type canvas_item;
// Cheap "ink drawing" pass over the finished 3D frame (works in the Compatibility renderer):
// luminance Sobel edges -> dark ink lines, slight posterise, cold desaturated grade,
// paper grain and a soft vignette. Edges weaken in flat foggy areas by themselves.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float line_strength : hint_range(0.0, 2.0) = 0.45;
uniform float line_threshold : hint_range(0.0, 0.5) = 0.13;
// Soft mask over the Watcher's face (set every frame by main.gd from his head bone), so the Sobel pass
// doesn't draw heavy ink across his eye sockets and cheeks up close. face_radius is in screen-height units.
uniform vec2 face_uv = vec2(-10.0, -10.0);
uniform float face_radius = 0.0;
uniform float face_ink = 0.12;     // ink multiplier at the centre of the face mask
// Second soft mask, an upright ellipse over the revenant's head and chest (set by main.gd), so the ghost's
// overlapping shroud layers don't pick up hard ink bands across the chest/face. Radii in screen-height units.
uniform vec2 ghost_uv = vec2(-10.0, -10.0);
uniform vec2 ghost_radius = vec2(0.0, 0.0);
uniform float ghost_ink = 0.3;
uniform float desaturate : hint_range(0.0, 1.0) = 0.35;
uniform vec3 tint = vec3(0.93, 0.97, 1.04);
uniform float grain : hint_range(0.0, 0.2) = 0.045;
uniform float vignette : hint_range(0.0, 1.0) = 0.45;
uniform float posterize_steps = 24.0;

float lum(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * 1.1;
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float tl = lum(texture(screen_tex, SCREEN_UV + px * vec2(-1, -1)).rgb);
	float tc = lum(texture(screen_tex, SCREEN_UV + px * vec2(0, -1)).rgb);
	float tr = lum(texture(screen_tex, SCREEN_UV + px * vec2(1, -1)).rgb);
	float ml = lum(texture(screen_tex, SCREEN_UV + px * vec2(-1, 0)).rgb);
	float mr = lum(texture(screen_tex, SCREEN_UV + px * vec2(1, 0)).rgb);
	float bl = lum(texture(screen_tex, SCREEN_UV + px * vec2(-1, 1)).rgb);
	float bc = lum(texture(screen_tex, SCREEN_UV + px * vec2(0, 1)).rgb);
	float br = lum(texture(screen_tex, SCREEN_UV + px * vec2(1, 1)).rgb);
	float gx = (tr + 2.0 * mr + br) - (tl + 2.0 * ml + bl);
	float gy = (bl + 2.0 * bc + br) - (tl + 2.0 * tc + tr);
	float edge = sqrt(gx * gx + gy * gy);
	// relative to local brightness so dark areas still get lines
	float l = lum(c);
	edge = edge / (0.45 + l);
	float ink = smoothstep(line_threshold, line_threshold * 3.0, edge) * line_strength;
	if (face_radius > 0.0) {
		vec2 d = (SCREEN_UV - face_uv) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
		d.y *= 0.8;   // a little taller than wide
		float m = smoothstep(face_radius, face_radius * 0.55, length(d));
		ink *= mix(1.0, face_ink, m);
	}
	if (ghost_radius.x > 0.0) {
		vec2 d = (SCREEN_UV - ghost_uv) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0) / ghost_radius;
		float m = smoothstep(1.0, 0.55, length(d));
		ink *= mix(1.0, ghost_ink, m);
	}

	vec3 g = mix(c, vec3(l), desaturate) * tint;
	g = floor(g * posterize_steps + 0.5) / posterize_steps * 0.35 + g * 0.65;
	g *= 1.0 - clamp(ink, 0.0, 0.85);

	float n = hash(floor(FRAGCOORD.xy) + vec2(floor(TIME * 12.0) * 17.0, 0.0)) - 0.5;
	g += n * grain;
	vec2 v = SCREEN_UV - 0.5;
	g *= 1.0 - vignette * dot(v, v) * 1.6;
	COLOR = vec4(g, 1.0);
}
