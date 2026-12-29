class_name ZoneBrawl
extends Node
## Pelea física con una IA (ADR 0103). Las de mal genio, al colmo de los enfados, se salen de tu
## cabeza y te pegan. Tumbarla es perderla para siempre; aguantar o apartarse, reconciliarse.

const DATA_PATH: String = "res://data/ai/brawls.json"
const STATE: String = "ai_brawl"
const ID: String = "ia_peleona"

## Valores provisionales, a ajustar al probar.
const WAIT: float = 4.0
const TANTRUM: float = 35.0
const HEALTH: float = 160.0
const HURT: float = 0.35
const SPAWN_GAP: float = 150.0
const SPEAK_EVERY: float = 6.0

var level: ZoneBase
var manager: Node
var fighter: AiBrawler

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _bubble: SpeechBubble
var _wait: float = WAIT
var _left: float = 0.0
var _speak_left: float = 0.0


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	level.ai.brawl = challenge


## La IA que está esperando para pegarte, o vacío.
func angry() -> String:
	return str(manager.oddities.get(STATE, ""))


## Las tranquilas no pegan: se van y ya está. Tampoco pelean dos a la vez.
func challenge(id: String) -> bool:
	if not _data["fighters"].has(id) or not angry().is_empty():
		return false
	manager.oddities[STATE] = id
	level.ai.team.muted[id] = WAIT + TANTRUM
	_wait = WAIT
	return true


func _physics_process(delta: float) -> void:
	if angry().is_empty():
		return
	if fighter == null:
		_wait -= delta
		if _wait <= 0.0 and _is_calm():
			start()
		return
	if fighter.is_down():
		return
	_left -= delta
	_speak_left -= delta
	if _speak_left <= 0.0:
		_say(_pick("fight"))
	# Si te pierde de vista, vuelve a buscarte hasta que se le pase.
	if _left <= 0.0:
		make_up()
	elif not fighter.is_alert() and fighter.state != Guard.State.STUNNED:
		fighter.join_fight()


func start() -> void:
	var id: String = angry()
	var info: Dictionary = level.ai.team.ais[id]
	fighter = AiBrawler.new()
	fighter.make(id, Color(str(info["color"])), HEALTH, HURT)
	level.add_double(ID, fighter, _beside_player())
	fighter.fell.connect(_on_fell)
	_bubble = SpeechBubble.new()
	_bubble.position = Vector2(0.0, -140.0)
	_bubble.visible = false
	fighter.add_child(_bubble)
	level.ai.team.muted[id] = TANTRUM * 2.0
	_left = TANTRUM
	level.show_notice(_data["notices"]["start"] % info["name"])
	_say(_data["fighters"][id])
	fighter.join_fight()


## Se ha desahogado: vuelve a tu cabeza, aunque a un enfado de la siguiente.
func make_up() -> void:
	var id: String = angry()
	level.ai.team.forgive(id)
	manager.oddities.erase(STATE)
	level.show_notice(_data["notices"]["calm"] % level.ai.team.ais[id]["name"])
	level.ai.say_as(id, _pick("calm"))
	level.remove_entity(ID)
	fighter = null


func _on_fell(_who: Guard) -> void:
	var id: String = angry()
	manager.oddities.erase(STATE)
	_bubble.say(_pick("beaten"), fighter.color, 4.0)
	level.show_notice(_data["notices"]["beaten"] % level.ai.team.ais[id]["name"])
	level.ai.team.lose(id, level.rng)
	level.ai.ai_lost_forever.emit()
	fighter = null


func _is_calm() -> bool:
	return not level.is_in_combat() and level.investigation.current_node.is_empty() and not level.player.body.is_dead \
		and (level.battles == null or level.battles.phase == BattleDirector.Phase.NONE)


func _beside_player() -> Vector2:
	var feet: Vector2 = level.player.global_position
	for step: int in range(8):
		var spot: Vector2 = feet + Vector2.from_angle(TAU * step / 8.0) * SPAWN_GAP
		if level.nav.is_walkable(spot):
			return spot
	return feet


func _pick(key: String) -> String:
	var lines: Array = _data[key]
	return lines[_rng.randi_range(0, lines.size() - 1)]


func _say(text: String) -> void:
	_speak_left = SPEAK_EVERY
	_bubble.say(text, fighter.color, 3.5)
