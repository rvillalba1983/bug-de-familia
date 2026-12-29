class_name ZonePhenomena
extends Node
## Sucesos extraordinarios (ADR 0105): de vez en cuando se estropea la gravedad, el tiempo, el
## espacio o la luz de la zona. Siempre hay una causa escondida: encontrarla lo arregla y une a
## las razas; si nadie la encuentra, se pasa solo y se echan la culpa.

const DATA_PATH: String = "res://data/world/phenomena.json"
const SEEN: String = "phenomena_seen"
const EVENT: String = "fenomeno"

## Valores provisionales, a ajustar al probar.
const FIRST_MIN: float = 150.0
const FIRST_MAX: float = 270.0
const REST_MIN: float = 420.0
const REST_MAX: float = 720.0
const LENGTH: float = 80.0
const RETRY: float = 10.0
const LINE_EVERY: float = 4.0
const LINE_RANGE: float = 700.0
const JOLT_EVERY: float = 8.0
const HISTORY_STEP: float = 1.0
const HISTORY: int = 7
const SWAP_RANGE: float = 1000.0
const ORIGIN_NEAR: float = 450.0
const ORIGIN_FAR: float = 1300.0
const ORIGIN_TRIES: int = 60
const FIXED_RELATION: float = 12.0
const BLAME_RELATION: float = -12.0
const FIXED_STANDING: float = 4.0

## Las pruebas lo apagan para que el mundo no se estropee a mitad de otra cosa.
static var auto_start: bool = true

var level: ZoneBase
var manager: Node
## El fenómeno en marcha; vacío si todo es normal.
var current: Dictionary = {}
var origin: Interactable

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _wait: float = 0.0
var _left: float = 0.0
var _line_left: float = 0.0
var _jolt_left: float = 0.0
var _history_left: float = 0.0
var _time: float = 0.0
## Lo que tenía cada uno antes: guardia -> {hearing, view}.
var _before: Dictionary = {}
var _trail: Dictionary = {}
var _rain: RainView


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	_wait = _rng.randf_range(FIRST_MIN, FIRST_MAX)


func is_running() -> bool:
	return not current.is_empty()


func _physics_process(delta: float) -> void:
	if is_running():
		_run(delta)
		return
	if not auto_start:
		return
	_wait -= delta
	if _wait <= 0.0 and not (_is_calm() and start(_next_id())):
		_wait = RETRY


func start(id: String) -> bool:
	var spot: Vector2 = _find_spot()
	if is_running() or spot == Vector2.INF:
		return false
	for entry: Dictionary in _data["phenomena"]:
		if entry["id"] == id:
			current = entry
	if current.is_empty():
		return false
	var seen: Array = manager.oddities.get_or_add(SEEN, [])
	seen.append(id)
	_left = LENGTH
	_line_left = 1.5
	_jolt_left = JOLT_EVERY
	_time = 0.0
	_place_origin(spot)
	level.player.odd_speed = float(current["effect"].get("player_speed", 1.0))
	if current["effect"].has("rain"):
		_start_rain()
	level.show_notice(current["start"])
	level.ai.say_custom(current["name"] + ".")
	_tell_the_world()
	return true


## Has dado con la causa: se acaba y las razas lo celebran juntas.
func fix() -> void:
	if not is_running():
		return
	level.show_notice(current["cause"])
	var sim: WorldSim = level.live_world.sim
	for race: String in sim.active_species:
		sim.change_standing(race, FIXED_STANDING)
	_settle(FIXED_RELATION, str(_data["thanks"]))


## Nadie ha dado con la causa: alguien tendrá la culpa.
func expire() -> void:
	level.show_notice(str(_data["ending"]))
	_settle(BLAME_RELATION, str(current["blame"]))


func _settle(relation: float, text: String) -> void:
	var races: Array[String] = level.live_world.sim.active_species.duplicate()
	if races.size() > 1:
		var one: String = races.pop_at(_rng.randi_range(0, races.size() - 1))
		var two: String = races[_rng.randi_range(0, races.size() - 1)]
		level.live_world.sim.relations.change(one, two, relation)
		level.ai.say_custom(text.format({"a": SpeciesCatalog.plural(one), "b": SpeciesCatalog.plural(two)}))
	_stop()


func _stop() -> void:
	for enemy: Variant in _before:
		if is_instance_valid(enemy):
			_restore(enemy as Guard)
	_before.clear()
	_trail.clear()
	level.player.odd_speed = 1.0
	if _rain != null:
		_rain.queue_free()
		_rain = null
	if is_instance_valid(origin):
		origin.queue_free()
	origin = null
	current = {}
	_wait = _rng.randf_range(REST_MIN, REST_MAX)


func _run(delta: float) -> void:
	_left -= delta
	_time += delta
	if _left <= 0.0:
		expire()
		return
	for enemy: Guard in level.guards():
		_affect(enemy)
	_line_left -= delta
	if _line_left <= 0.0:
		_line_left = LINE_EVERY
		_react()
	if current["effect"].has("rewind"):
		_remember(delta)
	_jolt_left -= delta
	if _jolt_left > 0.0:
		return
	_jolt_left = JOLT_EVERY
	if current["effect"].has("rewind"):
		_rewind()
	elif current["effect"].has("swap"):
		_swap()


func _affect(enemy: Guard) -> void:
	var effect: Dictionary = current["effect"]
	if not _before.has(enemy):
		_before[enemy] = {"hearing": enemy.hearing, "view": enemy.detector.view_range}
		enemy.odd_speed = float(effect.get("npc_speed", 1.0))
		enemy.hearing *= 0.0 if effect.has("deaf") else 1.0
		enemy.detector.view_range *= float(effect.get("sight", 1.0))
	var body: Node2D = enemy.visual.rig_root
	if body == null or enemy.is_down():
		return
	if effect.has("lift"):
		body.position.y = -float(effect["lift"]) * (1.0 + 0.4 * sin(_time * 2.0 + float(enemy.get_instance_id() % 63)))
	if effect.has("squash"):
		body.scale.y = float(effect["squash"])


func _restore(enemy: Guard) -> void:
	enemy.odd_speed = 1.0
	enemy.hearing = _before[enemy]["hearing"]
	enemy.detector.view_range = _before[enemy]["view"]
	if enemy.visual.rig_root != null and (current["effect"].has("lift") or current["effect"].has("squash")):
		enemy.visual.rig_root.position.y = 0.0
		enemy.visual.rig_root.scale.y = 1.0


func _remember(delta: float) -> void:
	_history_left -= delta
	if _history_left > 0.0:
		return
	_history_left = HISTORY_STEP
	for id: String in level.live_world.citizens_near(level.player.global_position):
		var spots: Array = _trail.get_or_add(id, [])
		spots.append(level.live_world.citizens[id].global_position)
		if spots.size() > HISTORY:
			spots.pop_front()


## Todos vuelven a donde estaban, menos tú.
func _rewind() -> void:
	for id: String in level.live_world.citizens_near(level.player.global_position):
		if _trail.has(id):
			level.live_world.citizens[id].global_position = _trail[id][0]
	_trail.clear()


## Los vecinos cercanos cambian de sitio por parejas.
func _swap() -> void:
	var near: Array[String] = level.live_world.citizens_near(level.player.global_position, SWAP_RANGE)
	for index: int in range(0, near.size() - 1, 2):
		var one: Guard = level.live_world.citizens[near[index]]
		var two: Guard = level.live_world.citizens[near[index + 1]]
		var at: Vector2 = one.global_position
		one.global_position = two.global_position
		two.global_position = at


func _react() -> void:
	var near: Array[String] = level.live_world.citizens_near(level.player.global_position, LINE_RANGE)
	if near.is_empty():
		return
	var npc: NpcState = level.live_world.sim.npcs[near[_rng.randi_range(0, mini(near.size(), 4) - 1)]]
	level.live_world.say_from(npc, str(current["lines"].get(npc.species, "")))


## Pasa a ser un hecho del mundo: hay testigos y rumores.
func _tell_the_world() -> void:
	var near: Array[String] = level.live_world.citizens_near(origin.global_position)
	if near.is_empty():
		return
	var sim: WorldSim = level.live_world.sim
	var guard: Guard = level.live_world.citizens[near[0]]
	sim.npcs[near[0]].pos = guard.global_position
	sim.events.report(sim, EVENT, near[0], "", guard.global_position, str(current["report"]))


func _place_origin(spot: Vector2) -> void:
	origin = Interactable.new()
	origin.setup("origen_fenomeno", Interactable.Kind.EVIDENCE, spot)
	origin.custom_label = str(_data["origin"])
	origin.body_hidden = true
	var art: PhenomenonOrigin = PhenomenonOrigin.new()
	art.color = Color(str(current["color"]))
	origin.add_child(art)
	origin.activated.connect(func(_item: Interactable) -> void: fix())
	level.actors.add_child(origin)


func _start_rain() -> void:
	_rain = RainView.new()
	_rain.follow = level.player
	(_rain.process_material as ParticleProcessMaterial).color = Color(str(current["color"]))
	level.add_child(_rain)
	_rain.emitting = true


## Cerca, pero no a la vista, y siempre a donde se pueda llegar andando.
func _find_spot() -> Vector2:
	var feet: Vector2 = level.player.global_position
	for _try: int in range(ORIGIN_TRIES):
		var at: Vector2 = feet + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(ORIGIN_NEAR, ORIGIN_FAR)
		if level.live_world.is_open(at) and not level.nav.find_path(feet, at).is_empty():
			return at
	return Vector2.INF


## Antes de repetir salen todos.
func _next_id() -> String:
	var ids: Array = _data["phenomena"].map(func(entry: Dictionary) -> String: return entry["id"])
	var fresh: Array = ids.filter(func(id: String) -> bool: return not manager.oddities.get(SEEN, []).has(id))
	if fresh.is_empty():
		manager.oddities[SEEN] = []
		fresh = ids
	return fresh[_rng.randi_range(0, fresh.size() - 1)]


func _is_calm() -> bool:
	var rain: AcidRain = level.zone_hazards.rain if level.zone_hazards != null else null
	return not level.is_in_combat() and level.investigation.current_node.is_empty() and not level.player.body.is_dead \
		and (rain == null or not rain.raining) and (level.battles == null or level.battles.phase == BattleDirector.Phase.NONE)
