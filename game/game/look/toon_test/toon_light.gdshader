// SHADING_SPEC.md s2 (corrected version), toon light test. Albedo hint_default_white so untextured surfaces keep base_color.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;
uniform vec4 base_color : source_color = vec4(0.16, 0.22, 0.26, 1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap;
// Ambient fill: with this custom light() the pier lost the bounce/sky light the built-in look gets (gl_compatibility).
uniform vec3 ambient_fill = vec3(0.0);
uniform float light_gain = 1.0; // matches the built-in look's brightness (the grade crushes near-black albedo)
uniform bool use_texture = false; // unset samplers came back black in gl_compatibility despite hint_default_white
uniform vec4 shadow_color : source_color = vec4(0.10, 0.11, 0.12, 1.0);
uniform float shadow_threshold : hint_range(0.0, 1.0) = 0.45;
uniform float shadow_softness : hint_range(0.0, 0.5) = 0.05;
// Compatibility renderer has no FogVolume: per-material stand-in for the spec's #252C30 fog (this pier only).
uniform vec4 fog_color : source_color = vec4(0.145, 0.173, 0.188, 1.0); // #252C30
uniform float fog_start = 12.0;
uniform float fog_end = 70.0;
uniform float fog_max : hint_range(0.0, 1.0) = 0.55;
// The pier (GH_Set_VertexColour) carries its colour in vertex colours, which the spec's shader ignores.
uniform bool use_vertex_color = false;
uniform bool vertex_color_srgb = false;
uniform bool vertex_color_encode = true;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.9;
varying vec3 v_col; // COLOR read in vertex(): reading it only in fragment() came back wrong with a custom light() (gl_compatibility)
void vertex() { v_col = COLOR.rgb; }
void fragment() {
	vec3 vc = v_col;
	// Matched by measurement to the built-in GH_Set_VertexColour look in gl_compatibility: that path reads the
	// glTF COLOR_0 values as if sRGB-encoded, so encode them to land on the same albedo.
	if (vertex_color_encode) { vc = mix(1.055 * pow(vc, vec3(1.0 / 2.4)) - 0.055, vc * 12.92, lessThan(vc, vec3(0.0031308))); }
	if (vertex_color_srgb) { vc = mix(pow((vc + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), vc * (1.0 / 12.92), lessThan(vc, vec3(0.04045))); }
	ALBEDO = base_color.rgb * mix(vec3(1.0), texture(albedo_texture, UV).rgb, float(use_texture)) * mix(vec3(1.0), vc, float(use_vertex_color)); ROUGHNESS = roughness_value; EMISSION = ALBEDO * ambient_fill;
	float d = length(VERTEX);
	FOG = vec4(fog_color.rgb, fog_max * smoothstep(fog_start, fog_end, d)); }
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float t = smoothstep(shadow_threshold - shadow_softness, shadow_threshold + shadow_softness, ndl);
	// Godot multiplies DIFFUSE_LIGHT by ALBEDO afterwards, so ALBEDO is not multiplied in here.
	// Test fix: the spec's mix(shadow_color, LIGHT, t) * ATTENUATION zeroes the shadow band inside cast shadows
	// (ATTENUATION carries the shadow map), so cast-shadowed surfaces went black. Here the shadow band is a
	// fraction (shadow_color) of the light, cast shadows are quantized into it, and omni/spot lights keep falloff.
	if (LIGHT_IS_DIRECTIONAL) {
		float lit = t * smoothstep(0.4, 0.6, ATTENUATION);
		DIFFUSE_LIGHT += mix(shadow_color.rgb, vec3(1.0), lit) * LIGHT_COLOR / PI * light_gain;
	} else {
		DIFFUSE_LIGHT += mix(shadow_color.rgb, vec3(1.0), t) * LIGHT_COLOR / PI * ATTENUATION * light_gain;
	}
}
