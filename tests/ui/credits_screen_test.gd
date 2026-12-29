extends GdUnitTestSuite
## Los créditos nombran a quien obligan las licencias y se abren desde donde toca (ADR 0110).

const VOICES_DOC: String = "res://docs/creditos_voces.md"


func before_test() -> void:
	InputBindings.install()


func _screen() -> CreditsScreen:
	var screen: CreditsScreen = auto_free(CreditsScreen.new())
	add_child(screen)
	return screen


func _credits_in(node: Node) -> Array[Node]:
	return node.get_children().filter(func(child: Node) -> bool: return child is CreditsScreen)


func _press(node: Node, text: String) -> void:
	for button: Node in node.find_children("*", "Button", true, false):
		if (button as Button).text == text:
			(button as Button).pressed.emit()
			return
	fail("No hay botón «%s»" % text)


func test_every_attribution_voice_is_credited() -> void:
	var shown: String = _screen().body.get_parsed_text()
	var checked: int = 0
	for line: String in FileAccess.get_file_as_string(VOICES_DOC).split("\n"):
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 5 or not cells[3].replace("-", " ").contains("CC BY"):
			continue
		checked += 1
		assert_str(shown).contains(cells[4].strip_edges())
	assert_int(checked).is_greater_equal(8)
	assert_str(shown).contains("https://creativecommons.org/licenses/by/4.0/")
	assert_str(shown).contains("https://www.openslr.org/109/")


func test_full_licences_include_font_and_engine() -> void:
	var screen: CreditsScreen = _screen()
	screen._toggle_licences()
	var shown: String = screen.body.get_parsed_text()
	assert_str(shown).contains("SIL OPEN FONT LICENSE Version 1.1")
	assert_str(shown).contains("Juan Linietsky")
	assert_str(shown).contains("FreeType")
	screen._toggle_licences()
	assert_str(screen.body.get_parsed_text()).contains("VCTK")


func test_exports_carry_the_font_licence() -> void:
	var presets: ConfigFile = ConfigFile.new()
	presets.load("res://export_presets.cfg")
	for section: String in presets.get_sections():
		if presets.has_section_key(section, "include_filter"):
			assert_str(presets.get_value(section, "include_filter")).contains("art/fuentes/OFL.txt")


func test_opens_from_the_start_menu_and_the_help() -> void:
	var loading: LoadingScreen = auto_free(LoadingScreen.new())
	add_child(loading)
	loading._show_menu_buttons()
	_press(loading, "Créditos")
	assert_int(_credits_in(loading).size()).is_equal(1)
	var panel: ControlsPanel = auto_free(ControlsPanel.new())
	add_child(panel)
	_press(panel, "Créditos")
	assert_int(_credits_in(panel).size()).is_equal(1)


func test_escape_closes_only_the_credits() -> void:
	var pause: TacticalPause = auto_free(TacticalPause.new())
	add_child(pause)
	var panel: ControlsPanel = auto_free(ControlsPanel.new())
	panel.pause = pause
	add_child(panel)
	panel.toggle()
	_press(panel, "Créditos")
	var event: InputEventKey = InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.physical_keycode = KEY_ESCAPE
	event.pressed = true
	get_viewport().push_input(event)
	await get_tree().process_frame
	assert_int(_credits_in(panel).size()).is_equal(0)
	assert_bool(panel.is_open).is_true()
	panel.toggle()
