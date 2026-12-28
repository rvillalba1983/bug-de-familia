class_name CritterFigure
extends Node2D
## El bichito de chatarra mientras es dulce (ADR 0083): una bolita con ojos enormes y una antena.

const INK: Color = Color("#140f1e")
const BLUSH: Color = Color("#ff8fc4")
const RADIUS: float = 20.0
const HOP_RATE: float = 9.0

var color: Color = Color.WHITE
## De 0 a 1: cuanto más cerca está de mutar, más se le nota.
var sourness: float = 0.0
var moving: bool = false

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var hop: float = absf(sin(_time * HOP_RATE)) * 9.0 if moving else sin(_time * 2.5) * 1.5
	var shake: float = sin(_time * 40.0) * 2.5 * sourness
	var at: Vector2 = Vector2(shake, -RADIUS - 6.0 - hop)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, RADIUS, Color(0.0, 0.0, 0.0, 0.3))
	draw_set_transform(Vector2.ZERO)
	for foot: float in [-9.0, 9.0]:
		draw_circle(Vector2(foot, -4.0), 7.0, INK)
	draw_line(at, at + Vector2(6.0, -36.0), INK, 5.0)
	draw_circle(at + Vector2(6.0, -36.0), 7.0, INK)
	draw_circle(at + Vector2(6.0, -36.0), 4.0, BLUSH.lerp(Color.RED, sourness))
	draw_circle(at, RADIUS + 4.0, INK)
	draw_circle(at, RADIUS, color.lerp(Color("#5b7a1e"), sourness * 0.6))
	for side: float in [-1.0, 1.0]:
		draw_circle(at + Vector2(side * 9.0, -2.0), 8.0, Color.WHITE)
		draw_circle(at + Vector2(side * 9.0, -1.0), lerpf(5.0, 2.0, sourness), INK)
		draw_circle(at + Vector2(side * 14.0, 8.0), 3.5, BLUSH)
	draw_arc(at + Vector2(0.0, 7.0), 4.5, 0.2, PI - 0.2, 8, INK, 2.5)
	if sourness > 0.5:
		for tooth: float in [-3.0, 3.0]:
			draw_line(at + Vector2(tooth, 11.0), at + Vector2(tooth, 17.0), Color.WHITE, 3.0)
