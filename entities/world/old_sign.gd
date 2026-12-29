class_name OldSign
extends Node2D
## Cartel viejo a la entrada de un camino (ADR 0107): tablas torcidas y podridas con el nombre
## de la zona vecina pintado a mano y medio borrado. El origen es el pie del poste.

const FONT_SIZE: int = 25
const SMALL_SIZE: int = 17
## Más ancho no cabe en la casilla que usa la tercera persona (`ActorCells`).
const MAX_TEXT: float = 142.0
const PADDING: float = 15.0
const LINE: float = 25.0
const BOARD_BOTTOM: float = -66.0
const WOOD: Color = Color("#6b4a35")
const PAINT: Color = Color("#e6d9b8")

var text: String = ""
## Lo de la tablilla de abajo: los metros o que el paso está cortado.
var note: String = "":
	set(value):
		note = value
		queue_redraw()

var _points_left: bool = false
var _seed: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## `points_left` dice hacia qué lado queda el camino. Con `meters` 0 no hay tablilla de distancia.
func setup(destination: String, meters: int, points_left: bool) -> void:
	_seed = hash(destination + str(meters))
	note = "%d m" % meters if meters > 0 else ""
	_points_left = points_left
	text = destination


func _draw() -> void:
	_rng.seed = _seed
	var lines: PackedStringArray = _split(text)
	var wide: float = 70.0
	for line: String in lines:
		wide = maxf(wide, _width(line, FONT_SIZE))
	wide += PADDING * 2.0
	var tall: float = LINE * lines.size() + 15.0
	_draw_post(BOARD_BOTTOM - tall - 14.0)
	if not note.is_empty():
		var lean: float = _rng.randf_range(0.1, 0.2) * (1.0 if _rng.randf() < 0.5 else -1.0)
		draw_set_transform(Vector2(_rng.randf_range(-10.0, 10.0), BOARD_BOTTOM + 21.0), lean)
		_draw_board(Vector2(_width(note, SMALL_SIZE) + 22.0, 25.0), WOOD.darkened(0.14), false)
		_draw_paint(note, SMALL_SIZE, 6.0)
	draw_set_transform(Vector2(0.0, BOARD_BOTTOM - tall * 0.5), _rng.randf_range(-0.09, 0.09))
	_draw_board(Vector2(wide, tall), WOOD, true)
	for index: int in range(lines.size()):
		_draw_paint(lines[index], FONT_SIZE, (float(index) - float(lines.size() - 1) * 0.5) * LINE + 9.0)
	_draw_wear(Vector2(wide, tall))
	draw_set_transform(Vector2.ZERO)
	_draw_weeds()


func _width(line: String, size: int) -> float:
	return UiStyle.FONT_LOUD.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _split(source: String) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for word: String in source.split(" "):
		var last: int = lines.size() - 1
		if last >= 0 and _width(lines[last] + " " + word, FONT_SIZE) <= MAX_TEXT:
			lines[last] += " " + word
		else:
			lines.append(word)
	return lines


func _draw_post(top: float) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-14, 3), Vector2(30, -4), Vector2(44, 5), Vector2(4, 11)]), Color(Palette.INK, 0.34))
	var post: PackedVector2Array = PackedVector2Array([
		Vector2(-8.0, 3.0), Vector2(-5.0, top + 6.0), Vector2(0.0, top), Vector2(7.0, top + 9.0), Vector2(9.0, 3.0),
	])
	draw_colored_polygon(post, WOOD.darkened(0.3))
	draw_line(Vector2(-1.0, -4.0), Vector2(1.0, top + 14.0), WOOD.darkened(0.5), 2.0)
	_outline(post)


## Tabla con los cantos comidos; la grande acaba en punta hacia el camino.
func _draw_board(size: Vector2, color: Color, is_arrow: bool) -> void:
	var half: Vector2 = size * 0.5
	var points: PackedVector2Array = PackedVector2Array()
	for step: int in range(6):
		points.append(Vector2(lerpf(-half.x, half.x, step / 5.0), -half.y + _rng.randf_range(-2.0, 4.0)))
	if is_arrow:
		points.append(Vector2(half.x + 16.0, _rng.randf_range(-3.0, 3.0)))
	for step: int in range(6):
		points.append(Vector2(lerpf(half.x, -half.x, step / 5.0), half.y + _rng.randf_range(-4.0, 2.0)))
	points.append(Vector2(-half.x + 7.0, _rng.randf_range(-4.0, 4.0)))
	if is_arrow and _points_left:
		for index: int in range(points.size()):
			points[index].x *= -1.0
	draw_colored_polygon(points, color)
	for _index: int in range(int(size.y / 9.0)):
		var y: float = _rng.randf_range(-half.y + 7.0, half.y - 7.0)
		var x: float = _rng.randf_range(-half.x + 6.0, 0.0)
		draw_line(Vector2(x, y), Vector2(x + _rng.randf_range(20.0, half.x), y + _rng.randf_range(-1.5, 1.5)), color.darkened(0.22), 1.6)
	_outline(points)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * (half.x - 8.0), -half.y + 9.0), 2.8, Palette.OXIDO_OSCURO)


## Letra a letra: unas bailan y otras casi no se ven.
func _draw_paint(line: String, size: int, base: float) -> void:
	var x: float = -_width(line, size) * 0.5
	for index: int in range(line.length()):
		var letter: String = line[index]
		var at: Vector2 = Vector2(x, base + _rng.randf_range(-1.6, 1.6))
		var strength: float = _rng.randf_range(0.42, 0.6) if _rng.randf() < 0.22 else _rng.randf_range(0.76, 0.95)
		draw_string(UiStyle.FONT_LOUD, at + Vector2(1.5, 2.0), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(Palette.INK, strength * 0.7))
		draw_string(UiStyle.FONT_LOUD, at, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(PAINT, strength))
		x += _width(letter, size)


## Desconchones, una grieta y óxido chorreando de los clavos.
func _draw_wear(size: Vector2) -> void:
	var half: Vector2 = size * 0.5
	for _index: int in range(12):
		var at: Vector2 = Vector2(_rng.randf_range(-half.x, half.x) * 0.9, _rng.randf_range(-half.y, half.y) * 0.75)
		draw_line(at, at + Vector2(_rng.randf_range(4.0, 11.0), _rng.randf_range(-1.5, 1.5)), Color(WOOD.darkened(0.08), 0.8), _rng.randf_range(1.0, 2.0))
	# La grieta entra por abajo y no llega a las letras: el nombre tiene que leerse.
	var crack: Vector2 = Vector2(_rng.randf_range(-0.7, 0.1) * half.x, half.y - 1.0)
	for _step: int in range(3):
		var next: Vector2 = crack + Vector2(_rng.randf_range(6.0, 14.0), -_rng.randf_range(1.0, 4.0))
		draw_line(crack, next, Palette.INK, 2.4)
		crack = next
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * (half.x - 8.0), -half.y + 11.0), Vector2(side * (half.x - 8.0), -half.y + _rng.randf_range(20.0, 32.0)), Color(Palette.OXIDO, 0.55), 3.0)


func _draw_weeds() -> void:
	for index: int in range(9):
		var x: float = float(index) * 6.0 - 26.0
		var tip: Vector2 = Vector2(x * 1.3, -_rng.randf_range(12.0, 34.0))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3.0, 4.0), tip, Vector2(x + 3.0, 4.0)]), Color("#5c6b3a").lightened(_rng.randf_range(0.0, 0.22)))


func _outline(points: PackedVector2Array) -> void:
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, Palette.INK, 3.0)
