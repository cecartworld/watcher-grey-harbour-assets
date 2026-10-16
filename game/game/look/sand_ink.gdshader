shader_type spatial;
// Bureau of Sand v2 (CEC 16 Oct): real sand grain + inked toon shading instead of the flat vertex-colour look.
// Base = Ops' COLOR_0 palette x warm sand tint, x world-space grain (two noise octaves + sparkle-free speckle),
// 3 light bands, darker crevices (low ambient where normals face down/away), shadow hatching. Cheap (phones).
render_mode diffuse_toon, specular_disabled;
uniform vec4 tint : source_color = vec4(0.97, 0.88, 0.70, 1.0);
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float grain_scale = 2.2;      // texture repeats per metre (castle is ~1 m tall: fine grain)
uniform float grain_strength = 0.2;
uniform float hatch = 0.12;
varying vec3 wpos;
varying vec3 wnrm;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 n = abs(wnrm);
	n /= (n.x + n.y + n.z);
	float g1 = texture(grain, wpos.zy * grain_scale).r * n.x + texture(grain, wpos.xz * grain_scale).r * n.y + texture(grain, wpos.xy * grain_scale).r * n.z;
	float g2 = texture(grain, wpos.xz * grain_scale * 7.3 + 0.37).r;
	float g = mix(g1, g2, 0.45);
	vec3 base = COLOR.rgb * tint.rgb;
	base *= 1.0 + (g - 0.5) * grain_strength * 2.0;
	base *= mix(0.72, 1.0, smoothstep(-0.6, 0.4, wnrm.y));   // undersides / overhangs darker
	ALBEDO = base;
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	float band = nl > 0.5 ? 1.0 : (nl > 0.05 ? 0.66 : 0.38);
	float h = step(0.55, fract((FRAGCOORD.x - FRAGCOORD.y) * 0.16));
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * band * (band < 0.5 ? 1.0 - hatch * h : 1.0) / PI;
}
