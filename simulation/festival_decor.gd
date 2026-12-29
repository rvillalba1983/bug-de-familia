class_name FestivalDecor
extends Node2D
## Adorno de la fiesta del día. Si el jugador la revienta, se queda hecho polvo.

const COLOR_POLE: Color = Color("#8a5a34")
const COLOR_ROPE: Color = Color("#f6e7c8")
const FLAGS: Array[Color] = [Color("#ff2d8a"), Color("#00e5ff"), Color("#c6ff00"), Color("#ffd400")]
const COLOR_RUIN: Color = Color("#6a5f70")
const COLOR_LOST: Color = Color("#ffd400")
const WIDTH: float = 130.0
const POLE_HEIGHT: float = 78.0
const FLAG_COUNT: int = 12
const FLAG_HALF: float = 7.0
const FLAG_DROP: float = 16.0
const SAG: float = 18.0
const LINE: float = 1.6

var title: String = ""
var ruined: bool = false


func show_at(at: Vector2, new_title: String, is_ruined: bool) -> void:
	position = at
	title = new_title
	ruined = is_ruined
	queue_redraw()


func _draw() -> void:
	for side: float in [-WIDTH, WIDTH]:
		_draw_pole(side)
	var rope: PackedVector2Array = PackedVector2Array()
	for step: int in range(25):
		rope.append(_rope_at(float(step) / 24.0))
	draw_polyline(rope, Palette.INK, 3.4)
	draw_polyline(rope, COLOR_ROPE, 1.4)
	for index: int in range(FLAG_COUNT):
		_draw_flag(index)


## Punto de la cuerda; `share` va de 0 a 1. Reventada, cuelga más.
func _rope_at(share: float) -> Vector2:
	var sag: float = (SAG * 2.0 if ruined else SAG) * (1.0 - pow(2.0 * share - 1.0, 2.0))
	return Vector2(lerpf(-WIDTH, WIDTH, share), -POLE_HEIGHT + 4.0 + sag)


func _draw_pole(x: float) -> void:
	draw_set_transform(Vector2(x, 0.0), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 9.0, Color(0.0, 0.0, 0.0, 0.3))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(x - 2.0, -POLE_HEIGHT, 4.0, POLE_HEIGHT).grow(LINE), Palette.INK)
	draw_rect(Rect2(x - 2.0, -POLE_HEIGHT, 4.0, POLE_HEIGHT), COLOR_POLE)
	draw_rect(Rect2(x - 2.0, -POLE_HEIGHT, 1.4, POLE_HEIGHT), COLOR_POLE.lightened(0.3))
	draw_circle(Vector2(x, -POLE_HEIGHT - 2.0), 4.0 + LINE, Palette.INK)
	draw_circle(Vector2(x, -POLE_HEIGHT - 2.0), 4.0, COLOR_RUIN if ruined else COLOR_LOST)


func _draw_flag(index: int) -> void:
	## De la reventada faltan banderines, y los que quedan están rotos.
	if ruined and index % 3 == 1:
		return
	var at: Vector2 = _rope_at((float(index) + 0.5) / float(FLAG_COUNT))
	var color: Color = COLOR_RUIN if ruined else FLAGS[index % FLAGS.size()]
	var tip: Vector2 = at + Vector2(3.0 if ruined else 0.0, FLAG_DROP * (0.6 if ruined else 1.0))
	var cloth: PackedVector2Array = PackedVector2Array([at - Vector2(FLAG_HALF, 0.0), at + Vector2(FLAG_HALF, 0.0), tip])
	draw_colored_polygon(cloth, color)
	draw_colored_polygon(PackedVector2Array([at, cloth[1], tip]), color.darkened(0.18))
	cloth.append(cloth[0])
	draw_polyline(cloth, Palette.INK, LINE)
