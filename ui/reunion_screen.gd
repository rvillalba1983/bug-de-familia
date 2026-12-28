class_name ReunionScreen
extends StageWindow
## Los quince progenitores en fila, con su nota (ADR 0075).

signal finished(ending: String)

const SPEAKERS: int = 5
const TALK_CHANCE: float = 0.5
const FACE_SIZE: float = 84.0
const FACE_GAP: float = 88.0
const ROW_AT: Vector2 = Vector2(42.0, 424.0)

var grades: FamilyGrades

var _rng: RandomNumberGenerator
var _left: Array[String] = []
var _marks: Dictionary = {}


func open(new_grades: FamilyGrades, rng: RandomNumberGenerator) -> void:
	grades = new_grades
	_rng = rng
	_left = grades.speakers(SPEAKERS, rng)
	build_window()
	title.text = str(grades.data["title"])
	speech.text = "%s\n\n%s" % [grades.data["calling"], grades.data["opening"]]
	set_portrait(str(ProgenitorCatalog.entry(_left[0])["art"]))
	var index: int = 0
	for id: String in grades.grades:
		_add_face(id, ROW_AT + Vector2(FACE_GAP * float(index), 0.0))
		index += 1
	show_options([[grades.data["start"], _next]])


func _add_face(id: String, at: Vector2) -> void:
	var face: TextureRect = TextureRect.new()
	face.texture = load("res://art/shared/%s.svg" % ProgenitorCatalog.entry(id)["art"])
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.position = at
	face.size = Vector2(FACE_SIZE, FACE_SIZE + 26.0)
	_room.add_child(face)
	var mark: Label = add_label(_room, at + Vector2(0.0, FACE_SIZE + 28.0), 34, COLOR_TITLE)
	mark.size.x = FACE_SIZE
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.text = "?"
	_marks[id] = mark


func _next() -> void:
	if _left.is_empty():
		_ask()
		return
	var id: String = _left.pop_front()
	set_portrait(str(ProgenitorCatalog.entry(id)["art"]))
	title.text = str(ProgenitorCatalog.entry(id)["name"])
	speech.text = "%s\n\n%s %s" % [
		grades.opinion(id), str(grades.data["grade"]) % grades.grades[id], grades.neighbour(id, _rng),
	]
	(_marks[id] as Label).text = str(grades.grades[id])
	show_options([[tr("TRIAL_NEXT"), _next]])


## Ya han hablado bastantes: sale la nota de todos y te toca contestar.
func _ask() -> void:
	for id: String in _marks:
		(_marks[id] as Label).text = str(grades.grades[id])
	title.text = str(grades.data["title"])
	speech.text = tr("REUNION_ASK")
	show_options([
		[grades.data["nod"], _answer.bind(grades.data["nod_reply"], 0.0)],
		[grades.data["talk_back"], _talk_back],
		[grades.data["cry"], _answer.bind(grades.data["cry_reply"], FamilyGrades.BONUS * 0.5)],
	])


func _talk_back() -> void:
	var good: bool = _rng.randf() < TALK_CHANCE
	var lines: Array = grades.data["talk_good" if good else "talk_bad"]
	_answer(str(lines[_rng.randi_range(0, lines.size() - 1)]), FamilyGrades.BONUS * (1.0 if good else -1.0))


func _answer(text: String, bonus: float) -> void:
	grades.bonus = bonus
	speech.text = text
	show_options([[tr("TRIAL_NEXT"), _show_ending]])


func _show_ending() -> void:
	var ending: String = grades.ending()
	var text: Dictionary = grades.data["endings"][ending]
	title.text = str(text["title"]) % ("%.1f" % grades.average()).replace(".", ",")
	speech.text = str(text["text"])
	show_options([[grades.data["leave"], func() -> void: finished.emit(ending)]])
