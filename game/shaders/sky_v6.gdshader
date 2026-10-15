shader_type sky;
// Grey Harbour v6 sky (Ops' look_v6.py world ramp, AESTHETIC_REFERENCE.md): dark at the horizon, then pale
// lavender-grey, cooler overhead, with soft cumulus banks just above the horizon. No TIME and no textures, so the
// sky (and its radiance) only re-renders when scripts/look_v6.gd changes a colour (the day/night blends).
// base_col follows the Environment background colour that scripts/day_night.gd sets per period.
uniform vec3 base_col : source_color = vec3(0.43, 0.47, 0.52);
uniform float horizon_dark = 0.72;
uniform float cloud_amount : hint_range(0.0, 1.0) = 0.8;
uniform vec3 cloud_shadow : source_color = vec3(0.36, 0.35, 0.42);   // lavender underside (x base_col)
uniform vec3 cloud_light : source_color = vec3(1.18, 1.17, 1.16);    // pale tops (x base_col)

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) { return vnoise(p) * 0.55 + vnoise(p * 2.1 + 3.7) * 0.3 + vnoise(p * 4.3 + 9.1) * 0.15; }

void sky() {
	float y = EYEDIR.y;
	vec3 hz = base_col * horizon_dark;
	vec3 mid = base_col * vec3(1.03, 1.0, 1.07);
	vec3 top = base_col * vec3(0.86, 0.89, 0.97);
	vec3 col = mix(hz, mid, smoothstep(-0.01, 0.1, y));
	col = mix(col, top, smoothstep(0.3, 0.95, y));
	// cloud banks on a plane above the sea: perspective squashes them toward the horizon
	vec2 p = EYEDIR.xz / max(y + 0.06, 0.04) * 0.55;
	float n = fbm(p * 1.3);
	float band = smoothstep(0.0, 0.06, y) * (1.0 - smoothstep(0.32, 0.6, y));
	float cl = smoothstep(0.48, 0.63, n) * band * cloud_amount;
	float lit = smoothstep(0.5, 0.75, fbm(p * 1.3 + vec2(0.0, 0.35)));   // brighter where the noise rises: rounded tops
	vec3 cc = mix(base_col * cloud_shadow / 0.4, base_col * cloud_light, lit);
	COLOR = mix(col, cc, cl * 0.8);
}
