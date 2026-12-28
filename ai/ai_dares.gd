class_name AiDares
extends Node
## Retos que proponen las IAs sobre la marcha (ADR 0068).
##
## Una IA activa propone uno de `data/ai/dares.json`; se acepta o se rechaza con una tecla.
## Ganar da un premio y perder solo burlas. Un reto a medias se olvida al salir de la zona.

signal offered(id: String)
signal ended(id: String, won: bool)

enum Phase { WAITING, OFFERED, RUNNING }

const DATA_PATH: String = "res://data/ai/dares.json"
const KIND_UNSEEN: String = "unseen"
const KIND_CROUCHED: String = "crouched"
const KIND_AWAY: String = "away"
const KIND_STILL: String = "still"
const KIND_TALK: String = "talk"
const KIND_CONVERT: String = "convert"
const KIND_ANSWERS: String = "answers"
const KIND_FIGHT_WHOLE: String = "fight_whole"
const KIND_FIGHT_NO_HIT: String = "fight_no_hit"
const PRIZE_PIECE: String = "pieza"

## Valores provisionales, a ajustar al probar. En segundos.
const FIRST_WAIT: float = 60.0
const WAIT_MIN: float = 110.0
const WAIT_MAX: float = 190.0
const RETRY_WAIT: float = 5.0
const OFFER_TIME: float = 20.0
## Margen para dejar de moverse al aceptar el reto de estarse quieto.
const STILL_GRACE: float = 2.0
const REPAIR: float = 40.0
const RESULT_TIME: float = 6.0

## Las pruebas lo apagan para que ningún reto se cruce con lo que miran.
static var auto_offer: bool = true

var level: ZoneBase
var phase: Phase = Phase.WAITING
var dare_id: String = ""
var speaker: String = ""
var progress: float = 0.0
var time_left: float = 0.0
## Lo último que ha pasado, para enseñarlo un momento en la tarjeta.
var result_text: String = ""
var result_left: float = 0.0

var _dares: Dictionary = {}
var _voices: Dictionary = {}
var _wait: float = FIRST_WAIT
var _last: String = ""
var _origin: Vector2 = Vector2.ZERO
var _last_feet: Vector2 = Vector2.ZERO
var _elapsed: float = 0.0
var _talked: Dictionary = {}
var _hits: int = 0
var _pieces_lost: int = 0
## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	var data: Dictionary = DataFile.load_dictionary(DATA_PATH)
	_dares = data["dares"]
	_voices = data["voices"]
	_rng.randomize()
	level.conversion.converted.connect(_on_converted)
	level.conversion.answered.connect(_on_answered)
	level.fight.fight_ended.connect(_on_fight_ended)
	level.combat.struck.connect(_on_struck)
	if level.live_world != null:
		level.live_world.dialogue.opened.connect(_on_talked)


func dare() -> Dictionary:
	return _dares.get(dare_id, {})


func goal() -> float:
	return float(dare()["amount"])


func speaker_name() -> String:
	return str(level.ai.team.ais[speaker]["name"])


func _physics_process(delta: float) -> void:
	result_left = maxf(result_left - delta, 0.0)
	match phase:
		Phase.WAITING:
			_wait -= delta
			if _wait <= 0.0 and auto_offer:
				_wait = RETRY_WAIT
				offer_random()
		Phase.OFFERED:
			time_left -= delta
			if time_left <= 0.0:
				decline()
		Phase.RUNNING:
			_track(delta)


func _unhandled_input(event: InputEvent) -> void:
	if phase == Phase.WAITING or event.is_echo():
		return
	if event.is_action_pressed(&"dare_accept") and phase == Phase.OFFERED:
		get_viewport().set_input_as_handled()
		accept()
	elif event.is_action_pressed(&"dare_decline"):
		get_viewport().set_input_as_handled()
		if phase == Phase.OFFERED:
			decline()
		else:
			finish(false)


## Solo se propone con calma: sin pelea, sin batalla y con alguna IA que pueda hablar.
func can_offer() -> bool:
	if phase != Phase.WAITING or level.player.body.is_dead:
		return false
	if level.fight.phase != FightDirector.Phase.CALM:
		return false
	if level.battles != null and level.battles.phase != BattleDirector.Phase.NONE:
		return false
	return not level.ai.team.speakers().is_empty()


func offer_random() -> bool:
	var options: Array = _dares.keys().filter(func(id: String) -> bool: return id != _last)
	return offer(options[_rng.randi_range(0, options.size() - 1)])


func offer(id: String) -> bool:
	if not can_offer():
		return false
	var speakers: Array = level.ai.team.speakers()
	speaker = speakers[_rng.randi_range(0, speakers.size() - 1)]
	dare_id = id
	_last = id
	phase = Phase.OFFERED
	time_left = OFFER_TIME
	result_left = 0.0
	level.ai.say_as(speaker, "%s %s" % [_voices[speaker]["offer"], dare()["text"]])
	offered.emit(id)
	return true


func accept() -> void:
	if phase != Phase.OFFERED:
		return
	phase = Phase.RUNNING
	progress = 0.0
	time_left = float(dare()["time"])
	_elapsed = 0.0
	_origin = level.player.global_position
	_last_feet = _origin
	_talked.clear()
	_hits = 0
	_pieces_lost = 0
	# El cuerpo se sustituye al cargar la partida: se escucha el que haya ahora.
	if not level.player.body.piece_destroyed.is_connected(_on_piece_lost):
		level.player.body.piece_destroyed.connect(_on_piece_lost)


## Rechazar no cuesta nada, aparte de oír lo que opinan.
func decline() -> void:
	if phase != Phase.OFFERED:
		return
	level.ai.say_as(speaker, str(_voices[speaker]["pass"]))
	_rest()


func finish(won: bool) -> void:
	if phase != Phase.RUNNING:
		return
	var id: String = dare_id
	var prize: String = _give_prize() if won else ""
	level.ai.team.count_dare(won)
	level.ai.say_as(speaker, str(_voices[speaker]["win" if won else "lose"]))
	result_text = "Reto superado. %s" % prize if won else "Reto perdido."
	result_left = RESULT_TIME
	if won:
		level.player.set_action("celebrar")
	_rest()
	ended.emit(id, won)


func _rest() -> void:
	phase = Phase.WAITING
	dare_id = ""
	_wait = _rng.randf_range(WAIT_MIN, WAIT_MAX)


func _track(delta: float) -> void:
	time_left -= delta
	_elapsed += delta
	var feet: Vector2 = level.player.global_position
	var moved: float = feet.distance_to(_last_feet)
	_last_feet = feet
	match str(dare()["kind"]):
		KIND_UNSEEN:
			if level.guards().any(func(enemy: Guard) -> bool: return enemy.is_alert()):
				finish(false)
				return
			_advance(moved)
		KIND_CROUCHED:
			if level.player.is_crouching:
				_advance(moved)
		KIND_AWAY:
			progress = 0.0
			_advance(feet.distance_to(_origin))
		KIND_STILL:
			if _elapsed > STILL_GRACE:
				if moved > 0.5:
					finish(false)
					return
				_advance(delta)
	if phase == Phase.RUNNING and time_left <= 0.0:
		finish(false)


func _advance(amount: float) -> void:
	progress += amount
	if progress >= goal():
		finish(true)


func _is_running(kind: String) -> bool:
	return phase == Phase.RUNNING and dare()["kind"] == kind


func _on_talked(npc_id: String) -> void:
	if _is_running(KIND_TALK) and not _talked.has(npc_id):
		_talked[npc_id] = true
		_advance(1.0)


func _on_converted(_entity_id: String) -> void:
	if _is_running(KIND_CONVERT):
		_advance(1.0)


func _on_answered(correct: bool) -> void:
	if not _is_running(KIND_ANSWERS):
		return
	if correct:
		_advance(1.0)
	else:
		progress = 0.0


func _on_struck() -> void:
	_hits += 1
	if _is_running(KIND_FIGHT_NO_HIT):
		finish(false)


func _on_piece_lost(_slot: ModularBody.Slot) -> void:
	_pieces_lost += 1
	if _is_running(KIND_FIGHT_WHOLE):
		finish(false)


## Salir ileso solo cuenta si se ha peleado de verdad.
func _on_fight_ended() -> void:
	if _is_running(KIND_FIGHT_NO_HIT) or (_is_running(KIND_FIGHT_WHOLE) and _hits > 0):
		_advance(1.0)


## Devuelve lo que se ha ganado, en texto. Sin sitio para otra pieza, se arregla una.
func _give_prize() -> String:
	if dare()["prize"] == PRIZE_PIECE:
		var races: Array[String] = level.zone_definition().active_species()
		var piece: BodyPiece = level.reward_battle_piece(races[_rng.randi_range(0, races.size() - 1)])
		if piece != null:
			return "Te llevas una pieza: %s." % piece.label
	return "Te arreglan la pieza más gastada." if _repair_worst() else "El premio es la gloria."


func _repair_worst() -> bool:
	var body: ModularBody = level.player.body
	var worst: BodyPiece = null
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = body.equipped(slot as ModularBody.Slot)
		if piece != null and (worst == null or piece.durability < worst.durability):
			worst = piece
	if worst == null or worst.durability >= BodyPiece.MAX_DURABILITY:
		return false
	worst.durability = minf(worst.durability + REPAIR, BodyPiece.MAX_DURABILITY)
	body.changed.emit()
	return true
