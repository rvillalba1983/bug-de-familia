shader_type spatial;
render_mode cull_back;
// Estructuras de las zonas: color por punto, tinta en los bordes y brillo de noche en el alfa.
uniform vec3 tint : source_color = vec3(1.0);
uniform float night = 0.0;
varying float glow;
void vertex(){ glow = 1.0 - COLOR.a; }
void fragment(){
	vec3 c = COLOR.rgb; vec2 size = UV2;
	float edge = min(min(UV.x, size.x-UV.x), min(UV.y, size.y-UV.y));
	float thin = min(2.2, min(size.x, size.y) * 0.14);
	bool ink = edge < thin;
	if (ink) c = vec3(0.105,0.055,0.165);
	ALBEDO = pow(c,vec3(2.2))*tint;
	EMISSION = ink ? vec3(0.0) : pow(c,vec3(2.2))*glow*mix(0.25,1.0,night);
	ROUGHNESS = 1.0; SPECULAR = 0.0;
}
