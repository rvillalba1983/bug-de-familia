class_name PhenomenonOrigin
extends Node2D
## La causa de un fenómeno (ADR 0105): una grieta que late, visible de lejos.

const INK: Color = Color("#140f1e")
const RAYS: int = 7

var color: Color = Color.WHITE

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = Vector2(0.0, -34.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 26.0, Color(0.0, 0.0, 0.0, 0.3))
	draw_set_transform(Vector2.ZERO)
	for ring: int in range(3):
		var part: float = fposmod(_time * 0.5 + ring / 3.0, 1.0)
		draw_arc(center, 20.0 + part * 60.0, 0.0, TAU, 28, Color(color, 0.7 * (1.0 - part)), 4.0)
	for ray: int in range(RAYS):
		var tip: Vector2 = Vector2.from_angle(TAU * ray / RAYS + _time * 0.8) * (24.0 + sin(_time * 5.0 + ray * 2.0) * 7.0)
		draw_line(center, center + tip, INK, 11.0)
		draw_line(center, center + tip, color, 6.0)
	draw_circle(center, 17.0, INK)
	draw_circle(center, 13.0, color.lightened(0.5))
	draw_circle(center, 6.0 + sin(_time * 6.0) * 2.0, INK)
