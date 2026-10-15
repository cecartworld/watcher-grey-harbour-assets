shader_type spatial;
// v6.2 PSY-CORP rig body: vertex colour, out of the scene fog, faded TOWARD the fog colour by the rig's own distance fade
// (psycorp_rig.gd sets `fade` and `fog_color` every frame). Lit result = mix(lit vertex colour, fog colour, fade): the albedo
// is scaled by (1 - fade) and the fog colour is added as emission, which is how Godot's own depth fog blends a surface.
// v6.1 only multiplied the albedo (toward the fog grey), so the rig could only get darker: a near-black shape at noon / twilight.
render_mode fog_disabled, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 fog_color : source_color = vec3(0.62, 0.63, 0.66);   // = Environment.fog_light_color (sRGB, converted like it)
uniform float fog_energy = 1.0;                                    // = Environment.fog_light_energy
uniform float fade : hint_range(0.0, 1.0) = 0.0;                   // 0 = near, 1 = fully fogged
uniform float roughness : hint_range(0.0, 1.0) = 0.9;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform float specular : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	ALBEDO = COLOR.rgb * (1.0 - fade);       // COLOR_0 is linear (vertex_color_is_srgb = false in the StandardMaterial path)
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = specular * (1.0 - fade);
	EMISSION = fog_color * fog_energy * fade;
}
