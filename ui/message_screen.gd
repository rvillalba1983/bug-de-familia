class_name MessageScreen
extends CanvasLayer
## Pantalla con un título y opciones, para el menú inicial y el fin de partida.

## Provisional: con más opciones que estas se reparten en columnas y todo sube, para que quepan.
const ROWS: int = 7
const COLUMN_WIDTH: float = 400.0
const GAP: int = 16

var options: Array[Button] = []

var _box: VBoxContainer


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20


## Cada opción es [clave de texto, Callable].
func setup(title_key: String, entries: Array) -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = Color(0.05, 0.05, 0.08, 0.92)
	backdrop.size = Vector2(1920.0, 1080.0)
	add_child(backdrop)
	var box: VBoxContainer = VBoxContainer.new()
	box.position = Vector2(760.0, 400.0)
	box.custom_minimum_size = Vector2(COLUMN_WIDTH, 0.0)
	box.add_theme_constant_override(&"separation", GAP)
	add_child(box)
	_box = box
	var title: Label = Label.new()
	title.text = tr(title_key)
	title.add_theme_font_size_override(&"font_size", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var columns: int = ceili(float(entries.size()) / ROWS)
	var grid: GridContainer = GridContainer.new()
	grid.columns = maxi(columns, 1)
	grid.add_theme_constant_override(&"h_separation", GAP)
	grid.add_theme_constant_override(&"v_separation", GAP)
	box.add_child(grid)
	if columns > 1:
		var width: float = COLUMN_WIDTH * columns + GAP * (columns - 1)
		box.position = Vector2((1920.0 - width) * 0.5, 240.0)
	for entry: Array in entries:
		var button: Button = Button.new()
		button.text = tr(entry[0] as String)
		button.pressed.connect(entry[1] as Callable)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.x = COLUMN_WIDTH
		grid.add_child(button)
		options.append(button)


## Frase debajo de las opciones, por ejemplo la última del protagonista.
func add_line(text: String) -> void:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(label)
