shader_type spatial;
// Lighthouse beam: soft, cold, mysterious cone. Additive, unshaded. fog_disabled is required: Godot adds the
// fog colour to blend_add surfaces at full strength, which made the old beam a hard white slab (c490e23).
// The fog look is done here instead: brighter at the lamp, soft cone edges, fading with distance into the murk.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 beam : source_color = vec4(0.70, 0.78, 0.86, 1.0);
uniform float strength = 0.45;
uniform float fog_dist = 70.0;
void fragment() {
	float along = clamp(UV.y, 0.0, 1.0);                  // 0 at the lamp end .. 1 far
	float facing = abs(dot(NORMAL, VIEW));                 // 1 through the middle of the cone, 0 at its silhouette
	float soft = facing * facing;
	float fog = exp(-length(VERTEX) / fog_dist);           // VERTEX is view space: fade out with camera distance
	ALBEDO = beam.rgb * strength * pow(1.0 - along, 1.6) * soft * fog;
}
