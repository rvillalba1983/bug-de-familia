shader_type spatial;
render_mode specular_disabled;
uniform sampler2D far_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D near_tex : source_color, filter_linear;
uniform vec2 near_at;
uniform float near_size = 1200.0;
uniform vec2 far_at;
uniform float far_size = 4000.0;
varying vec2 at;
void vertex(){ at = VERTEX.xz; }
void fragment(){
	vec2 n = (at-near_at)/near_size+0.5;
	vec2 m = abs(n-0.5);
	float k = 1.0-smoothstep(0.42,0.49,max(m.x,m.y));
	ALBEDO = 0.66*mix(texture(far_tex, (at-far_at)/far_size+0.5).rgb, texture(near_tex, n).rgb, k);
}
