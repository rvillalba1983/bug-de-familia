class_name GlitchFigure
extends Node2D
## El vecino sin textura (ADR 0082): cuadros rosas y negros, y alguna pieza que tiembla.

const INK: Color = Color("#140f1e")
const PINK: Color = Color("#ff00dc")
const CELL: float = 12.0
const OUTLINE: float = 5.0
const TICK: float = 0.35
const BLOCKS: Array[Rect2] = [
	Rect2(-18.0, -24.0, 12.0, 24.0), Rect2(6.0, -24.0, 12.0, 24.0),
	Rect2(-24.0, -72.0, 48.0, 48.0), Rect2(-40.0, -68.0, 12.0, 36.0), Rect2(28.0, -68.0, 12.0, 36.0),
	Rect2(-18.0, -112.0, 36.0, 36.0),
]

var _time: float = 0.0
var _shaken: int = -1


func _process(delta: float) -> void:
	_time += delta
	if _time >= TICK:
		_time = 0.0
		_shaken = randi() % (BLOCKS.size() * 2)
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 34.0, Color(0.0, 0.0, 0.0, 0.3))
	draw_set_transform(Vector2.ZERO)
	for index: int in range(BLOCKS.size()):
		_draw_block(Rect2(BLOCKS[index].position + (Vector2(9.0, 0.0) if index == _shaken else Vector2.ZERO), BLOCKS[index].size))
	for eye: float in [-8.0, 8.0]:
		draw_circle(Vector2(eye, -96.0), 6.0, Color.WHITE)
		draw_circle(Vector2(eye, -95.0), 2.5, INK)
	draw_line(Vector2(-7.0, -83.0), Vector2(8.0, -85.0), Color.WHITE, 3.0)


func _draw_block(area: Rect2) -> void:
	draw_rect(area.grow(OUTLINE), INK)
	for x: int in range(int(area.size.x / CELL)):
		for y: int in range(int(area.size.y / CELL)):
			if (x + y) % 2 == 0:
				draw_rect(Rect2(area.position + Vector2(x, y) * CELL, Vector2(CELL, CELL)), PINK)
