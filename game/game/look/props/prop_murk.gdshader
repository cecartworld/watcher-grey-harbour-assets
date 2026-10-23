shader_type spatial;
// CEC 23 Oct: settle props into Grey Harbour's murky sky/fog. Extra distance murk toward the scene's fog colour
// (on top of the Environment fog), a slight desaturation, and a faint murk fringe so silhouettes don't cut crisp
// against the sky. Close up (< near_clear m) the face is untouched, so text stays readable.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool use_tex = true;
uniform bool triplanar = false;
uniform vec3 murk_color : source_color = vec3(0.62, 0.63, 0.66);
uniform float strength = 1.0;          // 0 = off (the "before" look)
uniform float desat = 0.4;
uniform float density = 0.09;
uniform float near_clear = 2.0;
uniform float max_murk = 0.8;
uniform float rim = 0.45;
uniform float metal = 0.0;
uniform float rough = 0.95;
uniform float night_dim = 0.0;       // 0..1, set from the fog colour: tones down the pale bill face at night
varying vec3 wpos;
varying vec3 wnrm;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 c = tint.rgb;
	if (use_tex) {
		if (triplanar) {
			vec3 b = abs(wnrm); b /= (b.x + b.y + b.z);
			c *= texture(albedo_tex, wpos.zy * 0.5).rgb * b.x + texture(albedo_tex, wpos.xz * 0.5).rgb * b.y + texture(albedo_tex, wpos.xy * 0.5).rgb * b.z;
		} else { c *= texture(albedo_tex, UV).rgb; }
	}
	float d = length(VERTEX);
	float g = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(g), desat * strength);
	float f = (1.0 - exp(-density * max(d - near_clear, 0.0))) * max_murk;
	float edge = pow(1.0 - clamp(abs(dot(NORMAL, normalize(-VERTEX))), 0.0, 1.0), 2.0) * rim * clamp((d - near_clear) / 8.0, 0.0, 1.0);
	c = mix(c, murk_color, clamp((f + edge) * strength, 0.0, 0.85));
	c *= 1.0 - 0.1 * night_dim * strength;
	ALBEDO = c; METALLIC = metal; ROUGHNESS = rough;
}
