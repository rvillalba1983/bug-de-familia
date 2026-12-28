class_name DareCard
extends Control
## Tarjeta del reto que propone una IA: qué hay que hacer, cuánto llevas y con qué teclas.

const PLATE: Rect2 = Rect2(1400.0, 24.0, 496.0, 172.0)
const MARGIN: float = 18.0
const BAR_HEIGHT: float = 12.0
const COLOR_WON: Color = Color("#c6ff00")

var dares: AiDares

var _title: Label
var _body: Label
var _keys: Label
var _shown: String = ""


func _ready() -> void:
	position = PLATE.position
	size = PLATE.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title = _make_label(MARGIN - 8.0, 24, UiStyle.COLOR_EDGE)
	_body = _make_label(44.0, 22, Color.WHITE)
	_body.size = Vector2(PLATE.size.x - MARGIN * 2.0, 70.0)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_keys = _make_label(PLATE.size.y - 36.0, 20, Color("#ffcf40"))
	visible = false


func _process(_delta: float) -> void:
	visible = dares.phase != AiDares.Phase.WAITING or dares.result_left > 0.0
	if not visible:
		_shown = ""
		return
	# Solo se redibuja al cambiar algo que se ve.
	var state: String = "%d %s %d %d" % [
		dares.phase, dares.dare_id, ceili(dares.time_left), roundi(_ratio() * 100.0)
	]
	if state != _shown:
		_shown = state
		_refresh()
		queue_redraw()


func _refresh() -> void:
	match dares.phase:
		AiDares.Phase.OFFERED:
			_title.text = "%s te reta" % dares.speaker_name()
			_body.text = str(dares.dare()["text"])
			_keys.text = "[Y] acepto     [N] paso     %d s" % ceili(dares.time_left)
		AiDares.Phase.RUNNING:
			_title.text = "Reto de %s" % dares.speaker_name()
			_body.text = str(dares.dare()["progress"])
			_keys.text = "Quedan %d s     [N] me rindo" % ceili(dares.time_left)
		_:
			_title.text = "Se acabó"
			_body.text = dares.result_text
			_keys.text = ""


func _ratio() -> float:
	if dares.phase != AiDares.Phase.RUNNING:
		return 0.0
	return clampf(dares.progress / dares.goal(), 0.0, 1.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2(5.0, 6.0), size), Palette.INK)
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_PLATE)
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.COLOR_EDGE, false, 3.0)
	if dares.phase == AiDares.Phase.RUNNING:
		var bar: Rect2 = Rect2(MARGIN, size.y - 56.0, size.x - MARGIN * 2.0, BAR_HEIGHT)
		draw_rect(bar, Palette.INK)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * _ratio(), bar.size.y)), COLOR_WON)


func _make_label(top: float, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.position = Vector2(MARGIN, top)
	label.add_theme_font_override(&"font", UiStyle.FONT_LOUD)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	add_child(label)
	return label
