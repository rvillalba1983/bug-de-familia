class_name PhotoFrame
extends CanvasLayer
## Foto robada del periódico (ADR 0086): marco, titular y, si no molesta, un destello.

const EDGE: float = 46.0
const FOOT: float = 150.0
const FLASH_SECONDS: float = 0.45
const COLOR_PAPER: Color = Color("#fff3c4")
const COLOR_INK: Color = Color("#140a1e")

var _flash: ColorRect


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 12


## `left`: lo que ocupan los paneles, que no salen en la foto.
func setup(headline: String, left: float) -> void:
	var screen: Vector2 = get_viewport().get_visible_rect().size
	for side: Rect2 in [
		Rect2(left, 0.0, screen.x - left, EDGE), Rect2(left, 0.0, EDGE, screen.y),
		Rect2(screen.x - EDGE, 0.0, EDGE, screen.y), Rect2(left, screen.y - FOOT, screen.x - left, FOOT),
	]:
		_add_rect(side, COLOR_PAPER)
	var label: Label = Label.new()
	label.text = headline
	label.position = Vector2(left + EDGE, screen.y - FOOT)
	label.size = Vector2(screen.x - left - EDGE * 2.0, FOOT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override(&"font", UiStyle.FONT_LOUD)
	label.add_theme_font_size_override(&"font_size", GameSettings.font_size(44))
	label.add_theme_color_override(&"font_color", COLOR_INK)
	add_child(label)
	if not GameSettings.reduce_motion:
		_flash = _add_rect(Rect2(Vector2.ZERO, screen), Color.WHITE)


func _process(delta: float) -> void:
	if _flash != null and _flash.color.a > 0.0:
		_flash.color.a = maxf(_flash.color.a - delta / FLASH_SECONDS, 0.0)


func _add_rect(area: Rect2, color: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.position = area.position
	rect.size = area.size
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect
