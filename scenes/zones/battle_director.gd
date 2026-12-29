class_name BattleDirector
extends Node
## Batallas entre las dos razas rivales de una zona. Todos los valores son provisionales.

signal started
signal finished(winner: String)
## Alguien ha recibido un golpe; `fell` si lo ha tumbado.
signal struck(foe: Guard, fell: bool)

enum Phase { NONE, OFFER, RUNNING }

const DATA_PATH: String = "res://data/world/battles.json"
const MAX_PER_SIDE: int = 8
const MIN_PER_SIDE: int = 3
## Parte de cada raza que acude: con todos, una batalla vaciaba las zonas pequeñas.
const FIGHTING_SHARE: float = 0.5
## Los de casa están repartidos y llegan de uno en uno: hacen falta más para igualar.
const HOME_EXTRA: int = 2
const ORDER_INTERVAL: float = 0.5
const STRIKE_RANGE: float = 95.0
## Se arriman hasta aquí para pegarse; el golpe ya llega desde `STRIKE_RANGE`.
const CLOSE_RANGE: float = 52.0
const STRIKE_COOLDOWN: float = 1.6
const STRIKE_MIN: float = 10.0
const STRIKE_MAX: float = 20.0
const TIME_LIMIT: float = 150.0
const SHOUT_INTERVAL: float = 9.0
const SHOUT_RANGE: float = 600.0
const WITNESS_RANGE: float = 700.0
const WITNESS_STANDING: float = -10.0
const JOIN_STANDING: float = 8.0
const AGAINST_STANDING: float = -12.0
const RELATION_AFTER: float = -15.0
const NATURAL_CHECK: float = 30.0
const NATURAL_RELATION: float = -55.0
const NATURAL_CHANCE: float = 0.25
const NATURAL_COOLDOWN: float = 600.0

## Las pruebas lo apagan: la oferta espera al jugador y pausa el juego.
static var auto_start: bool = true

var level: ZoneBase
var phase: Phase = Phase.NONE
var joined: String = ""
## Los dos bandos de la zona, en el orden de sus datos.
var species: Array[String] = []
## Las razas rivales que viven aquí; vacío si no las hay.
var locals: Array[String] = []
var sides: Dictionary = {}
var fallen: Array[String] = []
var data: Dictionary = {}
var speed: float = 1.0

var _order_time: float = 0.0
var _clock: float = 0.0
var _shout_time: float = SHOUT_INTERVAL
var _natural_time: float = NATURAL_CHECK
var _since_last: float = NATURAL_COOLDOWN
var _strike_ready: Dictionary = {}
var _offer: BattleOffer
var _seat: BattleSeat


## La primera pareja de razas rivales de la lista; vacía si no hay ninguna.
static func rival_pair(zone_species: Array[String]) -> Array[String]:
	for side: String in zone_species:
		if SpeciesCatalog.has(side) and zone_species.has(SpeciesCatalog.rival(side)):
			return [side, SpeciesCatalog.rival(side)]
	return []


func _ready() -> void:
	refresh_locals()
	data = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	_offer = BattleOffer.new()
	_offer.chosen.connect(_on_offer_chosen)
	add_child(_offer)
	_seat = BattleSeat.new()
	_seat.director = self
	add_child(_seat)


## Quién vive aquí puede cambiar tras una guerra entre zonas.
func refresh_locals() -> void:
	locals = rival_pair(level.zone_definition().active_species())
	species = locals.duplicate()
	sides = _empty_sides()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func is_fighter(id: String) -> bool:
	if phase != Phase.RUNNING:
		return false
	for side: String in species:
		if (sides[side] as Array).has(id):
			return true
	return false


func seat() -> BattleSeat:
	return _seat


## Devuelve si la batalla ha podido empezar.
func begin() -> bool:
	if phase != Phase.NONE or locals.is_empty():
		return false
	species = locals.duplicate()
	var world: LiveWorld = level.live_world
	for side: String in species:
		sides[side] = []
		var alive: Array[NpcState] = world.sim.alive_of(side)
		var limit: int = clampi(ceili(alive.size() * FIGHTING_SHARE), MIN_PER_SIDE, MAX_PER_SIDE)
		for npc: NpcState in alive:
			if (sides[side] as Array).size() < limit and world.citizens.has(npc.id):
				(sides[side] as Array).append(npc.id)
		if (sides[side] as Array).size() < MIN_PER_SIDE:
			sides = _empty_sides()
			return false
	_open_offer()
	return true


## Los que llegan de otra zona contra la raza rival de esta (ADR 0064). Con `side` vacío se
## pregunta al jugador. Falso si aquí no queda nadie que plante cara.
func begin_war(race: String, party: Array, side: String) -> bool:
	if phase != Phase.NONE or party.is_empty():
		return false
	species = [race, _rival(race)]
	sides = {race: party, _rival(race): []}
	var home: Array = sides[_rival(race)]
	for npc: NpcState in level.live_world.sim.alive_of(_rival(race)):
		if home.size() < party.size() + HOME_EXTRA and level.live_world.citizens.has(npc.id):
			home.append(npc.id)
	if home.is_empty():
		refresh_locals()
		return false
	_open_offer()
	if not side.is_empty():
		_on_offer_chosen(species.find(side))
	return true


func _open_offer() -> void:
	phase = Phase.OFFER
	joined = ""
	fallen.clear()
	_strike_ready.clear()
	_clock = 0.0
	_since_last = 0.0


## Empieza ya con el jugador en ese bando, sin preguntar: lo ha decidido hablando.
func begin_joined(side: String) -> bool:
	var option: int = species.find(side)
	if option < 0 or not begin():
		return false
	_on_offer_chosen(option)
	return true


func choose(option: int) -> void:
	_on_offer_chosen(option)


func set_speed(value: float) -> void:
	speed = value
	Engine.time_scale = value


func close_view() -> void:
	_seat.close()
	set_speed(1.0)


func on_converted(entity_id: String) -> void:
	if not fallen.has(entity_id):
		return
	var world: LiveWorld = level.live_world
	var side: String = (world.sim.npcs[entity_id] as NpcState).species
	for npc: NpcState in world.sim.alive_of(side):
		if npc.pos.distance_to(level.player.global_position) <= WITNESS_RANGE:
			world.sim.change_standing(side, WITNESS_STANDING)
			world.say_from(npc, str(data["witness"][side]))
			return


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	_since_last += delta
	match phase:
		Phase.NONE:
			_check_natural(delta)
		Phase.OFFER:
			_offer.open(self)
		Phase.RUNNING:
			_run(delta)


func _check_natural(delta: float) -> void:
	_natural_time -= delta
	if not auto_start or _natural_time > 0.0:
		return
	_natural_time = NATURAL_CHECK
	var sim: WorldSim = level.live_world.sim
	if sim.species_relation <= NATURAL_RELATION and _since_last >= NATURAL_COOLDOWN and level.rng.randf() < NATURAL_CHANCE:
		begin()


func _on_offer_chosen(option: int) -> void:
	if phase != Phase.OFFER:
		return
	_offer.close()
	phase = Phase.RUNNING
	var world: LiveWorld = level.live_world
	if option < species.size():
		joined = species[option]
		var other: String = _rival(joined)
		world.sim.change_standing(joined, JOIN_STANDING)
		world.sim.change_standing(other, AGAINST_STANDING)
		for id: String in sides[other]:
			(world.citizens[id] as Guard).set_passive(false)
	elif option == species.size():
		_seat.open()
	started.emit()


func _run(delta: float) -> void:
	_clock += delta
	for id: String in _strike_ready.keys():
		_strike_ready[id] = maxf(float(_strike_ready[id]) - delta, 0.0)
	_order_time -= delta
	if _order_time <= 0.0:
		_order_time = ORDER_INTERVAL
		_give_orders()
	if not joined.is_empty():
		_shout(delta)
	var alive_a: int = alive_in(species[0]).size()
	var alive_b: int = alive_in(species[1]).size()
	if alive_a == 0 or alive_b == 0 or _clock >= TIME_LIMIT:
		_finish(alive_a, alive_b)


func alive_in(side: String) -> Array[Guard]:
	var result: Array[Guard] = []
	for id: String in sides[side]:
		var guard: Variant = level.live_world.citizens.get(id)
		if is_instance_valid(guard) and not (guard as Guard).is_down():
			result.append(guard as Guard)
	return result


func _give_orders() -> void:
	for side: String in species:
		var foes: Array[Guard] = alive_in(_rival(side))
		if foes.is_empty():
			return
		for id: String in sides[side]:
			var guard: Variant = level.live_world.citizens.get(id)
			if not is_instance_valid(guard) or (guard as Guard).is_down() or (guard as Guard).is_alert():
				continue
			_order(id, guard as Guard, foes)


func _order(id: String, guard: Guard, foes: Array[Guard]) -> void:
	var nearest: Guard = foes[0]
	for foe: Guard in foes:
		if guard.global_position.distance_squared_to(foe.global_position) < guard.global_position.distance_squared_to(nearest.global_position):
			nearest = foe
	var gap: float = guard.global_position.distance_to(nearest.global_position)
	if gap > CLOSE_RANGE:
		guard.investigate(nearest.global_position)
	else:
		guard.brawl(nearest.global_position)
	if gap <= STRIKE_RANGE and float(_strike_ready.get(id, 0.0)) <= 0.0:
		_strike_ready[id] = STRIKE_COOLDOWN
		_strike(nearest)


func _strike(foe: Guard) -> void:
	var was_alive: bool = not foe.is_down()
	level.live_world.battle_casualty = true
	foe.take_battle_hit(level.rng.randf_range(STRIKE_MIN, STRIKE_MAX))
	level.live_world.battle_casualty = false
	var fell: bool = was_alive and foe.is_down()
	if fell:
		fallen.append(level.id_of_guard(foe))
	struck.emit(foe, fell)


func _shout(delta: float) -> void:
	_shout_time -= delta
	if _shout_time > 0.0:
		return
	_shout_time = SHOUT_INTERVAL
	var feet: Vector2 = level.player.global_position
	var world: LiveWorld = level.live_world
	for guard: Guard in alive_in(joined):
		if guard.global_position.distance_to(feet) <= SHOUT_RANGE:
			var lines: Array = data["orders"][joined]
			var roles: Array = data["roles"]
			var text: String = str(lines[level.rng.randi_range(0, lines.size() - 1)]).format({
				"dir": _compass(level.battle_front() - feet), "rol": roles[level.rng.randi_range(0, roles.size() - 1)]
			})
			world.say_from(world.sim.npcs[level.id_of_guard(guard)], text)
			return


func _compass(to: Vector2) -> String:
	if absf(to.x) > absf(to.y):
		return "este" if to.x > 0.0 else "oeste"
	return "sur" if to.y > 0.0 else "norte"


func _finish(alive_a: int, alive_b: int) -> void:
	var winner: String = ""
	if alive_a != alive_b and (alive_a == 0 or alive_b == 0):
		winner = species[0] if alive_a > 0 else species[1]
	var world: LiveWorld = level.live_world
	if not joined.is_empty():
		for id: String in sides[_rival(joined)]:
			var guard: Variant = world.citizens.get(id)
			if is_instance_valid(guard) and not (guard as Guard).is_down():
				(guard as Guard).set_passive(true)
	world.sim.relations.change(species[0], species[1], RELATION_AFTER)
	var text: String = str(data["draw"]) if winner.is_empty() else str(data["won"]) % str(data["names"][winner])
	level.ai.say_custom(text)
	world.sim.events.report(world.sim, "batalla_faccion", _any_id(winner), "", level.battle_front())
	phase = Phase.NONE
	set_speed(1.0)
	_seat.finish(winner)
	finished.emit(winner)
	if level.fight.phase == FightDirector.Phase.CALM:
		level.autosave()


func _any_id(winner: String) -> String:
	var side: String = winner if not winner.is_empty() else species[0]
	return (sides[side] as Array)[0]


func _rival(side: String) -> String:
	return SpeciesCatalog.rival(side)


func _empty_sides() -> Dictionary:
	var empty: Dictionary = {}
	for side: String in species:
		empty[side] = []
	return empty
