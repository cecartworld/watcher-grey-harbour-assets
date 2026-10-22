// SHADING_SPEC.md s2B inverted hull: vertices pushed along normals in the shader only (mesh untouched), cull_front.
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque;
uniform vec4 outline_color : source_color = vec4(0.043, 0.055, 0.063, 1.0); // #0B0E10
uniform float thickness = 0.02;
void vertex() { VERTEX += NORMAL * thickness; }
void fragment() { ALBEDO = outline_color.rgb; }
