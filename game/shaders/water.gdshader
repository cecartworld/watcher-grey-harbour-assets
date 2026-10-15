shader_type spatial;
render_mode cull_disabled;
// Grey Harbour sea, comic-ink style. Works in the Compatibility (GLES3 / WebGL 2) renderer and on mobile:
//  * vertex: a slow swell of three long directional waves (Gerstner-lite: they also push the surface sideways a
//    little, so crests sharpen) plus a faint chop; one cheap pass, no textures.
//  * fragment: analytic swell normals + two scrolling value-noise normal layers, banded (cel) shading, and thin
//    pale crest streaks along the swell that the ink post pass outlines like drawn wave lines.

uniform vec3 deep : source_color = vec3(0.025, 0.034, 0.042);
uniform vec3 shallow : source_color = vec3(0.075, 0.09, 0.10);
uniform vec3 crest_color : source_color = vec3(0.30, 0.34, 0.38);
uniform float swell_height = 0.16;       // metres, sum of the three waves is about +-2x this
uniform float swell_speed = 1.0;
uniform float chop_scale = 0.35;
uniform float chop_speed = 0.05;
uniform float crest_amount : hint_range(0.0, 1.0) = 0.8;
uniform float bands = 4.0;               // cel bands on the light term (0 = smooth)
// v6: the swell fades to a flat sea toward the edge of the 260 m Water plane, so the flat outer ring (main.gd
// _setup_sea_ring, same material, out to the whale band) meets it without a seam
uniform vec2 plane_center = vec2(0.0, -15.0);
uniform vec2 plane_half = vec2(130.0, 130.0);
uniform float edge_fade = 35.0;

varying vec3 v_world;
varying float v_swell;

// direction (xz), wavelength (m), relative amplitude
const vec4 W0 = vec4(0.94, -0.34, 26.0, 1.0);
const vec4 W1 = vec4(0.55, -0.83, 15.0, 0.55);
const vec4 W2 = vec4(-0.2, -0.98, 9.0, 0.3);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float chop(vec2 p, float t) {
	return noise(p * chop_scale + t * chop_speed * vec2(1.0, 0.6)) * 0.6
		+ noise(p * chop_scale * 2.7 - t * chop_speed * vec2(0.4, 1.3)) * 0.4;
}

// height, d/dx, d/dz and the sideways push of one wave
void wave(vec4 w, vec2 p, float t, inout float hgt, inout vec2 grad, inout vec2 push) {
	vec2 d = normalize(w.xy);
	float k = 6.2831853 / w.z;
	float c = sqrt(9.81 / k) * 0.35 * swell_speed;   // slowed-down deep-water speed: a lazy swell
	float ph = k * (dot(d, p) - c * t);
	float a = swell_height * w.w;
	hgt += a * sin(ph);
	grad += d * (a * k * cos(ph));
	push += d * (a * 0.6 * cos(ph));
}

void swell(vec2 p, float t, out float hgt, out vec2 grad, out vec2 push) {
	hgt = 0.0; grad = vec2(0.0); push = vec2(0.0);
	wave(W0, p, t, hgt, grad, push);
	wave(W1, p, t, hgt, grad, push);
	wave(W2, p, t, hgt, grad, push);
}

float edge_k(vec2 p) {
	vec2 d = plane_half - abs(p - plane_center);
	return smoothstep(0.5, edge_fade, min(d.x, d.y));
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float hgt; vec2 grad; vec2 push;
	swell(wp.xz, TIME, hgt, grad, push);
	float ek = edge_k(wp.xz);
	VERTEX.xz += push * ek;
	VERTEX.y += (hgt + (chop(wp.xz, TIME) - 0.5) * 0.08) * ek;
	v_swell = hgt * ek / (swell_height * 1.85);
	v_world = wp;
}

void fragment() {
	vec2 p = v_world.xz;
	float hgt; vec2 grad; vec2 push;
	swell(p, TIME, hgt, grad, push);
	grad *= edge_k(p);
	float e = 0.15;
	float hx = chop(p + vec2(e, 0), TIME) - chop(p - vec2(e, 0), TIME);
	float hz = chop(p + vec2(0, e), TIME) - chop(p - vec2(0, e), TIME);
	vec3 nw = normalize(vec3(-grad.x - hx * 2.0, 1.0, -grad.y - hz * 2.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);

	// pale drawn streaks along the crests: thin bands of stretched noise where the swell is high
	vec2 along = vec2(-W0.y, W0.x);
	float n = noise(vec2(dot(p, along) * 0.18, dot(p, W0.xy) * 1.6) + TIME * 0.03);
	float crest = smoothstep(0.05, 0.7, v_swell) * smoothstep(0.55, 0.62, n) * (1.0 - smoothstep(0.72, 0.82, n));
	float t = clamp(v_swell * 0.5 + 0.5, 0.0, 1.0);
	if (bands > 0.0) t = floor(t * bands + 0.5) / bands;
	ALBEDO = mix(mix(deep, shallow, t), crest_color, crest * crest_amount);
	// a little self-light on the crest streaks and the swell bands so the motion still reads through the fog
	// (away from the moon's glint the lit water is too dark to show the waves)
	EMISSION = crest_color * crest * crest_amount * 1.1 + vec3(0.05, 0.06, 0.07) * t;
	ROUGHNESS = 0.45;
	METALLIC = 0.0;
	SPECULAR = 0.25;
}
