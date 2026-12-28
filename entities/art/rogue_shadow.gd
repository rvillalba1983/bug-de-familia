class_name RogueShadow
extends Node2D
## Dibujo de tu sombra cuando va por libre (ADR 0080): una silueta tumbada con ojos propios.

enum Gesture { NONE, POINT, GREET, SNITCH, MOCK }

const INK: Color = Color(0.05, 0.03, 0.1, 0.85)
const EYE: Color = Color("#fff3c4")
const LEAN: Vector2 = Vector2(0.86, 0.42)
const LENGTH: float = 104.0
const ARM: float = 58.0
const ARM_WIDTH: float = 11.0
const HEAD_RADIUS: float = 19.0

var gesture: Gesture = Gesture.NONE:
	set(value):
		gesture = value
		queue_redraw()
## Hacia dónde señala.
var aim: Vector2 = Vector2.RIGHT

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	if gesture != Gesture.NONE:
		queue_redraw()


func _draw() -> void:
	var side: Vector2 = LEAN.orthogonal()
	var hop: float = absf(sin(_time * 9.0)) * 10.0 if gesture == Gesture.SNITCH else 0.0
	var sway: float = sin(_time * 5.0) * 9.0 if gesture == Gesture.MOCK else 0.0
	var chest: Vector2 = LEAN * (LENGTH * 0.66 + hop) + side * sway * 0.5
	var head: Vector2 = LEAN * (LENGTH + hop) + side * sway
	draw_colored_polygon(PackedVector2Array([
		-side * 13.0, side * 13.0, chest + side * 21.0, chest - side * 21.0,
	]), INK)
	draw_circle(chest, 21.0, INK)
	draw_circle(head, HEAD_RADIUS, INK)
	for hand: Vector2 in _hands(chest, side):
		draw_line(chest, hand, INK, ARM_WIDTH)
		draw_circle(hand, ARM_WIDTH * 0.8, INK)
	if gesture == Gesture.POINT:
		draw_line(chest + aim * ARM, chest + aim * (ARM + 20.0), INK, 5.0)
	for eye: float in [-7.0, 7.0]:
		draw_circle(head + side * eye, 4.5, EYE)
		draw_circle(head + side * eye + aim * 1.8, 2.0, INK)


func _hands(chest: Vector2, side: Vector2) -> Array[Vector2]:
	var low: Vector2 = -LEAN * 34.0
	var high: Vector2 = LEAN * 44.0
	var wave: Vector2 = side * sin(_time * 11.0) * 14.0
	match gesture:
		Gesture.POINT:
			return [chest + aim * ARM, chest + low + side * 30.0]
		Gesture.GREET:
			return [chest + high - side * 26.0 + wave, chest + low + side * 30.0]
		Gesture.SNITCH:
			return [chest + high - side * 34.0 + wave, chest + high + side * 34.0 - wave]
		Gesture.MOCK:
			return [chest - side * 46.0, chest + side * 46.0]
	return [chest + low - side * 30.0, chest + low + side * 30.0]
