shader_type spatial;
// Unshaded alpha billboard. Scene fog at this range would erase the craft, so
// fog is applied here as a mix toward the harbour fog colour (same idea as the
// sea-lab rig). fade 0 = the painted disc, fade 1 = nothing but fog.
render_mode unshaded, blend_mix, cull_disabled, fog_disabled, depth_draw_never;

uniform sampler2D albedo_tex : source_color, filter_linear, repeat_disable;
uniform vec3 fog_color : source_color = vec3(0.58, 0.59, 0.61);
uniform float fog_energy = 1.0;
uniform float fade : hint_range(0.0, 1.0) = 0.35;
uniform float alpha_scale : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	// Camera-facing, keeping the node's scale. The quad is authored in XY.
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * sx,
		INV_VIEW_MATRIX[1] * sy,
		INV_VIEW_MATRIX[2] * ((sx + sy) * 0.5),
		MODEL_MATRIX[3]);
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	ALBEDO = mix(fog_color * fog_energy, tex.rgb, 1.0 - fade);
	ALPHA = tex.a * alpha_scale;
}
