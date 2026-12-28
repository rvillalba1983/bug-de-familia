class_name PressPhoto
extends Node2D
## Foto de portada: tú, movido y de espaldas a la verdad (ADR 0078).

const SIZE: Vector2 = Vector2(380.0, 270.0)
const INK: Color = Color("#1c1722")
const LIGHT: Color = Color("#cfc6ae")
const GREY: Color = Color("#8d8678")


func _draw() -> void:
	draw_rect(Rect2(Vector2(6.0, 6.0), SIZE - Vector2(12.0, 12.0)), LIGHT)
	draw_rect(Rect2(6.0, 190.0, SIZE.x - 12.0, 74.0), GREY)
	for house: float in [20.0, 110.0, 270.0]:
		draw_rect(Rect2(house, 100.0, 70.0, 92.0), GREY)
		draw_rect(Rect2(house + 24.0, 124.0, 20.0, 24.0), LIGHT)
	var middle: Vector2 = Vector2(200.0, 120.0)
	# Dos veces, porque salió movida.
	for ghost: Vector2 in [Vector2(16.0, -5.0), Vector2.ZERO]:
		var tone: Color = Color(INK, 0.35) if ghost != Vector2.ZERO else INK
		var at: Vector2 = middle + ghost
		for side: float in [-1.0, 1.0]:
			draw_line(at + Vector2(0.0, 34.0), at + Vector2(74.0 * side, -20.0), tone, 15.0)
			draw_line(at + Vector2(0.0, 50.0), at + Vector2(66.0 * side, 64.0), tone, 15.0)
			draw_line(at + Vector2(0.0, 80.0), at + Vector2(28.0 * side, 130.0), tone, 17.0)
		draw_line(at + Vector2(0.0, 20.0), at + Vector2(0.0, 86.0), tone, 40.0)
		draw_circle(at, 33.0, tone)
	draw_circle(middle + Vector2(-11.0, -3.0), 8.0, LIGHT)
	draw_circle(middle + Vector2(12.0, -5.0), 11.0, LIGHT)
	draw_circle(middle + Vector2(-11.0, -3.0), 3.0, INK)
	draw_circle(middle + Vector2(12.0, -5.0), 3.0, INK)
	draw_line(middle + Vector2(-12.0, 17.0), middle + Vector2(14.0, 13.0), LIGHT, 5.0)
	for dot: int in range(24 * 17):
		draw_circle(Vector2(14.0 + 15.4 * float(dot % 24), 14.0 + 15.4 * float(int(dot / 24.0))), 1.6, Color(INK, 0.35))
