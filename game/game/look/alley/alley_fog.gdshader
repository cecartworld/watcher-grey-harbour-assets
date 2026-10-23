shader_type spatial;
// Grey Harbour Alley ground fog (gl_compatibility: no FogVolume). Low drifting sheet, cool grey-blue, soft edges.
render_mode blend_mix, depth_draw_never, cull_disabled, specular_disabled, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.47, 0.52, 0.56, 1.0);
uniform float density = 0.5;
uniform float speed = 0.04;
varying vec3 wp;
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(h(i), h(i+vec2(1,0)), f.x), mix(h(i+vec2(0,1)), h(i+vec2(1,1)), f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	vec2 p = wp.xz * 0.35 + vec2(TIME * speed, TIME * speed * 0.6);
	float f = n(p) * 0.55 + n(p * 2.3 - TIME * speed) * 0.3 + n(p * 5.1) * 0.15;
	vec2 e = min(UV, 1.0 - UV); float edge = smoothstep(0.0, 0.25, e.x) * smoothstep(0.0, 0.3, e.y);
	ALBEDO = tint.rgb;
	ALPHA = clamp(smoothstep(0.3, 0.8, f) * density * edge, 0.0, 1.0);
	ROUGHNESS = 1.0;
}
