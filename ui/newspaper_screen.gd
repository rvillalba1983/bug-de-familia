class_name NewspaperScreen
extends CanvasLayer
## Una plana de «El Bulo Diario» (ADR 0078).

signal closed
signal disputed
signal ended

const SHEET: Rect2 = Rect2(430.0, 20.0, 1060.0, 880.0)
const PAPER: Color = Color("#efe6cc")
const INK: Color = Color("#1c1722")
const PHOTO: Rect2 = Rect2(40.0, 300.0, 380.0, 270.0)

var buttons: Array[Button] = []

var _sheet: ColorRect


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 15


func _unhandled_input(event: InputEvent) -> void:
	for index: int in range(buttons.size()):
		if event.is_action_pressed(StringName("action_%d" % (index + 1))) and not event.is_echo():
			get_viewport().set_input_as_handled()
			buttons[index].pressed.emit()
			return


## `ending` es el texto de la opción de dictar tus memorias. Vacío si aún es pronto.
func open(press: Press, ending: String = "") -> void:
	for child: Node in get_children():
		child.queue_free()
	buttons.clear()
	var root: Control = Control.new()
	root.theme = UiStyle.make_theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_rect(root, Rect2(Vector2.ZERO, Vector2(1920.0, 1080.0)), Color(0.0, 0.0, 0.0, 0.72))
	_rect(root, SHEET.grow(6.0), INK)
	_sheet = _rect(root, SHEET, PAPER)
	_text(Rect2(20.0, 8.0, 1020.0, 90.0), str(press.data["name"]), 76, true)
	_text(Rect2(40.0, 100.0, 980.0, 30.0), "%s  ·  Número %d" % [press.data["motto"], press.number], 22, true)
	_rect(_sheet, Rect2(30.0, 138.0, 1000.0, 5.0), INK)
	_text(Rect2(40.0, 156.0, 980.0, 130.0), str(press.pages[0]["title"]), 50, true)
	_rect(_sheet, PHOTO, INK)
	var photo: PressPhoto = PressPhoto.new()
	photo.position = PHOTO.position
	_sheet.add_child(photo)
	_text(Rect2(450.0, 300.0, 570.0, 270.0), str(press.pages[0]["text"]), 30)
	_rect(_sheet, Rect2(30.0, 592.0, 1000.0, 5.0), INK)
	for index: int in range(1, press.pages.size()):
		var left: float = 40.0 + 505.0 * float(index - 1)
		_text(Rect2(left, 610.0, 470.0, 90.0), str(press.pages[index]["title"]), 30)
		_text(Rect2(left, 700.0, 470.0, 170.0), str(press.pages[index]["text"]), 24)
	_rect(_sheet, Rect2(528.0, 610.0, 4.0, 250.0), INK)
	_button(root, Vector2(SHEET.position.x, 920.0), str(press.data["leave"]), closed)
	if not press.disputed:
		_button(root, Vector2(SHEET.position.x, 920.0 + 40.0 * float(buttons.size())), str(press.data["demand"]), disputed)
	if not ending.is_empty():
		_button(root, Vector2(SHEET.position.x, 920.0 + 40.0 * float(buttons.size())), ending, ended)


func _button(root: Control, at: Vector2, text: String, action: Signal) -> void:
	var button: Button = Button.new()
	button.text = "%d. %s" % [buttons.size() + 1, text]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override(&"font_size", 24)
	button.position = at
	button.custom_minimum_size.x = SHEET.size.x
	button.pressed.connect(func() -> void: action.emit())
	root.add_child(button)
	buttons.append(button)


func _rect(parent: Node, area: Rect2, color: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.position = area.position
	rect.size = area.size
	parent.add_child(rect)
	return rect


func _text(area: Rect2, text: String, font_size: int, centered: bool = false) -> void:
	var label: Label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", INK)
	label.add_theme_constant_override(&"outline_size", 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.text = text
	label.position = area.position
	label.size = area.size
	_sheet.add_child(label)
