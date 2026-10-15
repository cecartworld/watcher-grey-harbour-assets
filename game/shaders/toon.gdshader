// Grey Harbour toon: 3 stepped light bands, cool shadow tint, no specular.
shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;
uniform vec4 albedo : source_color = vec4(0.5, 0.5, 0.52, 1.0);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap;
uniform vec4 shadow_tint : source_color = vec4(0.42, 0.43, 0.55, 1.0);
uniform vec4 mid_tint : source_color = vec4(0.72, 0.73, 0.80, 1.0);
uniform float emission = 0.0;

void fragment() {
	vec3 c = albedo.rgb * texture(albedo_tex, UV).rgb;
	ALBEDO = c;
	EMISSION = c * emission;
}

void light() {
	float nd = dot(NORMAL, LIGHT) * ATTENUATION;
	vec3 band = nd > 0.45 ? vec3(1.0) : (nd > 0.0 ? mid_tint.rgb : shadow_tint.rgb);
	DIFFUSE_LIGHT = max(DIFFUSE_LIGHT, band * LIGHT_COLOR / PI);
}
