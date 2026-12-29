class_name ConversationBar
extends CanvasLayer
## Opciones del jugador en la parte inferior, sin ventana intrusiva.

## A la derecha del chat, que también se lee mientras hablas.
const LEFT: float = 510.0
const WIDTH: float = 1080.0
const TOP: float = 800.0
const BOTTOM: float = 1064.0

var buttons: Array[Button] = []

var _box: VBoxContainer


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 12


## Cada entrada es [texto, Callable].
func show_options(entries: Array) -> void:
	clear()
	_box = VBoxContainer.new()
	_box.position = Vector2(LEFT, TOP)
	_box.custom_minimum_size = Vector2(WIDTH, 0.0)
	_box.theme = _make_theme()
	add_child(_box)
	var number: int = 1
	for entry: Array in entries:
		var button: Button = Button.new()
		## Solo las primeras tienen tecla; las demás, con el ratón.
		button.text = "%d. %s" % [number, entry[0]] if number <= ActionSystem.MAX_KEYS else str(entry[0])
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(entry[1] as Callable)
		_box.add_child(button)
		buttons.append(button)
		number += 1
	## Con muchas opciones el bloque sube para no salirse de la pantalla.
	_box.position.y = minf(TOP, BOTTOM - _box.get_combined_minimum_size().y)


## Chapa como la del resto de ventanas, con la letra corriente: aquí se lee mucho.
static func _make_theme() -> Theme:
	var theme: Theme = UiStyle.make_theme()
	theme.default_font = null
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		var box: StyleBoxFlat = theme.get_stylebox(state, &"Button") as StyleBoxFlat
		box.set_content_margin_all(3.0)
		box.set_border_width_all(2)
	return theme


func clear() -> void:
	buttons.clear()
	if _box != null:
		_box.queue_free()
		_box = null
