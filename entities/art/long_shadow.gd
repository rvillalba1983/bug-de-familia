class_name LongShadow
extends RefCounted
## Sombras alargadas de todo el mundo: una sola dirección de sol, hacia el sureste.
## Son dibujo puro (ADR 0058): no usan luces ni sombras del motor.

## Suelo que recorre la sombra por cada unidad de altura.
const REACH: Vector2 = Vector2(0.62, 0.3)
const STRETCH: float = 1.7
const FLATTEN: float = 0.36


## Convierte un disco centrado en el origen en la sombra de un personaje u objeto en pie.
static func blob(radius: float, feet: Vector2 = Vector2.ZERO) -> Transform2D:
	var push: Vector2 = REACH.normalized() * radius * (STRETCH - 1.0)
	return Transform2D(REACH.angle(), Vector2(STRETCH, FLATTEN), 0.0, feet + push)


## Contorno de la sombra de un bloque en pie: su huella barrida en la dirección del sol.
static func outline(footprint: Rect2, height: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for offset: Vector2 in [Vector2.ZERO, REACH * height]:
		points.append(footprint.position + offset)
		points.append(Vector2(footprint.end.x, footprint.position.y) + offset)
		points.append(footprint.end + offset)
		points.append(Vector2(footprint.position.x, footprint.end.y) + offset)
	var hull: PackedVector2Array = Geometry2D.convex_hull(points)
	hull.remove_at(hull.size() - 1)
	return hull
