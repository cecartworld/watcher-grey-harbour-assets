shader_type spatial;
// North peninsula under the lighthouse (CEC 16 Oct): rock sides, rough grass cap, displaced by noise; murky
// grey-brown-blue palette (AESTHETIC_REFERENCE: cool blue-greys, mauve-brown, ~24% ink), toon bands + hatching.
render_mode diffuse_toon, specular_disabled;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float disp = 0.14;
uniform vec4 rock : source_color = vec4(0.30, 0.31, 0.34, 1.0);
uniform vec4 rock_dark : source_color = vec4(0.17, 0.17, 0.20, 1.0);
uniform vec4 grass : source_color = vec4(0.27, 0.31, 0.27, 1.0);
uniform vec4 grass_dry : source_color = vec4(0.38, 0.36, 0.30, 1.0);
varying vec3 wpos;
varying float upness;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float n = texture(noise, w.xz * 0.045).r * 0.7 + texture(noise, w.xz * 0.19 + 0.3).r * 0.3;
	float side = 1.0 - abs(NORMAL.y);
	VERTEX += NORMAL * (n - 0.5) * disp * (0.35 + side);   // craggier on the sides
	wpos = w;
	upness = NORMAL.y;
}
void fragment() {
	float n = texture(noise, wpos.xz * 0.6).r;
	float strata = texture(noise, vec2(wpos.y * 0.9, wpos.x * 0.05)).r;
	vec3 r = mix(rock_dark.rgb, rock.rgb, smoothstep(0.3, 0.75, strata));
	vec3 gr = mix(grass.rgb, grass_dry.rgb, smoothstep(0.45, 0.7, n));
	float cap = smoothstep(0.55, 0.8, upness + (n - 0.5) * 0.4) * smoothstep(2.0, 4.5, wpos.y);
	ALBEDO = mix(r, gr, cap) * (0.85 + n * 0.3);
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	float band = nl > 0.5 ? 1.0 : (nl > 0.05 ? 0.64 : 0.36);
	float h = step(0.55, fract((FRAGCOORD.x + FRAGCOORD.y) * 0.17));
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * band * (band < 0.5 ? 0.7 + 0.3 * (1.0 - h) : 1.0) / PI;
}
