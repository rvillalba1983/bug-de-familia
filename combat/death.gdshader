shader_type canvas_item;
// Dibujo de las muertes extrañas. La V lleva sumado el tipo: 0 a 10, cuánto se tiñe la imagen
// del personaje con el color del vértice (en décimas); 11, color liso (ver `DeathShapes`).
// El medio de más deja la cuenta lejos del límite entre un tipo y otro.

varying vec4 paint;

void vertex() {
	paint = COLOR;
}

void fragment() {
	float kind = floor(UV.y * 0.5);
	vec4 art = texture(TEXTURE, vec2(UV.x, UV.y - kind * 2.0 - 0.5));
	float light = dot(art.rgb, vec3(0.3, 0.59, 0.11));
	vec3 dyed = paint.rgb * (0.35 + light * 1.1);
	COLOR = kind > 10.5 ? paint : vec4(mix(art.rgb, dyed, kind * 0.1), art.a * paint.a);
}
