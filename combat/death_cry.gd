class_name DeathCry
extends Node2D
## Onomatopeya de una muerte extraña: salta, se queda un instante y se borra.

const POP: float = 0.16
const STAY: float = 1.1
const FADE: float = 0.35
const TILT: float = -0.12
## Tamaño de letra: que se lea en los pequeños y no tape la pantalla en los jefes.
const SMALLEST: int = 12
const BIGGEST: int = 34

var _text: String = ""
var _wait: float = 0.0
var _age: float = 0.0
var _size: int = 16


func setup(text: String, wait: float, height: float) -> void:
	_text = text
	_wait = wait
	_size = clampi(roundi(height * 0.62), SMALLEST, BIGGEST)
	add_to_group(Overlay3D.FLOATING)
	z_index = 1


func _process(delta: float) -> void:
	_age += delta
	if _age > _wait + POP + STAY + FADE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var age: float = _age - _wait
	if age <= 0.0:
		return
	var grow: float = 1.0 + 0.35 * maxf(0.0, 1.0 - absf(age - POP) / POP)
	if age < POP:
		grow = age / POP * 1.35
	var alpha: float = clampf((POP + STAY + FADE - age) / FADE, 0.0, 1.0)
	var font: Font = UiStyle.FONT_LOUD
	var width: float = font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size).x
	draw_set_transform(Vector2(0.0, -age * _size * 0.35), TILT, Vector2.ONE * grow)
	var at: Vector2 = Vector2(-width * 0.5, 0.0)
	@warning_ignore("integer_division")
	draw_string_outline(font, at, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size, _size / 3, Color(Palette.INK, alpha))
	draw_string(font, at, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size, Color(Palette.OBRA, alpha))
