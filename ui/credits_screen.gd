class_name CreditsScreen
extends CanvasLayer
## Créditos y licencias (ADR 0110). Se abre desde el menú de inicio, F1 y el final. Esc la cierra.

const DATA_PATH: String = "res://data/ui/credits.json"
const FONT_LICENCE_PATH: String = "res://art/fuentes/OFL.txt"
const PLATE: Rect2 = Rect2(260.0, 60.0, 1400.0, 960.0)
const BODY: Rect2 = Rect2(308.0, 160.0, 1304.0, 730.0)
const BUTTON_SIZE: Vector2 = Vector2(420.0, 76.0)
const BUTTONS_Y: float = 916.0
const LINK: String = "[url=%s][color=#00e5ff]%s[/color][/url]"

var body: RichTextLabel
var shows_licences: bool = false

var _data: Dictionary
var _switch: Button
var _links: RegEx


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	_links = RegEx.create_from_string("https?://[^\\s),]+")


func _ready() -> void:
	_data = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.INK, 0.9)
	dim.size = Vector2(1920.0, 1080.0)
	add_child(dim)
	var plate: Panel = Panel.new()
	plate.position = PLATE.position
	plate.size = PLATE.size
	plate.add_theme_stylebox_override(&"panel", MenuButtonStyle.ring_box(Palette.MORA))
	add_child(plate)
	var title: Label = Label.new()
	title.text = str(_data["title"])
	title.position = Vector2(BODY.position.x, 84.0)
	title.add_theme_font_override(&"font", UiStyle.FONT_LOUD)
	title.add_theme_font_size_override(&"font_size", 52)
	title.add_theme_color_override(&"font_color", Palette.OBRA)
	add_child(title)
	_build_body()
	_switch = _add_button(0, BODY.position.x, "", _toggle_licences)
	_add_button(1, BODY.end.x - BUTTON_SIZE.x, str(_data["close"]), queue_free)
	_show_page()


## Mientras está abierta, ninguna tecla llega a lo que hay detrás.
func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed(&"close_panel") and not event.is_echo():
		queue_free()


## La letra del motor tiene todos los signos de los nombres; Bangers, no.
func _build_body() -> void:
	body = RichTextLabel.new()
	body.position = BODY.position
	body.size = BODY.size
	body.bbcode_enabled = true
	body.focus_mode = Control.FOCUS_ALL
	body.add_theme_font_size_override(&"normal_font_size", 23)
	body.add_theme_font_size_override(&"bold_font_size", 24)
	body.add_theme_color_override(&"default_color", Palette.HUESO)
	body.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	body.meta_clicked.connect(func(link: Variant) -> void: OS.shell_open(str(link)))
	add_child(body)
	body.grab_focus()


func _add_button(index: int, left: float, text: String, action: Callable) -> Button:
	var corner: Control = Control.new()
	corner.position = Vector2(left, BUTTONS_Y)
	add_child(corner)
	return MenuButtonStyle.make_button(corner, index, text, action, BUTTON_SIZE)


func _toggle_licences() -> void:
	shows_licences = not shows_licences
	_show_page()


func _show_page() -> void:
	_switch.text = str(_data["show_credits" if shows_licences else "show_licences"])
	body.clear()
	if shows_licences:
		body.add_text(licences_text())
	else:
		body.append_text(_credits_bbcode())
	body.scroll_to_line(0)


func _credits_bbcode() -> String:
	var parts: PackedStringArray = PackedStringArray()
	for section: Dictionary in _data["sections"]:
		if section.has("title"):
			parts.append("[font_size=34][color=#ffd400]%s[/color][/font_size]" % section["title"])
		if section.has("text"):
			parts.append(_with_links(str(section["text"])) + "\n")
		for work: Dictionary in section.get("works", []):
			parts.append("[b]%s[/b]\n%s\n%s\n%s\n" % [
				work["use"], work["title"], work["authors"], _with_links(str(work["url"])),
			])
	return "\n".join(parts)


func _with_links(text: String) -> String:
	return _links.sub(text, LINK % ["$0", "$0"], true)


## Los textos completos que piden la letra Bangers, Godot y lo que Godot lleva dentro.
static func licences_text() -> String:
	var parts: PackedStringArray = PackedStringArray([
		"BANGERS", FileAccess.get_file_as_string(FONT_LICENCE_PATH),
		"GODOT ENGINE", Engine.get_license_text(),
	])
	for component: Dictionary in Engine.get_copyright_info():
		parts.append(str(component["name"]).to_upper())
		for part: Dictionary in component["parts"]:
			for owner: String in part["copyright"]:
				parts.append("Copyright (c) " + owner)
			parts.append("License: %s\n" % part["license"])
	var licences: Dictionary = Engine.get_license_info()
	for id: String in licences:
		parts.append("%s\n\n%s\n" % [id, licences[id]])
	return "\n".join(parts)
