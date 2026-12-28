class_name PrankProp
extends Node2D
## Dibujo de un cartel cambiable, de un tendedero (ADR 0073) de un «se busca» (ADR 0074)
## o de una despedida (ADR 0075).

const INK: Color = Color("#140f1e")
const WOOD: Color = Color("#8a5a34")
const PAPER: Color = Color("#fff3c4")
const CLOTHES: Array[Color] = [Color("#ff5fa8"), Color("#35e0ff"), Color("#c6ff00")]
const LINE: float = 5.0

enum Kind { SIGN, CLOTHES, WANTED, REMAINS, GRAVE }

var kind: Kind = Kind.SIGN
var faded: bool = false:
	set(value):
		faded = value
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 44.0, Color(0.0, 0.0, 0.0, 0.28))
	draw_set_transform(Vector2.ZERO)
	match kind:
		Kind.SIGN:
			_draw_sign()
		Kind.CLOTHES:
			_draw_line()
		Kind.WANTED:
			_draw_wanted()
		Kind.REMAINS:
			_draw_remains()
		Kind.GRAVE:
			_draw_grave()


func _draw_sign() -> void:
	draw_line(Vector2(0.0, 0.0), Vector2(0.0, -60.0), INK, 14.0)
	draw_line(Vector2(0.0, -2.0), Vector2(0.0, -60.0), WOOD, 7.0)
	draw_set_transform(Vector2(0.0, -78.0), -0.05)
	var board: Rect2 = Rect2(-52.0, -30.0, 104.0, 58.0)
	draw_rect(board.grow(LINE), INK)
	draw_rect(board, PAPER)
	for row: int in range(3):
		var width: float = [78.0, 60.0, 70.0][row]
		draw_line(Vector2(-width * 0.5, -14.0 + 14.0 * row), Vector2(width * 0.5, -14.0 + 14.0 * row), INK, LINE)
	draw_set_transform(Vector2.ZERO)


## La foto se parece poco, pero los cuatro brazos ayudan.
func _draw_wanted() -> void:
	draw_line(Vector2(0.0, 0.0), Vector2(0.0, -60.0), INK, 14.0)
	draw_line(Vector2(0.0, -2.0), Vector2(0.0, -60.0), WOOD, 7.0)
	draw_set_transform(Vector2(0.0, -104.0), 0.04)
	var board: Rect2 = Rect2(-42.0, -56.0, 84.0, 112.0)
	draw_rect(board.grow(LINE), INK)
	draw_rect(board, PAPER)
	draw_string(UiStyle.FONT_LOUD, Vector2(-40.0, -34.0), "SE BUSCA", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 20, INK)
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(0.0, 24.0), Vector2(side * 30.0, 8.0), INK, 6.0)
		draw_line(Vector2(0.0, 30.0), Vector2(side * 30.0, 34.0), INK, 6.0)
	draw_circle(Vector2(0.0, 26.0), 14.0, INK)
	draw_circle(Vector2(0.0, 0.0), 19.0, INK)
	draw_circle(Vector2(0.0, 0.0), 15.0, CLOTHES[2])
	draw_circle(Vector2(-6.0, -2.0), 3.5, INK)
	draw_circle(Vector2(6.0, -2.0), 5.5, INK)
	draw_line(Vector2(-7.0, 8.0), Vector2(8.0, 6.0), INK, 3.0)
	draw_set_transform(Vector2.ZERO)


## Un montoncito de tornillos y una mano que asoma.
func _draw_remains() -> void:
	draw_circle(Vector2(0.0, -8.0), 27.0, INK)
	draw_circle(Vector2(0.0, -8.0), 22.0, Color("#8c93a6"))
	for finger: float in [-10.0, 0.0, 10.0]:
		draw_line(Vector2(finger * 0.6, -22.0), Vector2(finger, -48.0), INK, 13.0)
		draw_line(Vector2(finger * 0.6, -22.0), Vector2(finger, -47.0), CLOTHES[2], 6.0)
	for bolt: Vector2 in [Vector2(-30.0, 2.0), Vector2(28.0, 0.0), Vector2(10.0, 8.0)]:
		draw_circle(bolt, 7.0, INK)
		draw_circle(bolt, 4.0, PAPER)


func _draw_grave() -> void:
	draw_colored_polygon(_ellipse(Vector2(0.0, 6.0), Vector2(58.0, 20.0)), INK)
	draw_colored_polygon(_ellipse(Vector2(0.0, 5.0), Vector2(52.0, 15.0)), Color("#6b4630"))
	var stone: PackedVector2Array = PackedVector2Array([
		Vector2(-32.0, 0.0), Vector2(-30.0, -58.0), Vector2(-14.0, -78.0), Vector2(14.0, -78.0), Vector2(30.0, -58.0), Vector2(32.0, 0.0),
	])
	draw_colored_polygon(stone, Color("#a9a7b8"))
	stone.append(stone[0])
	draw_polyline(stone, INK, LINE)
	draw_line(Vector2(0.0, -66.0), Vector2(0.0, -34.0), INK, LINE)
	draw_line(Vector2(-11.0, -56.0), Vector2(11.0, -56.0), INK, LINE)
	draw_line(Vector2(-18.0, -20.0), Vector2(18.0, -20.0), INK, 3.0)
	draw_circle(Vector2(38.0, -4.0), 9.0, INK)
	draw_circle(Vector2(38.0, -4.0), 6.0, CLOTHES[0])


func _ellipse(at: Vector2, radius: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for step: int in range(20):
		points.append(at + Vector2.from_angle(TAU * step / 20.0) * radius)
	return points


func _draw_line() -> void:
	for side: float in [-70.0, 70.0]:
		draw_line(Vector2(side, 0.0), Vector2(side, -96.0), INK, 13.0)
		draw_line(Vector2(side, -2.0), Vector2(side, -94.0), WOOD, 6.0)
	draw_polyline(PackedVector2Array([Vector2(-70.0, -90.0), Vector2(0.0, -80.0), Vector2(70.0, -90.0)]), INK, 4.0)
	for index: int in range(1 if faded else CLOTHES.size()):
		var at: Vector2 = Vector2(-40.0 + 40.0 * index, -84.0)
		var cloth: PackedVector2Array = PackedVector2Array([
			at + Vector2(-15.0, 0.0), at + Vector2(15.0, 0.0), at + Vector2(12.0, 44.0), at + Vector2(-12.0, 40.0),
		])
		draw_colored_polygon(cloth, CLOTHES[index])
		cloth.append(cloth[0])
		draw_polyline(cloth, INK, LINE)
