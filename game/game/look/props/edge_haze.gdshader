shader_type spatial;
// CEC 23 Oct v2: soft murk halo over the billboard's silhouette. A transparent card drawn after the ink_v6
// full-screen pass (that pass is the first transparent object), so it softens the inked top edge against the sky
// without touching ink_v6. Frame-shaped alpha: strongest just around the board border, clear in the middle
// (text stays clean), and zero within near_clear metres (close-ups untouched).
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 murk_color : source_color = vec3(0.62, 0.63, 0.66);
uniform vec2 inner = vec2(0.86, 0.80);   // board size / card size (UV extent of the board inside the card)
uniform float strength = 1.0;
uniform float amount = 0.55;
uniform float near_clear = 3.0;
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;                 // 0 centre .. 1 card edge
	vec2 e = q / inner;                            // 1 = board border
	float r = max(e.x, e.y);
	float band = smoothstep(0.78, 1.0, r) * (1.0 - smoothstep(1.0, 1.16, r));
	float top = (UV.y < 0.5) ? 1.0 : 0.6;          // top edge (against the sky) gets the most
	float d = length(VERTEX);
	float k = clamp((d - near_clear) / 10.0, 0.0, 1.0);
	ALBEDO = murk_color;
	ALPHA = clamp(band * top * amount * k * strength, 0.0, 1.0);
}
