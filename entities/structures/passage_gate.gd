class_name PassageGate
extends StaticBody2D
## Portal en el borde del mapa por el que se pasa a otra zona: túnel, cueva, verja... (ADR 0109).
## Solo chocan los dos lados, fuera del hueco de la salida.

const RISE: float = 2.5
const DEEP: float = 56.0
## Lo que sobresale a cada lado de la salida.
const FLANK: float = 44.0

var model: SolidModel
## Esquina de la salida: de ahí cuelgan los puntos del modelo.
var corner: Vector2


static func flanks(rect: Rect2, edge: String) -> Array[Rect2]:
	var result: Array[Rect2] = []
	if edge in ["north", "south"]:
		var y: float = rect.position.y if edge == "north" else rect.end.y - DEEP
		result.append(Rect2(rect.position.x - FLANK, y, FLANK, DEEP))
		result.append(Rect2(rect.end.x, y, FLANK, DEEP))
		return result
	var x: float = rect.position.x if edge == "west" else rect.end.x - DEEP
	result.append(Rect2(x, rect.position.y - FLANK, DEEP, FLANK))
	result.append(Rect2(x, rect.end.y, DEEP, FLANK))
	return result


func setup(style: String, rect: Rect2, edge: String) -> void:
	corner = rect.position
	# Al sur queda delante de todos; en los demás bordes, detrás.
	position = Vector2(corner.x, rect.end.y if edge == "south" else rect.position.y)
	collision_layer = PhysicsLayers.WALLS
	collision_mask = 0
	for area: Rect2 in flanks(rect, edge):
		var box: RectangleShape2D = RectangleShape2D.new()
		box.size = area.size
		var collider: CollisionShape2D = CollisionShape2D.new()
		collider.shape = box
		collider.position = area.get_center() - position
		add_child(collider)
	model = PassageStructures.new().build_gate(style, rect, edge)
	var drawing: MeshInstance2D = MeshInstance2D.new()
	drawing.mesh = model.build_2d()
	drawing.position = corner - position
	add_child(drawing)
