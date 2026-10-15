shader_type spatial;
// The player's revenant: translucent pale body with a cold fresnel rim and a soft inner glow.
// Shroud edges (vertex colour R = "tatter", 1 at hems / sleeve ends / hood rim) fray into holes and
// wisps that drift over time; everything thins out toward the feet so the figure ends in mist.
// Works in the Compatibility renderer (no screen/depth textures used).
// Pass 2 of 2 (colour). Pass 1 (revenant_ghost_depth.gdshader) has already written the ghost's nearest depth,
// so only the front-most layer shows: no eyes or inner folds seen through the head.
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;
#include "res://shaders/revenant_ghost.gdshaderinc"
void fragment() {
	float r;
	ghost_fragment(ALBEDO, EMISSION, ALPHA, NORMAL, VIEW, FRONT_FACING, r);
	ROUGHNESS = r;
	SPECULAR = 0.3;
}
