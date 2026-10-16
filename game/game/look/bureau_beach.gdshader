shader_type spatial;
// CEC 16 Oct: light sandy apron under / around the Bureau of Sand. The town ground there reads black because the
// low moon (15 deg) throws the dead tree's + sea stack's shadows across it and the toon ground bands it to its darkest
// step. This patch ignores shadows, keeps a soft lambert wrap + ambient lift, grain from noise, and fades its edge
// into the main beach. One draw, one texture (phones).
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_disabled, shadows_disabled;
uniform vec4 sand : source_color = vec4(0.80, 0.74, 0.62, 1.0);
uniform vec4 edge_tint : source_color = vec4(0.40, 0.41, 0.44, 1.0);   // main-beach grey-blue at the rim
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float grain_scale = 1.6;
uniform float radius = 2.6;
uniform vec3 centre = vec3(0.0);
uniform float lift = 0.10;     // ambient-ish floor so it never sinks to black at night
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = length(wpos.xz - centre.xz) / radius;
	float g = texture(grain, wpos.xz * grain_scale).r * 0.6 + texture(grain, wpos.xz * grain_scale * 6.1 + 0.3).r * 0.4;
	vec3 c = mix(sand.rgb, edge_tint.rgb, smoothstep(0.35, 0.95, r));
	c *= 0.86 + g * 0.28;
	ALBEDO = c;
	EMISSION = c * lift;
	ALPHA = 1.0 - smoothstep(0.6, 1.0, r);
	ROUGHNESS = 1.0;
}
void light() {
	float nl = clamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, 0.0, 1.0);   // soft wrap, no hard bands
	// the Bureau's warm fill (an omni, for the castle + crabs) would blow the flat apron out to white: damp it
	float k = LIGHT_IS_DIRECTIONAL ? 1.0 : 0.15;
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * mix(0.45, 0.85, nl) * k / PI;
}
