shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// El mismo dibujo que `combat/death.gdshader`, de pie en la tercera persona.

uniform sampler2D tex : source_color, filter_linear;
uniform vec3 tint : source_color = vec3(1.0);

void fragment() {
	float kind = floor(UV.y * 0.5);
	vec4 art = texture(tex, vec2(UV.x, UV.y - kind * 2.0 - 0.5));
	float light = dot(art.rgb, vec3(0.3, 0.59, 0.11));
	vec3 paint = pow(COLOR.rgb, vec3(2.2));
	vec3 dyed = paint * (0.35 + light * 1.1);
	vec4 color = kind > 10.5 ? vec4(paint, COLOR.a) : vec4(mix(art.rgb, dyed, kind * 0.1), art.a * COLOR.a);
	ALBEDO = color.rgb * tint;
	ALPHA = color.a;
}
