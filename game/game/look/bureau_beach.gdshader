shader_type spatial;
// CEC 16 Oct (v2): sand apron under / around the Bureau of Sand, one consistent beach tan.
// Why the ground there read black: the town ground right round the Bureau is painted a near-black wet-sand tone
// (#1f1b17 vertex colour in TownGround_-1_-2) AND sits in the low moon's long dead-tree / sea-stack shadows.
// The apron uses the main beach's own albedo (sampled from TownGround vertex colours by GHBureauBeach, passed raw
// like the town shader's COLOR) and the same built-in burley lighting as the town ground, minus received shadows,
// so it renders the same hue and value as the lit beach next to it. Grain is soft; the edge fades by alpha.
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;
uniform vec3 sand = vec3(0.235, 0.184, 0.137);   // raw vertex-colour space, same as town_period's COLOR
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float grain_scale = 1.6;
uniform float grain_strength = 0.06;
uniform float radius = 3.6;
uniform vec3 centre = vec3(0.0);
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = length(wpos.xz - centre.xz) / radius;
	float g = texture(grain, wpos.xz * grain_scale).r * 0.6 + texture(grain, wpos.xz * grain_scale * 6.1 + 0.3).r * 0.4;
	ALBEDO = sand * (1.0 + (g - 0.5) * grain_strength * 2.0);
	ALPHA = 1.0 - smoothstep(0.55, 1.0, r);
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
