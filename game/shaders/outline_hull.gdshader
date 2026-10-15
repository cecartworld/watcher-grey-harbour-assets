// Inverted-hull ink outline (used as next_pass on characters / hero props only).
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque;
uniform vec4 ink : source_color = vec4(0.07, 0.06, 0.08, 1.0);
uniform float width = 0.012;
void vertex() { VERTEX += NORMAL * width; }
void fragment() { ALBEDO = ink.rgb; }
