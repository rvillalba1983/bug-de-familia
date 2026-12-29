class_name DeathShapes
extends RefCounted
## Triángulos de una muerte extraña. Los junta una vez y sirven para las dos vistas:
## en 2D se pintan en el suelo de la zona y en tercera persona se ponen de pie.
## Medidas en unidades de la zona, con los pies en el origen y la altura hacia arriba (-y).

const ROUND: int = 14
const PLAIN: int = 11
## Aleja la V del límite entre dos tipos, que al interpolar bailaba.
const MARGIN: float = 0.5
## Grosor de la línea de tinta, en proporción a la altura del personaje.
const INK_WIDTH: float = 0.035

var points: PackedVector2Array = PackedVector2Array()
var uvs: PackedVector2Array = PackedVector2Array()
var colors: PackedColorArray = PackedColorArray()
## Uno por vértice: 1 si está tumbado en el suelo.
var flat: PackedByteArray = PackedByteArray()
## Sitio que ocupaba el dibujo entero del personaje.
var frame: Rect2
var mirrored: bool = false

var _lying: bool = false


func _init(new_frame: Rect2, new_mirrored: bool) -> void:
	frame = new_frame
	mirrored = new_mirrored


func clear() -> void:
	points.clear()
	uvs.clear()
	colors.clear()
	flat.clear()


## Lo que se añada después queda tumbado en el suelo, o de pie.
func lie(value: bool) -> void:
	_lying = value


func _add(at: Vector2, uv: Vector2, color: Color) -> void:
	points.append(at)
	uvs.append(uv)
	colors.append(color)
	flat.append(1 if _lying else 0)


## Trozo del personaje. `area` va de 0 a 1 sobre su dibujo; `move` se aplica alrededor del
## centro de ese trozo y su origen es dónde queda ese centro.
func part(area: Rect2, move: Transform2D, dye: Color = Color.WHITE, level: float = 0.0) -> void:
	var corners: Array[Vector2] = [
		area.position, area.position + Vector2(area.size.x, 0.0), area.end,
		area.position + Vector2(0.0, area.size.y),
	]
	shard(corners, area.get_center(), move, dye, level)


## Como `part`, con cualquier contorno convexo.
func shard(corners: Array[Vector2], center: Vector2, move: Transform2D, dye: Color = Color.WHITE, level: float = 0.0) -> void:
	var kind: float = 2.0 * roundf(clampf(level, 0.0, 1.0) * 10.0)
	for index: int in range(1, corners.size() - 1):
		for corner: Vector2 in [corners[0], corners[index], corners[index + 1]]:
			var uv: Vector2 = Vector2(1.0 - corner.x if mirrored else corner.x, corner.y + kind + MARGIN)
			_add(move * ((corner - center) * frame.size), uv, dye)


## Dónde está, de pie y sin moverse, el punto `at` (de 0 a 1) del dibujo.
func home(at: Vector2) -> Vector2:
	return frame.position + at * frame.size


## Contorno convexo de color liso.
func poly(outline: PackedVector2Array, color: Color) -> void:
	for index: int in range(1, outline.size() - 1):
		_add(outline[0], Vector2(0.0, PLAIN * 2.0 + MARGIN), color)
		_add(outline[index], Vector2(0.0, PLAIN * 2.0 + MARGIN), color)
		_add(outline[index + 1], Vector2(0.0, PLAIN * 2.0 + MARGIN), color)


func inked_poly(outline: PackedVector2Array, color: Color) -> void:
	poly(outline, color)
	for index: int in range(outline.size()):
		line(outline[index], outline[(index + 1) % outline.size()], ink(), Color(Palette.INK, color.a))


func ink() -> float:
	return frame.size.y * INK_WIDTH


func line(from: Vector2, to: Vector2, width: float, color: Color) -> void:
	if from.is_equal_approx(to):
		return
	var way: Vector2 = from.direction_to(to)
	var side: Vector2 = way.orthogonal() * width * 0.5
	var tip: Vector2 = way * width * 0.3
	poly([from + side - tip, to + side + tip, to - side + tip, from - side - tip], color)


func oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var outline: PackedVector2Array = PackedVector2Array()
	for index: int in range(ROUND):
		outline.append(center + Vector2.from_angle(TAU * index / ROUND) * radius)
	poly(outline, color)


## Bola de tebeo, con su borde de tinta.
func ball(center: Vector2, radius: float, color: Color) -> void:
	oval(center, Vector2.ONE * (radius + ink()), Color(Palette.INK, color.a))
	oval(center, Vector2.ONE * radius, color)


func ring(center: Vector2, radius: Vector2, width: float, color: Color) -> void:
	for index: int in range(ROUND * 2):
		var from: Vector2 = Vector2.from_angle(TAU * index / (ROUND * 2.0))
		var to: Vector2 = Vector2.from_angle(TAU * (index + 1) / (ROUND * 2.0))
		line(center + from * radius, center + to * radius, width, color)


## Mancha en el suelo.
func puddle(center: Vector2, radius: float, color: Color) -> void:
	_lying = true
	oval(center, Vector2(radius, radius * 0.42) + Vector2.ONE * ink(), Color(Palette.INK, color.a * 0.7))
	oval(center, Vector2(radius, radius * 0.42), color)
	_lying = false


## Estallido de tebeo con puntas.
func burst(center: Vector2, radius: float, color: Color) -> void:
	for index: int in range(ROUND):
		var way: Vector2 = Vector2.from_angle(TAU * index / ROUND)
		var side: Vector2 = way.orthogonal() * radius * 0.2
		var reach: float = radius * (1.0 if index % 2 == 0 else 0.7)
		poly([center + side, center + way * reach, center - side], color)
	oval(center, Vector2.ONE * radius * 0.5, color)
	oval(center, Vector2.ONE * radius * 0.32, Color(1.0, 1.0, 1.0, color.a))
