class_name ZoneCritter
extends Node
## Bichito de chatarra (ADR 0083): si llevas demasiadas piezas de la misma raza, nace uno dulce
## con nombre propio. Te sigue, muta en un monstruo y se pelea con cualquiera hasta morir.

const DATA_PATH: String = "res://data/world/critter.json"
const STATE: String = "critter"
const NAMES: String = "critter_names"
const REST: String = "critter_rest"
const ID: String = "bichito"

## Valores provisionales, a ajustar al probar.
const SAME_RACE: int = 3
const CHECK_INTERVAL: float = 2.0
const GESTATION: float = 20.0
const SWEET_TIME: float = 90.0
const REST_TIME: float = 420.0
const SOUR_FROM: float = 0.6
const FOLLOW_GAP: float = 95.0
const TRAIL_STEP: float = 24.0
const FOLLOW_SPEED: float = 320.0
const SPEAK_MIN: float = 7.0
const SPEAK_MAX: float = 13.0
const HEALTH: float = 260.0
## Se consume solo: no hay forma de salvarlo.
const DECAY: float = 3.0
const ORDER_INTERVAL: float = 0.8
const REACH: float = 85.0
const STRIKE_MIN: float = 16.0
const STRIKE_MAX: float = 30.0
const HIT_BACK: float = 7.0
const PLAYER_RANGE: float = 210.0

## Las pruebas lo apagan para no depender de las piezas que se ponga el jugador.
static var auto_birth: bool = true

var level: ZoneBase
var manager: Node
var baby: CritterFigure
var monster: ScrapMonster

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _bubble: SpeechBubble
var _trail: Array[Vector2] = []
var _check_left: float = CHECK_INTERVAL
var _carried: float = 0.0
var _speak_left: float = 0.0
var _order_left: float = 0.0


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	if _state().is_empty():
		return
	if _state()["monster"]:
		level.show_notice(_fill("left"))
		_forget()
	else:
		_show_baby(level.player.global_position)


## Raza de la que llevas demasiadas piezas puestas, o vacío.
func crowded_race() -> String:
	var counts: Dictionary = {}
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = level.player.body.equipped(slot as ModularBody.Slot)
		var race: String = "" if piece == null else piece.race()
		if race.is_empty():
			continue
		counts[race] = int(counts.get(race, 0)) + 1
		if counts[race] >= SAME_RACE:
			return race
	return ""


func _physics_process(delta: float) -> void:
	if monster != null:
		_rampage(delta)
	elif baby != null:
		_grow(delta)
	else:
		_wait_for_birth(delta)


func _wait_for_birth(delta: float) -> void:
	manager.oddities[REST] = maxf(float(manager.oddities.get(REST, 0.0)) - delta, 0.0)
	_check_left -= delta
	if _check_left > 0.0:
		return
	_check_left = CHECK_INTERVAL
	var race: String = crowded_race()
	if race.is_empty() or not auto_birth or float(manager.oddities[REST]) > 0.0:
		_carried = 0.0
		return
	_carried += CHECK_INTERVAL
	if _carried >= GESTATION and level.zone_fame.is_calm():
		give_birth(race)


func give_birth(race: String) -> void:
	_carried = 0.0
	manager.oddities[STATE] = {"name": _new_name(), "race": race, "age": 0.0, "monster": false}
	manager.deeds.note(Deeds.CRITTER, level.zone_definition().id, race, _state()["name"])
	_show_baby(level.player.global_position + Vector2(40.0, 10.0))
	level.show_notice(_fill("born"))
	level.ai.say_custom(str(_data["ai_born"]))


## No se repite ninguno hasta que se gastan todos.
func _new_name() -> String:
	var used: Array = manager.oddities.get_or_add(NAMES, [])
	var free: Array = (_data["names"] as Array).filter(func(name: String) -> bool: return not used.has(name))
	if free.is_empty():
		used.clear()
		free = _data["names"]
	var chosen: String = free[_rng.randi_range(0, free.size() - 1)]
	used.append(chosen)
	return chosen


func _show_baby(at: Vector2) -> void:
	baby = CritterFigure.new()
	baby.color = SpeciesCatalog.color(_state()["race"])
	baby.position = at
	baby.scale = Vector2.ONE * CharacterScale.value
	level.actors.add_child(baby)
	_bubble = _add_bubble(baby, -90.0)
	_trail = [at]
	_speak_left = 2.0


func _grow(delta: float) -> void:
	var state: Dictionary = _state()
	state["age"] = float(state["age"]) + delta
	baby.sourness = clampf((float(state["age"]) / SWEET_TIME - SOUR_FROM) / (1.0 - SOUR_FROM), 0.0, 1.0)
	_follow(delta)
	_speak_left -= delta
	if _speak_left <= 0.0:
		_speak_left = _rng.randf_range(SPEAK_MIN, SPEAK_MAX)
		_say(_bubble, "sour" if baby.sourness > 0.0 else "sweet")
		level.gags.play(&"bichito", baby)
	if float(state["age"]) >= SWEET_TIME and level.zone_fame.is_calm():
		mutate()


## Pisa por donde has pasado tú, así que no necesita buscar camino.
func _follow(delta: float) -> void:
	var feet: Vector2 = level.player.global_position
	if _trail.is_empty() or _trail[-1].distance_to(feet) >= TRAIL_STEP:
		_trail.append(feet)
	baby.moving = baby.global_position.distance_to(feet) > FOLLOW_GAP
	var step: float = FOLLOW_SPEED * delta
	while baby.moving and step > 0.0 and not _trail.is_empty():
		var gap: float = baby.global_position.distance_to(_trail[0])
		baby.global_position = baby.global_position.move_toward(_trail[0], step)
		step -= gap
		if step >= 0.0:
			_trail.pop_front()


func mutate() -> void:
	var at: Vector2 = baby.global_position
	baby.queue_free()
	baby = null
	_state()["monster"] = true
	monster = ScrapMonster.new()
	monster.make(SpeciesCatalog.color(_state()["race"]), HEALTH)
	level.add_double(ID, monster, at)
	monster.set_passive(true)
	monster.fell.connect(_on_fell)
	_bubble = _add_bubble(monster, -105.0)
	_order_left = 0.0
	level.show_notice(_fill("mutate"))
	level.ai.say_custom(str(_data["ai_mutate"]))
	level.gags.play(&"mutacion", monster)


func _rampage(delta: float) -> void:
	monster.take_battle_hit(DECAY * delta)
	if monster == null:
		return
	_speak_left -= delta
	if _speak_left <= 0.0:
		_speak_left = _rng.randf_range(SPEAK_MIN, SPEAK_MAX) * 0.6
		_say(_bubble, "monster")
	_order_left -= delta
	if _order_left > 0.0 or monster.state == Guard.State.STUNNED:
		return
	_order_left = ORDER_INTERVAL
	var gap: float = monster.global_position.distance_to(level.player.global_position)
	var near: Array[String] = level.live_world.citizens_near(monster.global_position)
	var prey: Guard = null if near.is_empty() else level.live_world.citizens[near[0]]
	# Tú también eres «cualquiera»: si eres lo que tiene más cerca, va a por ti.
	var hunts_you: bool = gap <= PLAYER_RANGE and (prey == null or gap < prey.global_position.distance_to(monster.global_position))
	if monster.passive == hunts_you:
		monster.set_passive(not hunts_you)
	if hunts_you:
		monster.join_fight()
	elif prey != null:
		_bite(prey, near[0])


func _bite(prey: Guard, id: String) -> void:
	if prey.global_position.distance_to(monster.global_position) > REACH:
		monster.investigate(prey.global_position)
		return
	# La culpa no es tuya: nadie te acusa de lo que muerde él.
	level.live_world.battle_casualty = true
	prey.take_battle_hit(_rng.randf_range(STRIKE_MIN, STRIKE_MAX))
	level.live_world.battle_casualty = false
	if not prey.is_down():
		var lines: Array = _data["victims"]
		level.live_world.say_from(level.live_world.sim.npcs[id], lines[_rng.randi_range(0, lines.size() - 1)])
	var defenders: int = level.live_world.citizens_near(monster.global_position, REACH * 2.0).size()
	monster.take_battle_hit(HIT_BACK * maxf(float(defenders), 1.0))


func _on_fell(_who: Guard) -> void:
	var grave: Interactable = level.zone_pranks.add_prop("bichito_%d" % manager.deeds.count(Deeds.CRITTER), monster.global_position, PrankProp.Kind.GRAVE)
	var epitaph: String = str(_data["epitaph"]).format({"nombre": str(_state()["name"]).to_upper()})
	grave.custom_label = str(_state()["name"])
	grave.activated.connect(func(_item: Interactable) -> void: level.show_notice(epitaph))
	level.show_notice(_fill("dead"))
	_bubble.clear()
	monster = null
	_forget()


func _forget() -> void:
	manager.oddities.erase(STATE)
	manager.oddities[REST] = REST_TIME


func _add_bubble(owner_node: Node2D, height: float) -> SpeechBubble:
	var bubble: SpeechBubble = SpeechBubble.new()
	bubble.position = Vector2(0.0, height)
	bubble.visible = false
	owner_node.add_child(bubble)
	return bubble


func _say(bubble: SpeechBubble, key: String) -> void:
	var lines: Array = _data[key]
	bubble.say(lines[_rng.randi_range(0, lines.size() - 1)], Color.BLACK, 3.5)


func _fill(key: String) -> String:
	return str(_data[key]).format({"nombre": _state()["name"], "raza": SpeciesCatalog.plural(_state()["race"])})


func _state() -> Dictionary:
	return manager.oddities.get(STATE, {})
