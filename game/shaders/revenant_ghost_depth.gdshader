shader_type spatial;
// Pass 1 of 2 for the revenant: depth only (alpha 0, same wisps and frayed holes as the colour pass).
render_mode blend_mix, depth_draw_always, cull_disabled, unshaded, shadows_disabled;
#include "res://shaders/revenant_ghost.gdshaderinc"
void fragment() {
	vec3 a; vec3 e; float al; float r;
	ghost_fragment(a, e, al, NORMAL, VIEW, FRONT_FACING, r);
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
