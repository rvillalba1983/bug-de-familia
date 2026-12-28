class_name PieceCombos
extends Node
## Combinaciones ocultas de piezas puestas (ADR 0072).
##
## Cada condición la cumple una pieza distinta. El poder dura mientras se lleven puestas; lo
## descubierto se guarda con el cuerpo. Las IAs sueltan pistas de las que faltan.

signal discovered(id: String)

const DATA_PATH: String = "res://data/conversion/combos.json"
const KIND_NAMES: Array[String] = ["head", "arm", "leg"]
const CHECK_INTERVAL: float = 0.25
## Valores provisionales, a ajustar al probar. En segundos.
const FIRST_HINT: float = 90.0
const HINT_MIN: float = 200.0
const HINT_MAX: float = 320.0
const RETRY_WAIT: float = 5.0

static var auto_hint: bool = true

static var _data: Dictionary = {}

var level: ZoneBase

var _worn: Array = []
var _check_left: float = 0.0
var _hint_left: float = FIRST_HINT
## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func all() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dictionary(DATA_PATH)
	return _data


func _ready() -> void:
	_rng.randomize()
	refresh()


func _physics_process(delta: float) -> void:
	_check_left -= delta
	if _check_left <= 0.0:
		_check_left = CHECK_INTERVAL
		refresh()
	_hint_left -= delta
	if _hint_left <= 0.0:
		var said: bool = auto_hint and give_hint()
		_hint_left = _rng.randf_range(HINT_MIN, HINT_MAX) if said else RETRY_WAIT


## Recalcula los combos solo si han cambiado las piezas puestas.
func refresh() -> void:
	var body: ModularBody = level.player.body
	var worn: Array = ModularBody.Slot.values().map(body.equipped).filter(
		func(piece: BodyPiece) -> bool: return piece != null
	)
	if worn == _worn:
		return
	_worn = worn
	var active: Array[String] = []
	for id: String in all():
		if matches(all()[id], worn):
			active.append(id)
	if active == body.combos:
		return
	body.set_combos(active, _effects(active), _actions(active))
	for id: String in active:
		if not body.combos_found.has(id):
			_discover(id)


func matches(combo: Dictionary, worn: Array) -> bool:
	if combo.has("soft"):
		var soft: Array = worn.filter(func(piece: BodyPiece) -> bool: return not piece.metallic)
		return soft.size() >= int(combo["soft"])
	return _assign(combo["needs"], 0, worn, [])


## Una pista de un combo sin descubrir; antes, de los que ya tienen alguna pieza a mano.
func give_hint() -> bool:
	var body: ModularBody = level.player.body
	var speakers: Array = level.ai.team.speakers()
	if speakers.is_empty() or body.is_dead or body.context != ModularBody.Context.FREE:
		return false
	var missing: Array = all().keys().filter(func(id: String) -> bool: return not body.combos_hinted.has(id) \
		and not body.combos_found.has(id))
	if missing.is_empty():
		return false
	var owned: Array = _worn.duplicate()
	for slot: int in ModularBody.Slot.values():
		owned.append_array(body.spares(slot as ModularBody.Slot))
	var close: Array = missing.filter(func(id: String) -> bool: return _is_close(all()[id], owned))
	var options: Array = missing if close.is_empty() else close
	var id: String = options[_rng.randi_range(0, options.size() - 1)]
	body.combos_hinted.append(id)
	level.ai.say_as(speakers[_rng.randi_range(0, speakers.size() - 1)], all()[id]["hint"])
	return true


func _is_close(combo: Dictionary, owned: Array) -> bool:
	return combo["needs"].any(func(need: Dictionary) -> bool: return owned.any(_fits.bind(need)))


func _discover(id: String) -> void:
	var combo: Dictionary = all()[id]
	level.player.body.combos_found.append(id)
	level.show_notice(tr("COMBO_FOUND") % [combo["name"], combo["desc"]])
	var speakers: Array = level.ai.team.speakers()
	if not speakers.is_empty():
		level.ai.say_as(speakers[_rng.randi_range(0, speakers.size() - 1)], combo["cheer"])
	discovered.emit(id)


## Reparte las condiciones entre piezas distintas, probando todas las opciones.
func _assign(needs: Array, index: int, worn: Array, used: Array) -> bool:
	if index >= needs.size():
		return true
	for piece: BodyPiece in worn:
		if not used.has(piece) and _fits(piece, needs[index]):
			if _assign(needs, index + 1, worn, used + [piece]):
				return true
	return false


func _fits(piece: BodyPiece, need: Dictionary) -> bool:
	if need.has("kind") and KIND_NAMES[piece.kind] != need["kind"]:
		return false
	if need.has("opinion") and piece.opinion != need["opinion"]:
		return false
	if need.has("rare") and piece.rare.is_empty():
		return false
	if need.has("boss") and not RarePieces.is_boss(piece.rare):
		return false
	if need.has("objective"):
		var ids: Array = level.catalog.objectives[need["objective"]]["actions"]
		return ids.any(piece.has_action)
	return true


func _effects(active: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	for id: String in active:
		var effects: Dictionary = all()[id].get("effects", {})
		for key: String in effects:
			if ModularBody.ADDED_EFFECTS.has(key):
				result[key] = float(result.get(key, 0.0)) + float(effects[key])
			else:
				result[key] = float(result.get(key, 1.0)) * float(effects[key])
	return result


func _actions(active: Array[String]) -> Array:
	var result: Array = []
	for id: String in active:
		if all()[id].has("action"):
			var action: String = all()[id]["action"]
			result.append({"id": action, "name": level.catalog.actions[action]["name"]})
	return result
