// Shared code for the revenant ghost passes (see revenant_ghost.gdshader / revenant_ghost_depth.gdshader).

uniform vec3 body_color : source_color = vec3(0.80, 0.86, 0.92);
uniform vec3 glow_color : source_color = vec3(0.62, 0.80, 1.0);
uniform float base_alpha : hint_range(0.0, 1.0) = 0.62;
uniform float rim_alpha : hint_range(0.0, 1.0) = 0.45;
uniform float rim_power = 2.4;
uniform float glow_energy = 0.85;
uniform float rim_energy = 1.9;
uniform float fray : hint_range(0.0, 1.0) = 1.0;      // 0 for the face / hands
uniform float wisp_amp = 0.035;
uniform float fade_bottom = 0.05;                      // model-space height where it is fully gone
uniform float fade_top = 0.75;                         // ... and fully present
uniform float pulse = 1.0;
uniform float mist = 0.0;                              // 0..1: drifting noise thins the surface into mist (face / hands)
uniform float hollow = 0.0;                            // 1: dark socket with a faint cold pinpoint (eyes)
uniform float pinpoint = 0.6;
uniform float face_veil = 0.0;                        // 1: the face inside the hood becomes one soft, slowly drifting glow (no features)
uniform vec3 face_center = vec3(0.0, 1.6, 0.05);       // model space, updated per frame from the head bone
uniform float face_radius = 0.15;
uniform float inner_dark = 0.0;                        // 1: back faces (inside of the hood / sleeves) read as deep shadow
uniform float face_shadow = 0.0;                       // 1: the face is a dark, smoky hollow inside the cowl (round 3)
uniform float depth_push = 0.0;                        // depth pass only: push away from the camera so the colour pass wins ties                             // set from script for a slow "breath" of light

varying vec3 v_obj;
varying float v_tatter;

float hash3(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float vnoise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1,0,0)), f.x), mix(hash3(i + vec3(0,1,0)), hash3(i + vec3(1,1,0)), f.x), f.y),
	           mix(mix(hash3(i + vec3(0,0,1)), hash3(i + vec3(1,0,1)), f.x), mix(hash3(i + vec3(0,1,1)), hash3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { return vnoise(p) * 0.55 + vnoise(p * 2.13 + 7.1) * 0.3 + vnoise(p * 4.7 + 3.3) * 0.15; }

void vertex() {
	v_tatter = COLOR.r * fray;
	float low = 1.0 - smoothstep(0.1, 0.9, VERTEX.y);
	float k = max(v_tatter, low * 0.6 * fray);
	float t = TIME * 0.6;
	// wisps: frayed parts breathe outward and stream back/up a little
	float n = fbm(VERTEX * 3.0 + vec3(0.0, -t, t * 0.5));
	VERTEX += NORMAL * (n - 0.45) * wisp_amp * k * 2.0;
	VERTEX.y += sin(TIME * 1.7 + VERTEX.x * 9.0 + VERTEX.z * 7.0) * 0.012 * k;
	VERTEX.z -= (0.5 + 0.5 * sin(TIME * 2.3 + VERTEX.y * 11.0)) * 0.03 * k;
	v_obj = VERTEX;
	if (depth_push > 0.0) {
		vec3 cam_obj = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
		VERTEX += normalize(VERTEX - cam_obj) * depth_push;
	}
}

void ghost_fragment(inout vec3 albedo, inout vec3 emission, inout float alpha, vec3 normal, vec3 view, bool front, out float rough) {
	float t = TIME * 0.35;
	float n = fbm(v_obj * 9.0 + vec3(0.0, -t * 2.0, t));
	// ragged holes near the open edges, tattered strips at the hem
	float cut = v_tatter * 0.95 - 0.12;
	if (n < cut) { discard; }
	float h = smoothstep(fade_bottom, fade_top, v_obj.y + (n - 0.5) * 0.25 * fray);
	float fres = pow(1.0 - clamp(abs(dot(normal, view)), 0.0, 1.0), rim_power);
	float edge_glow = smoothstep(cut, cut + 0.12, n) < 1.0 ? (1.0 - smoothstep(cut, cut + 0.12, n)) : 0.0;
	rough = 0.6;
	albedo = body_color * 0.35;
	emission = glow_color * pulse * (glow_energy * (0.65 + 0.35 * n) + rim_energy * fres + 1.2 * edge_glow * step(0.02, v_tatter)) * h + body_color * 0.08;
	alpha = clamp((base_alpha * (0.75 + 0.5 * n) + rim_alpha * fres) * h * (1.0 - 0.45 * v_tatter * (1.0 - n)), 0.0, 0.95);
	if (mist > 0.0) {
		// slow drifting vapour: patches thin out and the light softens, so features dissolve rather than read as a mask
		float m = fbm(v_obj * 16.0 + vec3(0.0, -TIME * 0.45, TIME * 0.2));
		float thin = smoothstep(0.25, 0.75, m);
		alpha *= mix(1.0, 0.35 + 0.65 * thin, mist);
		emission *= mix(1.0, 0.7 + 0.45 * thin, mist);
	}
	if (face_veil > 0.0) {
		// flatten the MPFB face into vapour: uniform emissive glow, almost no albedo (so lighting can't model a nose or mouth),
		// denser alpha so the street doesn't show through the head
		float w = face_veil * (1.0 - smoothstep(face_radius * 0.6, face_radius, distance(v_obj, face_center)));
		float m2 = fbm(v_obj * 7.0 + vec3(0.0, -TIME * 0.3, TIME * 0.15));
		albedo = mix(albedo, body_color * 0.05, w);
		// brighter brow, fading into a shadowed hollow toward the chin; the mist drifts upward through it
		float brow = smoothstep(-0.09, 0.06, v_obj.y - face_center.y);
		emission = mix(emission, glow_color * pulse * (0.4 + 0.25 * brow + 0.28 * m2) + body_color * 0.06, w);
		alpha = mix(alpha, 0.9 + 0.06 * m2, w);
		rough = mix(rough, 1.0, w);
	}
	if (face_shadow > 0.0) {
		// round 3: the face is a hollow of shadow inside the cowl: near-black smoke, darker toward the brow (under the
		// brim), with only a breath of cold light drifting through it, so no nose, lips or doll cheeks can read
		float w = face_shadow * (1.0 - smoothstep(face_radius * 0.75, face_radius * 1.15, distance(v_obj, face_center)));
		float m3 = fbm(v_obj * 11.0 + vec3(0.0, -TIME * 0.35, TIME * 0.12));
		float under_brim = smoothstep(-0.06, 0.07, v_obj.y - face_center.y);
		albedo = mix(albedo, vec3(0.01, 0.012, 0.018), w);
		emission = mix(emission, glow_color * pulse * (0.05 + 0.09 * m3) * (1.0 - 0.7 * under_brim), w);
		alpha = mix(alpha, 0.93, w);
		rough = mix(rough, 1.0, w);
	}
	if (inner_dark > 0.0 && !front) {
		// inside of the hood and sleeves: shadowed cloth with a faint cold edge
		float m4 = fbm(v_obj * 6.0 + vec3(0.0, -TIME * 0.2, 0.0));
		albedo = mix(albedo, vec3(0.015, 0.02, 0.03), inner_dark);
		emission = mix(emission, glow_color * pulse * (0.04 + 0.05 * m4), inner_dark);
		alpha = mix(alpha, 0.9, inner_dark);
	}
	if (hollow > 0.0) {
		// sockets: black voids with a faint cold glow deep inside (soft, not a pupil)
		float facing = clamp(dot(normal, view), 0.0, 1.0);
		albedo = mix(albedo, vec3(0.0, 0.0, 0.01), hollow);
		emission = mix(emission, glow_color * pinpoint * pulse * (0.6 * pow(facing, 3.0) + 0.4 * pow(facing, 10.0)), hollow);
		alpha = mix(alpha, 0.95, hollow);
	}
}
