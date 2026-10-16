shader_type spatial;
// Lighthouse beam: a soft, cold, mysterious cone (unshaded, additive), brighter toward the lamp, fading out.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 beam : source_color = vec4(0.70, 0.78, 0.86, 1.0);
uniform float strength = 0.03;
void fragment() {
	float along = clamp(UV.y, 0.0, 1.0);                  // 0 at the lamp end (cylinder top) .. 1 far
	float edge = 1.0 - abs(dot(NORMAL, VIEW));             // soft cone edges
	ALBEDO = beam.rgb * strength * (1.0 - along) * (1.0 - along) * (1.0 - edge * 0.85);
}
