class_name ConversationBar
extends CanvasLayer
## Opciones del jugador en la parte inferior, sin ventana intrusiva.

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
	_box.position = Vector2(420.0, TOP)
	_box.custom_minimum_size = Vector2(1080.0, 0.0)
	add_child(_box)
	var number: int = 1
	for entry: Array in entries:
		var button: Button = Button.new()
		## Solo las primeras tienen tecla; las demás, con el ratón.
		button.text = "%d. %s" % [number, entry[0]] if number <= ActionSystem.MAX_KEYS else str(entry[0])
		button.pressed.connect(entry[1] as Callable)
		_box.add_child(button)
		buttons.append(button)
		number += 1
	## Con muchas opciones el bloque sube para no salirse de la pantalla.
	_box.position.y = minf(TOP, BOTTOM - _box.get_combined_minimum_size().y)


func clear() -> void:
	buttons.clear()
	if _box != null:
		_box.queue_free()
		_box = null
