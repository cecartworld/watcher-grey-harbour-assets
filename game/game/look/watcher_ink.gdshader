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
uniform float skin_lod = 0.0;     // >0: sample a blurrier mip (skin: CEC 16 Oct, no stubble; broad face lines stay)
varying vec3 objp;
void vertex() { objp = VERTEX; }
void fragment() {
	vec3 c = use_tex ? (skin_lod > 0.0 ? textureLod(tex, UV, skin_lod).rgb : texture(tex, UV).rgb) : vec3(1.0);
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(l), desat);
	c = max(c, vec3(floor_l));
	c = clamp((c - 0.5) * contrast + 0.5, 0.0, 1.0) * tint.rgb;
	if (rib > 0.0) {
		float coord = rib_vertical ? atan(objp.x, objp.z) * 40.0 : objp.y * rib_freq;
		c *= 1.0 - rib * smoothstep(0.35, 0.65, abs(fract(coord) - 0.5) * 2.0);
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	float band = nl > 0.45 ? 1.0 : (nl > 0.0 ? 0.62 : 0.34);
	// ink hatching in the dark band (screen-space diagonals)
	float h = step(0.5, fract((FRAGCOORD.x + FRAGCOORD.y) * 0.18));
	float hat = band < 0.5 ? 1.0 - hatch * h : 1.0;
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * band * hat / PI;
}
