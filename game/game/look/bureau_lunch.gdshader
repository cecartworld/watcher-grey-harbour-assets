shader_type spatial;
// CEC 16 Oct: the Bureau-Crabs' lunch table (BUREAU_LunchSpot in Ops' castle GLB, vertex colour only) as light brown
// wood with a subtle grain; everything else on that mesh keeps the castle's sand look (sand_ink, simplified).
render_mode diffuse_toon, specular_disabled;
uniform vec4 tint : source_color = vec4(1.18, 1.07, 0.84, 1.0);
uniform vec4 wood : source_color = vec4(0.66, 0.49, 0.32, 1.0);
uniform vec3 table_key = vec3(0.23, 0.21, 0.23);   // the table's COLOR_0 in the GLB
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec3 lpos;
void vertex() { lpos = VERTEX; }
void fragment() {
	bool is_table = distance(COLOR.rgb, table_key) < 0.03;
	vec3 base;
	if (is_table) {
		float n = texture(grain, vec2(lpos.x * 2.0, lpos.z * 0.4)).r;
		float rings = sin((lpos.z * 90.0) + n * 9.0) * 0.5 + 0.5;
		base = wood.rgb * (0.86 + rings * 0.12 + (n - 0.5) * 0.16);
	} else {
		base = COLOR.rgb * tint.rgb;
	}
	ALBEDO = base;
	EMISSION = is_table ? base * 0.12 : vec3(0.0);
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	float band = nl > 0.5 ? 1.0 : (nl > 0.05 ? 0.7 : 0.45);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * band / PI;
}
