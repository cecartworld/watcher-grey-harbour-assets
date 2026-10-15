shader_type spatial;
// Kenney CC0 props (colormap atlas) toned into the Grey Harbour palette: partly desaturated, a little darker and
// weathered, keeping a hint of their colour (selective colour: red/green stall canvas, brass, timber).
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float desat = 0.5;
uniform float darken = 0.6;
uniform vec3 tint : source_color = vec3(0.95, 0.92, 0.86);
uniform vec3 emission_color : source_color = vec3(0.0);
varying vec3 w_pos;
void vertex() { w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	// keep strong hues (canvas, paint) more than the pastel browns
	vec3 m = mix(c, vec3(l), desat * (1.0 - 0.5 * smoothstep(0.25, 0.6, sat)));
	float grime = 0.9 + 0.1 * h(floor(w_pos.xz * 6.0) + floor(w_pos.y * 6.0));
	ALBEDO = m * tint * darken * grime;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	EMISSION = emission_color;
}
