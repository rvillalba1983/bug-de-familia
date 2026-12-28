shader_type spatial;
render_mode unshaded, cull_disabled;
// Dibujos planos de pie. Con `inst`, cada copia trae su recorte de la hoja en INSTANCE_CUSTOM.

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec4 mul = vec4(1.0);
uniform bool inst = false;
varying vec4 shade;

void vertex() {
	if (inst) {
		UV = INSTANCE_CUSTOM.xy + UV * INSTANCE_CUSTOM.zw;
	}
	shade = inst ? COLOR : mul;
}

void fragment() {
	vec4 color = texture(tex, UV);
	if (color.a * shade.a < 0.5) {
		discard;
	}
	ALBEDO = color.rgb * shade.rgb * tint;
}
