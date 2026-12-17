shader_type canvas_item;
// A1-TH5 Jelly Joy sky overlay. Dreamy falling sweets over the harbour sky.
// Palette: murky grey / brown / blue, with a spare dusty-rose (from the existing
// I.jelly_joy tin) as the only warm note. Hook as a full-screen ColorRect on a
// CanvasLayer above the world, or sample over a sky plate.
// When copied into the game, keep this file next to jelly_joy_sky.tscn.

uniform float aspect = 1.7778;
uniform float density : hint_range(0.0, 2.0) = 1.0;
uniform float speed : hint_range(0.02, 0.6) = 0.11;
uniform float glow : hint_range(0.0, 2.0) = 0.55;
uniform vec4 candy_rose : source_color = vec4(0.55, 0.38, 0.42, 0.72);
uniform vec4 candy_slate : source_color = vec4(0.40, 0.46, 0.52, 0.62);
uniform vec4 wrap_col : source_color = vec4(0.74, 0.71, 0.64, 0.55);
uniform vec4 mist : source_color = vec4(0.45, 0.47, 0.52, 0.10);
uniform float time_offset = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

// Soft lozenge in local uv (-0.5..0.5), plus wrap twists at the ends.
float lozenge(vec2 p, float stretch) {
	vec2 q = p;
	q.x *= stretch;
	float body = 1.0 - smoothstep(0.18, 0.28, length(q));
	// paper-wrap tabs
	float tabs = (1.0 - smoothstep(0.08, 0.16, abs(p.y)))
		* (1.0 - smoothstep(0.28, 0.40, abs(p.x)));
	return max(body, tabs * 0.7);
}

void fragment() {
	vec2 uv = UV;
	vec2 p = (uv - 0.5) * vec2(aspect, 1.0);
	float t = TIME + time_offset;
	vec4 col = vec4(0.0);

	// drifting mist, very soft
	float m = vnoise(p * 1.4 + vec2(0.0, t * 0.03)) * vnoise(p * 2.7 - vec2(t * 0.02, 0.0));
	col = mix(col, mist, m * mist.a * 0.8);

	// three depth layers of falling sweets
	for (int layer = 0; layer < 3; layer++) {
		float lf = float(layer);
		float scale = 4.5 + lf * 2.4;
		float spd = speed * (0.55 + lf * 0.4);
		float sway = 0.08 + lf * 0.04;
		vec2 cell = uv * vec2(scale * aspect * 0.55, scale);
		cell.y -= t * spd * scale;
		cell.x += sin(t * (0.35 + lf * 0.1) + floor(cell.y) * 1.7) * sway;
		vec2 id = floor(cell);
		vec2 f = fract(cell) - 0.5;
		float rnd = hash(id + 17.0 * lf);
		if (rnd > 0.22 * density + lf * 0.05) {
			continue;
		}
		float ang = (rnd - 0.5) * 1.2 + t * (rnd * 0.2 - 0.05);
		float ca = cos(ang);
		float sa = sin(ang);
		vec2 rp = vec2(ca * f.x - sa * f.y, sa * f.x + ca * f.y);
		float sz = 0.55 + rnd * 0.6;
		float shape = lozenge(rp / sz, 1.7);
		if (shape <= 0.0) {
			continue;
		}
		vec4 candy = mix(candy_rose, candy_slate, step(0.5, hash(id + 3.1)));
		// wrap is slightly paler at the tips
		float tip = smoothstep(0.18, 0.34, abs(rp.x / sz));
		candy = mix(candy, wrap_col, tip * 0.7);
		float a = shape * candy.a * (0.85 - lf * 0.15);
		// soft glow halo
		float halo = lozenge(rp / (sz * 1.55), 1.7) * glow * 0.25 * (1.0 - lf * 0.2);
		col.rgb = mix(col.rgb, candy.rgb, a * (1.0 - col.a) + halo);
		col.a = col.a + a * (1.0 - col.a) + halo * 0.4;
	}

	// a few glints (sedation-as-joy: quiet, not neon)
	float gl = pow(max(0.0, vnoise(p * 9.0 + t * 0.15) - 0.78), 2.0) * 0.35;
	col.rgb += vec3(0.85, 0.84, 0.80) * gl;
	col.a = clamp(col.a, 0.0, 0.95);
	COLOR = col;
}
