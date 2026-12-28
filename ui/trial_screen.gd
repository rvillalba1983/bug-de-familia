class_name TrialScreen
extends StageWindow
## Sala del juicio: el juez, el acusado y las IAs de la defensa (ADR 0074).

signal finished(verdict: String)
signal answered(goes: bool)

const LAWYER_GAP: float = 440.0
const LAWYER_AT: Vector2 = Vector2(110.0, 490.0)

var trial: Trial
var ais: Dictionary = {}

var _whispers: Dictionary = {}


## La citación: ir o salir corriendo.
func summon(new_trial: Trial, team: Dictionary, crimes: int) -> void:
	trial = new_trial
	ais = team
	build_window()
	set_portrait(SpeciesCatalog.art(trial.race))
	var paper: Dictionary = trial.data["summons"]
	title.text = str(paper["title"])
	speech.text = str(paper["text"]) % [SpeciesCatalog.plural(trial.race), crimes]
	show_options([
		[paper["go"], func() -> void: answered.emit(true)],
		[paper["run"], func() -> void: answered.emit(false)],
	])


func begin() -> void:
	title.text = str(trial.data["judges"][trial.race])
	for index: int in range(trial.lawyers.size()):
		_add_lawyer(trial.lawyers[index], index)
	speech.text = str(trial.data["opening"])
	show_options([["Que empiece esto.", _next_charge]])


func _next_charge() -> void:
	if trial.is_over():
		_show_verdict()
		return
	if trial.must_accuse():
		speech.text = str(trial.data["accuse"])
		var suspects: Array = []
		for id: String in trial.lawyers:
			suspects.append(["%s." % ais[id]["name"], _accuse.bind(id)])
		show_options(suspects)
		return
	speech.text = trial.charges[trial.round_index]
	var entries: Array = []
	for id: String in trial.lawyers:
		entries.append([tr("TRIAL_CALL") % ais[id]["name"], _defend.bind(id)])
	entries.append([trial.data["self_label"], _defend.bind("")])
	show_options(entries)


func _defend(id: String) -> void:
	var said: Array[String] = trial.defend(id)
	var who: String = tr("TRIAL_YOU") if id.is_empty() else str(ais[id]["name"])
	speech.text = "%s: %s\n\n%s: %s" % [who, said[0], tr("TRIAL_JUDGE"), said[1]]
	show_options([[tr("TRIAL_NEXT"), _next_charge]])


func _accuse(id: String) -> void:
	var key: String = "accuse_good" if trial.accuse(id) else "accuse_bad"
	speech.text = str(trial.data[key]) % ais[id]["name"]
	show_options([["¿Y el veredicto?", _show_verdict]])


func _show_verdict() -> void:
	var text: Dictionary = trial.data["verdicts"][trial.verdict]
	title.text = str(text["title"])
	speech.text = str(text["text"])
	show_options([[trial.data["leave"], func() -> void: finished.emit(trial.verdict)]])


func _add_lawyer(id: String, index: int) -> void:
	var portrait: AiPortrait = AiPortrait.new()
	portrait.id = id
	portrait.color = Color(str(ais[id]["color"]))
	portrait.position = PLATE.position + LAWYER_AT + Vector2(LAWYER_GAP * float(index), 0.0)
	_root.add_child(portrait)
	_whispers[id] = trial.whisper(id)
	var note: Label = add_label(_root, portrait.position + Vector2(66.0, -50.0), 23, Color.WHITE)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.text = "%s\n«%s»" % [ais[id]["name"], _whispers[id]]
	note.size = Vector2(LAWYER_GAP - 140.0, 120.0)
