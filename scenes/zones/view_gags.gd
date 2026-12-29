class_name ViewGags
extends Node
## Situaciones que se quedan con la cámara unos segundos y luego la devuelven (ADR 0086).
##
## Nunca cambian la vista elegida por el jugador, que recupera la suya pulsando V. En plena
## pelea, las que podrían estorbar detienen el juego mientras duran.

const DATA_PATH: String = "res://data/world/view_gags.json"
const STATE: String = "camera"

## Valores provisionales, a ajustar al probar.
const REST: float = 240.0
const NOSY_MIN: float = 200.0
const NOSY_MAX: float = 420.0
const NOSY_FIGHT_SECONDS: float = 2.2
## Una situación que espera su momento se olvida pasado este tiempo.
const PATIENCE: float = 20.0
const LONGEST: float = 40.0
const PHOTO_AT: float = 0.45

## Las pruebas lo apagan para que la vista no dependa del azar.
static var auto_play: bool = true

var level: ZoneBase
var current: StringName = &""

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _state: Dictionary = {}
var _spec: Dictionary = {}
var _age: float = 0.0
var _seconds: float = 0.0
var _froze: bool = false
var _is_hanging: bool = false
var _photo: PhotoFrame
var _wanted: StringName = &""
var _wanted_target: Node2D
var _wanted_left: float = 0.0
var _nosy_left: float = NOSY_MIN
var _body: ModularBody


func _init() -> void:
	name = "BromasDeCamara"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	_nosy_left = _rng.randf_range(NOSY_MIN, NOSY_MAX)
	if level.zone_manager != null:
		_state = level.zone_manager.oddities.get_or_add(STATE, {})
	_state.merge({"rest": 0.0, "again": {}})
	level.views.taken_back.connect(func() -> void: _finish(false))


func _exit_tree() -> void:
	OrbitCamera.shot = null
	if _froze and is_instance_valid(level.pause):
		level.pause.end_modal()


## Empieza la situación si se puede. `target` es quien da pie a ella.
func play(id: StringName, target: Node2D) -> bool:
	if not _can_play(id, target):
		return false
	_spec = _data["gags"][String(id)]
	current = id
	_age = 0.0
	_seconds = float(_spec["seconds"])
	_is_hanging = false
	_state["rest"] = REST
	_state["again"][String(id)] = float(_spec.get("again", 0.0))
	var third: bool = _spec["view"] == "3d"
	level.views.force(third)
	if third:
		OrbitCamera.shot = _shot(target)
	if _spec.get("freeze", false) or _is_nosy_fight():
		_froze = true
		level.pause.begin_modal()
	_say_opening(target)
	return true


## Otra cosa necesita la cámara: se corta sin despedirse.
func stop() -> void:
	_wanted = &""
	_finish(false)


## Como `play`, pero espera un poco si ahora no se puede (una conversación abierta, por ejemplo).
func want(id: StringName, target: Node2D) -> void:
	_wanted = id
	_wanted_target = target
	_wanted_left = PATIENCE


func _can_play(id: StringName, target: Node2D) -> bool:
	if not auto_play or not GameSettings.camera_gags or not current.is_empty() or not is_instance_valid(target):
		return false
	if float(_state["rest"]) > 0.0 or float((_state["again"] as Dictionary).get(String(id), 0.0)) > 0.0:
		return false
	if not level.visible or level.player.body.is_dead:
		return false
	if level.battles != null and level.battles.seat().is_open:
		return false
	var spec: Dictionary = _data["gags"][String(id)]
	if get_tree().paused and not spec.get("paused", false):
		return false
	if level.is_in_combat() and not spec.get("fights", false) and not (id == &"cotilla" and _is_ignored()):
		return false
	## Imponer la vista que ya se tiene no tiene gracia, salvo que traiga un plano propio.
	return GameSettings.third_person if spec["view"] == "2d" else not (spec.get("from", "") == "2d" and GameSettings.third_person)


func _shot(target: Node2D) -> CameraShot:
	match current:
		&"jefe":
			return GagShots.boss(target as Guard, level.player, _is_short(target))
		&"huida":
			return GagShots.left_behind(level.player, level.views.view.camera)
	return GagShots.make(current, level.player, target)


func _is_short(target: Node2D) -> bool:
	return target is Guard and (_data["short_races"] as Array).has((target as Guard).detector.faction)


func _is_ignored() -> bool:
	return level.ai.team.ignored > 0


func _is_nosy_fight() -> bool:
	return current == &"cotilla" and level.is_in_combat()


func _say_opening(target: Node2D) -> void:
	match current:
		&"cotilla":
			## Con el juego detenido las IAs no hablan: sale como aviso.
			if _froze:
				_seconds = NOSY_FIGHT_SECONDS
				_notice("fight_lines")
			else:
				_gossip("lines")
		&"jefe":
			_notice("short_lines" if _is_short(target) else "lines")
		_:
			_notice("lines")


func _process(delta: float) -> void:
	if not current.is_empty():
		_go_on(delta)
	elif not get_tree().paused:
		_wait(delta)


func _wait(delta: float) -> void:
	_watch_body()
	_state["rest"] = maxf(float(_state["rest"]) - delta, 0.0)
	var again: Dictionary = _state["again"]
	for id: Variant in again:
		again[id] = maxf(float(again[id]) - delta, 0.0)
	if not _wanted.is_empty():
		_wanted_left -= delta
		if _wanted_left <= 0.0 or play(_wanted, _wanted_target):
			_wanted = &""
		return
	_watch_trial()
	_nosy_left -= delta
	if _nosy_left <= 0.0 and not level.ai.team.speakers().is_empty():
		_nosy_left = _rng.randf_range(NOSY_MIN, NOSY_MAX)
		play(&"cotilla", level.player)


## Al cargar una partida o empezar de cero el cuerpo es otro.
func _watch_body() -> void:
	if _body == level.player.body:
		return
	_body = level.player.body
	_body.piece_destroyed.connect(_on_piece_destroyed)


## El tribunal mira desde arriba en cuanto se acerca el alguacil.
func _watch_trial() -> void:
	if level.zone_fame != null and not level.zone_fame.bailiff.is_empty():
		play(&"juicio", level.player)


func _go_on(delta: float) -> void:
	var fight: bool = level.is_in_combat() and not _froze and not _spec.get("fights", false)
	if fight or level.player.body.is_dead:
		_finish(false)
		return
	if get_tree().paused and not _froze:
		return
	_age += delta
	if current == &"foto" and _photo == null and _age >= PHOTO_AT:
		_photo = PhotoFrame.new()
		add_child(_photo)
		_photo.setup(_pick("headlines"), level.views.view.camera.covered_left())
	var lost: bool = OrbitCamera.shot != null and not OrbitCamera.shot.is_valid()
	if lost or _age >= LONGEST:
		_finish(false)
	elif _age >= _seconds and not _must_stay():
		_end_stage()


func _must_stay() -> bool:
	match current:
		&"cabeza":
			return level.player.body.equipped(ModularBody.Slot.HEAD) == null
		&"juicio":
			return not level.zone_fame.bailiff.is_empty() or level.zone_fame.screen != null
	return false


## La huelga tiene dos partes: primero se cae la cámara y después la cuelgan del techo.
func _end_stage() -> void:
	if not _spec.has("then") or _is_hanging or not GameSettings.third_person:
		_finish(true)
		return
	_is_hanging = true
	_seconds += float(_spec["then"])
	OrbitCamera.shot = null
	level.views.force(false)
	_notice("then_lines")


func _finish(says_goodbye: bool) -> void:
	if current.is_empty():
		return
	if says_goodbye and not _froze:
		if current == &"cotilla":
			_gossip("after")
		else:
			_notice("after")
	current = &""
	if _photo != null:
		_photo.queue_free()
		_photo = null
	level.views.let_go()
	if _froze:
		_froze = false
		level.pause.end_modal()


## El peor momento posible: acabas de perder un trozo.
func _on_piece_destroyed(slot: ModularBody.Slot) -> void:
	if slot == ModularBody.Slot.HEAD and play(&"cabeza", level.player):
		return
	if level.is_in_combat() and level.zone_press != null:
		play(&"foto", level.player)


func _gossip(key: String) -> void:
	var speakers: Array = level.ai.team.speakers()
	if not speakers.is_empty():
		level.ai.say_as(speakers[_rng.randi_range(0, speakers.size() - 1)], _pick(key))


func _notice(key: String) -> void:
	if _spec.has(key):
		level.show_notice(_pick(key))


func _pick(key: String) -> String:
	var lines: Array = _spec[key]
	return str(lines[_rng.randi_range(0, lines.size() - 1)])
