class_name StageWindow
extends CanvasLayer
## Ventana de escena: un personaje, lo que dice y opciones por tecla o clic. La usan el juicio y
## la reunión familiar (ADR 0074 y 0075).

const PLATE: Rect2 = Rect2(260.0, 90.0, 1400.0, 900.0)
const COLOR_ROOM: Color = Color("#2a1c33")
const COLOR_WOOD: Color = Color("#7a4a2c")
const COLOR_INK: Color = Color("#140a1e")
const COLOR_PAPER: Color = Color("#fff3c4")
const COLOR_TITLE: Color = Color("#ff9a3c")
const TEXT_AT: Vector2 = Vector2(440.0, 60.0)
const OPTIONS_AT: Vector2 = Vector2(60.0, 640.0)
const TEXT_WIDTH: float = 900.0

var buttons: Array[Button] = []
var title: Label
var speech: Label

var _root: Control
var _room: ColorRect
var _portrait: TextureRect
var _box: VBoxContainer


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 15


func _unhandled_input(event: InputEvent) -> void:
	for index: int in range(buttons.size()):
		if event.is_action_pressed(StringName("action_%d" % (index + 1))) and not event.is_echo():
			get_viewport().set_input_as_handled()
			buttons[index].pressed.emit()
			return


## Cada opción es [texto, Callable].
func show_options(entries: Array) -> void:
	buttons.clear()
	for child: Node in _box.get_children():
		child.queue_free()
	for index: int in range(entries.size()):
		var button: Button = Button.new()
		button.text = "%d. %s" % [index + 1, entries[index][0]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override(&"font_size", 26)
		button.pressed.connect(entries[index][1] as Callable)
		_box.add_child(button)
		buttons.append(button)


## `art` es el dibujo de art/shared, sin extensión.
func set_portrait(art: String, tint: Color = Color.WHITE) -> void:
	_portrait.modulate = tint
	_portrait.texture = load("res://art/shared/%s.svg" % art)


## Un personaje que se dibuja solo, en lugar del retrato.
func add_actor(actor: Node2D) -> void:
	_room.add_child(actor)
	_room.move_child(actor, _portrait.get_index() + 1)


func build_window() -> void:
	_root = Control.new()
	_root.theme = UiStyle.make_theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	add_rect(_root, Rect2(Vector2.ZERO, Vector2(1920.0, 1080.0)), Color(0.0, 0.0, 0.0, 0.72))
	add_rect(_root, PLATE.grow(8.0), COLOR_INK)
	_room = add_rect(_root, PLATE, COLOR_ROOM)
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.position = Vector2(60.0, 20.0)
	_portrait.size = Vector2(330.0, 310.0)
	_room.add_child(_portrait)
	# El personaje habla desde detrás de una caja.
	add_rect(_room, Rect2(40.0, 270.0, 370.0, 130.0), COLOR_INK)
	add_rect(_room, Rect2(48.0, 278.0, 354.0, 114.0), COLOR_WOOD)
	title = add_label(_room, Vector2(TEXT_AT.x, 24.0), 40, COLOR_TITLE)
	add_rect(_room, Rect2(TEXT_AT + Vector2(-14.0, 26.0), Vector2(TEXT_WIDTH + 28.0, 296.0)), COLOR_INK)
	add_rect(_room, Rect2(TEXT_AT + Vector2(-8.0, 32.0), Vector2(TEXT_WIDTH + 16.0, 284.0)), COLOR_PAPER)
	speech = add_label(_room, TEXT_AT + Vector2(10.0, 46.0), 28, COLOR_INK)
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.size = Vector2(TEXT_WIDTH - 20.0, 260.0)
	_box = VBoxContainer.new()
	_box.position = OPTIONS_AT
	_box.custom_minimum_size = Vector2(PLATE.size.x - 120.0, 0.0)
	_box.add_theme_constant_override(&"separation", 8)
	_room.add_child(_box)


func add_rect(parent: Node, area: Rect2, color: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.position = area.position
	rect.size = area.size
	parent.add_child(rect)
	return rect


func add_label(parent: Node, at: Vector2, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.position = at
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	parent.add_child(label)
	return label
