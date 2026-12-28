class_name ZoneKnower
extends Node
## Nemesio, el vecino que sabe que es un juego (ADR 0082): se queja de los fallos, critica
## cómo juegas y te pide que no cierres la partida.

const DATA_PATH: String = "res://data/world/knower.json"
const ID: String = "enterado"
const STATE: String = "knower"
const TRICK_FLAG: String = "enterado_truco"
const JUDGED: Dictionary = {"kills": Deeds.KILLED, "pranks": Deeds.PRANK, "lost": Deeds.PIECE_LOST}

## Valores provisionales, a ajustar al probar.
const ZONES_IN: int = 3
const REFRESH: float = 5.0
const REMARK_RANGE: float = 420.0
## Segundos reales sin jugar a partir de los que nota que te fuiste.
const AWAY: float = 600.0
const TRICK_REPAIR: float = 60.0
const PORTRAIT_AT: Vector2 = Vector2(225.0, 290.0)
const PORTRAIT_SCALE: float = 2.0

## Las pruebas lo apagan para no contar con un vecino de más.
static var auto_show: bool = true

var level: ZoneBase
var manager: Node
var node: Interactable
var screen: StageWindow

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _left: float = REFRESH
var _away: float = 0.0
var _greeting: String = ""
var _pleaded: bool = false


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	var state: Dictionary = manager.oddities.get_or_add(STATE, {})
	_away = _now() - float(state.get("seen_at", _now()))
	level.investigation.option_chosen.connect(_on_option)
	# Sale siempre en las mismas zonas de cada partida: una de cada tres.
	_rng.seed = hash("enterado_%s_%d" % [level.zone_definition().id, level.rng.seed])
	var spots: Array[Vector2] = level.zone_pranks.find_spots(1, _rng)
	var comes: bool = _rng.randi() % ZONES_IN == 0
	_rng.randomize()
	if auto_show and comes and not spots.is_empty():
		appear(spots[0])
	if state.get("met", false):
		get_tree().auto_accept_quit = false


func _exit_tree() -> void:
	get_tree().auto_accept_quit = true


func appear(at: Vector2) -> void:
	_greeting = _pick("hello")
	if _away >= AWAY and manager.oddities[STATE].get("met", false):
		_greeting = str(_data["back"]).format({"tiempo": _spell(_away)})
	node = level.investigation.add_visitor(
		{"id": ID, "name": _data["name"], "race": "", "patient": true, "pos": [at.x, at.y], "dialogue": "enterado_inicio"},
		_dialogue()
	)
	node.body_hidden = true
	var figure: GlitchFigure = GlitchFigure.new()
	figure.scale = Vector2.ONE * CharacterScale.value
	node.add_child(figure)


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = REFRESH
	var state: Dictionary = manager.oddities[STATE]
	state["seen_at"] = _now()
	if node == null or not level.investigation.current_node.is_empty():
		return
	(level.investigation.case_data["dialogue"] as Dictionary).merge(_dialogue(), true)
	if not state.get("met", false) and node.global_position.distance_to(level.player.global_position) <= REMARK_RANGE:
		level.ai.say_custom(str(_data["remark"]))
		state["met"] = true
		get_tree().auto_accept_quit = false
	elif node.global_position.distance_to(level.player.global_position) <= REMARK_RANGE:
		level.gags.play(&"enterado", node)


func _dialogue() -> Dictionary:
	var ask: Dictionary = _data["ask"]
	var tricked: bool = manager.oddities[STATE].get("tricked", false)
	var fault: String = _pick("faults").format({"fps": roundi(Engine.get_frames_per_second())})
	var back: Array = [_option(ask["more"], "enterado_inicio"), _option(ask["bye"], "")]
	return {
		"enterado_inicio": {"speaker": ID, "text": _greeting, "options": [
			_option(ask["faults"], "enterado_fallos"), _option(ask["judge"], "enterado_juicio"),
			_option(ask["close"], "enterado_cerrar"),
			_option(ask["trick"], "enterado_nada" if tricked else "enterado_truco", [] if tricked else [TRICK_FLAG]),
			_option(ask["bye"], ""),
		]},
		"enterado_fallos": {"speaker": ID, "text": fault, "options": back},
		"enterado_juicio": {"speaker": ID, "text": judgement(), "options": back},
		"enterado_cerrar": {"speaker": ID, "text": _data["close"], "options": back},
		"enterado_truco": {"speaker": ID, "text": _data["trick"], "options": back},
		"enterado_nada": {"speaker": ID, "text": _data["trick_done"], "options": back},
	}


func _option(text: String, next: String, sets: Array = []) -> Dictionary:
	return {"text": text, "next": next, "requires": [], "sets": sets}


## Critica lo que más has hecho.
func judgement() -> String:
	var worst: String = "nothing"
	var most: int = 0
	for key: String in JUDGED:
		var amount: int = manager.deeds.count(JUDGED[key])
		if amount > most:
			worst = key
			most = amount
	var solved: int = manager.deeds.count("paz") + manager.deeds.count("tregua")
	if solved > most:
		worst = "good"
		most = solved
	return str(_data["judge"][worst]).format({"n": most})


func _on_option(option: Dictionary) -> void:
	if not (option["sets"] as Array).has(TRICK_FLAG) or manager.oddities[STATE].get("tricked", false):
		return
	manager.oddities[STATE]["tricked"] = true
	level.player.body.repair_worst(TRICK_REPAIR)
	level.show_notice(str(_data["trick_notice"]))
	(level.investigation.case_data["dialogue"] as Dictionary).merge(_dialogue(), true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not get_tree().auto_accept_quit:
		if _pleaded or level.player.body.is_dead:
			get_tree().quit()
		else:
			plead()


## Solo lo pide una vez por visita: la segunda equis cierra sin más.
func plead() -> void:
	_pleaded = true
	var plea: Dictionary = _data["plea"]
	screen = StageWindow.new()
	level.add_child(screen)
	level.pause.begin_modal()
	screen.build_window()
	var portrait: GlitchFigure = GlitchFigure.new()
	portrait.position = PORTRAIT_AT
	portrait.scale = Vector2.ONE * PORTRAIT_SCALE
	screen.add_actor(portrait)
	screen.title.text = plea["title"]
	screen.speech.text = plea["text"][_rng.randi_range(0, (plea["text"] as Array).size() - 1)]
	screen.show_options([[plea["stay"], _stay], [plea["leave"], func() -> void: get_tree().quit()]])


func _stay() -> void:
	screen.queue_free()
	screen = null
	level.pause.end_modal()


func _now() -> float:
	return Time.get_unix_time_from_system()


func _spell(seconds: float) -> String:
	var hours: int = floori(seconds / 3600.0)
	if hours >= 48:
		return "%d días" % floori(hours / 24.0)
	if hours >= 2:
		return "%d horas" % hours
	return "%d minutos" % floori(seconds / 60.0)


func _pick(key: String) -> String:
	var lines: Array = _data[key]
	return str(lines[_rng.randi_range(0, lines.size() - 1)])
