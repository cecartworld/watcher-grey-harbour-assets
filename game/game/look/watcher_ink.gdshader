shader_type spatial;
// Watcher v2 look (CEC refs reference/watcher-turnaround-v2.jpg + watcher-face-v2.jpg): inked grey comic.
// Desaturated albedo x tint, 3-band toon light, optional ribbing (object-space horizontal stripes) and
// shadow hatching. One cheap pass: fine for phones (gl_compatibility).
render_mode diffuse_toon, specular_disabled, cull_disabled;   // coat cloth is single-sided (collar, hem insides)
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform bool use_tex = false;
uniform vec4 tint : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform float desat = 1.0;
uniform float contrast = 1.0;
uniform float rib = 0.0;            // 0 = off; strength of knit ribbing
uniform float rib_freq = 110.0;     // stripes per metre (object Y)
uniform bool rib_vertical = false;  // beanie cuff / sleeve ribs run vertically
uniform float hatch = 0.35;
uniform float floor_l = 0.0;      // lift darks (skin: fades the base texture's stubble)         // shadow hatching strength
uniform float band_mid = 0.62;    // toon mid band (Tripo coat: lifted so folds don't go black)
uniform float band_dark = 0.34;   // toon dark band
uniform float soft = 0.0;         // 0 = hard 3-band toon; 1 = smooth wrap light (Tripo mesh: dense noisy normals speckle under hard bands)
uniform bool two_sided_normal = false;  // Tripo mesh: mixed winding + some inward vertex normals; always light the camera-facing side
uniform float self_shadow = 1.0;  // <1 fades received shadow (Tripo mesh: flipped/overlapping cloth layers self-shadow into black blotches)
uniform float speck_floor = 0.0;  // >0: no texel darker than this x its local (blurred-mip) average; clears baked crease specks on light cloth, keeps dark trousers dark
uniform float speck_lod = 3.0;
uniform float skin_lod = 0.0;     // >0: sample a blurrier mip (skin: CEC 16 Oct, no stubble; broad face lines stay)
varying vec3 objp;
void vertex() { objp = VERTEX; }
void fragment() {
	vec3 c = use_tex ? (skin_lod > 0.0 ? textureLod(tex, UV, skin_lod).rgb : texture(tex, UV).rgb) : vec3(1.0);
	if (use_tex && speck_floor > 0.0) c = max(c, textureLod(tex, UV, speck_lod).rgb * speck_floor);
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(l), desat);
	c = max(c, vec3(floor_l));
	c = clamp((c - 0.5) * contrast + 0.5, 0.0, 1.0) * tint.rgb;
	if (rib > 0.0) {
		float coord = rib_vertical ? atan(objp.x, objp.z) * 40.0 : objp.y * rib_freq;
		c *= 1.0 - rib * smoothstep(0.35, 0.65, abs(fract(coord) - 0.5) * 2.0);
	}
	if (two_sided_normal && dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL;   // always light the side we see
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	float band = nl > 0.45 ? 1.0 : (nl > 0.0 ? band_mid : band_dark);
	band = mix(band, mix(band_dark, 1.0, smoothstep(-0.35, 0.65, nl)), soft);
	// ink hatching in the dark band (screen-space diagonals)
	float h = step(0.5, fract((FRAGCOORD.x + FRAGCOORD.y) * 0.18));
	float hat = band < 0.5 - soft * 0.2 ? 1.0 - hatch * h : 1.0;
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * mix(1.0, ATTENUATION, self_shadow) * band * hat / PI;
}
