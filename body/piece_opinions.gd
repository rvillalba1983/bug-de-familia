class_name PieceOpinions
extends Node
## Piezas con opinión: las que vienen de alguien conservan sus manías (ADR 0069).
##
## - `leal`: un brazo se niega a pegar a los de su raza.
## - `cobarde`: unas piernas a veces huyen solas al empezar una pelea.
## - `chivata`: una cabeza avisa a gritos de que están a punto de verte.

const DATA_PATH: String = "res://data/conversion/opinions.json"
const LOYAL: String = "leal"
const COWARD: String = "cobarde"
const SNITCH: String = "chivata"
const KIND_NAMES: Array[String] = ["head", "arm", "leg"]

## Valores provisionales, a ajustar al probar.
const CHANCE: float = 0.4
const FLEE_CHANCE: float = 0.5
const FLEE_DISTANCE: float = 420.0
const FLEE_TIME: float = 1.4
const SNITCH_METER: float = 0.35
const SNITCH_WAIT: float = 10.0
const SNITCH_NOISE: float = 200.0
const REFUSE_NOTICE_WAIT: float = 3.0
const CHECK_INTERVAL: float = 0.2
const ARMS: Array[ModularBody.Slot] = [
	ModularBody.Slot.ARM_MAIN_LEFT, ModularBody.Slot.ARM_MAIN_RIGHT,
	ModularBody.Slot.ARM_EXTRA_LEFT, ModularBody.Slot.ARM_EXTRA_RIGHT,
]

var level: ZoneBase
## Azar propio, para no alterar la semilla de la partida.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _data: Dictionary = {}
var _was_fighting: bool = false
var _flee_left: float = 0.0
var _snitch_left: float = 0.0
var _refuse_left: float = 0.0
var _check_left: float = 0.0


func _ready() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	rng.randomize()
	level.combat.refuses = refuses
	level.conversion.opinion_giver = maybe_give


## Una pieza recién hecha puede heredar las manías de quien fue. `race` vacío: era un objeto.
func maybe_give(piece: BodyPiece, race: String) -> void:
	if not race.is_empty() and rng.randf() < CHANCE:
		give(piece, race)


func give(piece: BodyPiece, race: String) -> void:
	for id: String in _data:
		if _data[id]["kind"] != KIND_NAMES[piece.kind]:
			continue
		piece.opinion = id
		piece.origin = race
		var effects: Dictionary = _data[id]["effects"]
		for key: String in effects:
			var name_key: String = key.format({"id": race})
			piece.effects[name_key] = float(piece.effects.get(name_key, 1.0)) * float(effects[key])
		var text: String = str(_data[id]["desc"]).format({"raza": SpeciesCatalog.plural(race)})
		piece.description = ("%s %s" % [piece.description, text]).strip_edges()
		return


## Pega uno de los brazos puestos, al azar; si es leal a la raza del enemigo, se niega.
func refuses(enemy: Guard) -> bool:
	var body: ModularBody = level.player.body
	var arms: Array = ARMS.map(body.equipped).filter(func(arm: BodyPiece) -> bool: return arm != null)
	var loyal: Array = arms.filter(func(arm: BodyPiece) -> bool:
		return arm.opinion == LOYAL and arm.origin == enemy.detector.faction
	)
	if loyal.is_empty() or rng.randf() >= float(loyal.size()) / float(arms.size()):
		return false
	if _refuse_left <= 0.0:
		_refuse_left = REFUSE_NOTICE_WAIT
		_speak(LOYAL)
	return true


func _physics_process(delta: float) -> void:
	_refuse_left = maxf(_refuse_left - delta, 0.0)
	_snitch_left = maxf(_snitch_left - delta, 0.0)
	if _flee_left > 0.0:
		_flee_left -= delta
		if _flee_left <= 0.0 and not level.player.body.is_dead:
			level.player.controls_locked = false
	var fighting: bool = level.fight.phase == FightDirector.Phase.FIGHTING
	if fighting and not _was_fighting and _wears(COWARD) and rng.randf() < FLEE_CHANCE:
		flee()
	_was_fighting = fighting
	_check_left -= delta
	if _check_left <= 0.0:
		_check_left = CHECK_INTERVAL
		if _snitch_left <= 0.0 and _wears(SNITCH):
			_watch()


## Las piernas echan a correr solas; al poco devuelven los mandos.
func flee() -> void:
	var player: Player = level.player
	var away: Vector2 = Vector2.ZERO
	for enemy: Guard in level.guards():
		if enemy.is_alert():
			away += enemy.global_position.direction_to(player.global_position)
	if away.is_zero_approx():
		away = -player.facing
	var goal: Vector2 = player.global_position + away.normalized() * FLEE_DISTANCE
	level.combat.disengage()
	player.controls_locked = true
	_flee_left = FLEE_TIME
	player.set_path(level.nav.find_path(player.global_position, goal.clamp(level.floor_rect().position, level.floor_rect().end)))
	_speak(COWARD)
	if level.gags != null:
		level.gags.play(&"huida", player)


func _exit_tree() -> void:
	if _flee_left > 0.0 and is_instance_valid(level.player):
		level.player.controls_locked = false


func _watch() -> void:
	for enemy: Guard in level.guards():
		if not enemy.passive and not enemy.is_down() and not enemy.is_alert() and enemy.detector.meter >= SNITCH_METER:
			_snitch_left = SNITCH_WAIT
			_speak(SNITCH)
			level.noise_bus.emit_noise(level.player.global_position, SNITCH_NOISE)
			return


func _wears(opinion: String) -> bool:
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = level.player.body.equipped(slot as ModularBody.Slot)
		if piece != null and piece.opinion == opinion:
			return true
	return false


func _speak(opinion: String) -> void:
	var lines: Array = _data[opinion]["lines"]
	level.show_notice(str(lines[rng.randi_range(0, lines.size() - 1)]))
