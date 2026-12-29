class_name EpilogueScreen
extends StageWindow
## Las páginas del final (ADR 0079).

signal finished(leaves: bool)

const PHOTO_AT: Vector2 = Vector2(48.0, 22.0)
const PHOTO_SCALE: float = 0.93
const COLUMNS: int = 4
const CELL: Vector2 = Vector2(338.0, 106.0)
const GRID_AT: Vector2 = Vector2(48.0, 92.0)
const FACE_SCALE: float = 0.7

var epilogue: Epilogue

var _pages: Array = []
var _team: AiTeam
var _photo: PressPhoto
var _grid: ColorRect


func open(new_epilogue: Epilogue, fame: String) -> void:
	epilogue = new_epilogue
	_team = epilogue.team
	_pages = epilogue.pages(fame)
	build_window()
	_photo = PressPhoto.new()
	_photo.position = PHOTO_AT
	_photo.scale = Vector2.ONE * PHOTO_SCALE
	_room.add_child(_photo)
	_room.move_child(_photo, 0)
	turn_page()


func turn_page() -> void:
	if _grid != null:
		_grid.queue_free()
		_grid = null
	var page: Dictionary = _pages.pop_front()
	title.text = str(page["title"])
	speech.text = str(page["text"])
	if page.has("ais"):
		_show_ais(page)
	if _pages.is_empty():
		show_options([
			[epilogue.data["keep"], func() -> void: finished.emit(false)],
			[epilogue.data["finish"], func() -> void: finished.emit(true)],
			[tr("UI_MENU_CREDITS"), func() -> void: add_child(CreditsScreen.new())],
		])
	else:
		show_options([[epilogue.data["next"], turn_page]])


## Las veinte voces de una vez, tapando la foto y el papel.
func _show_ais(page: Dictionary) -> void:
	_grid = add_rect(_room, Rect2(0.0, 0.0, PLATE.size.x, 740.0), COLOR_ROOM)
	add_label(_grid, Vector2(GRID_AT.x, 24.0), 40, COLOR_TITLE).text = str(page["title"])
	var index: int = 0
	for id: String in page["ais"]:
		var at: Vector2 = GRID_AT + Vector2(CELL.x * float(index % COLUMNS), CELL.y * floorf(float(index) / COLUMNS))
		var face: AiPortrait = AiPortrait.new()
		face.id = id
		face.color = Color(str(_team.ais[id]["color"]))
		face.position = at + Vector2(30.0, 40.0)
		face.scale = Vector2.ONE * FACE_SCALE
		if _team.lost.has(id):
			face.modulate = Color(0.4, 0.4, 0.45)
		_grid.add_child(face)
		var note: Label = add_label(_grid, at + Vector2(76.0, 0.0), 19, Color.WHITE)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.text = "%s\n%s" % [_team.ais[id]["name"], page["ais"][id]]
		note.size = Vector2(CELL.x - 90.0, CELL.y)
		index += 1
	_room.move_child(_box, -1)
