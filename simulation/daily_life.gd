class_name DailyLife
extends RefCounted
## Lo que hacen los vecinos cuando no pasa nada (ADR 0091): pasean por la zona con un destino,
## se paran a mirar, se saludan, llevan cosas de un lado a otro y se reúnen a hacer algo.
## Usa azar propio, sembrado con el de la partida, para no alterar la simulación.

const DATA_PATH: String = "res://data/world/gatherings.json"

## Valores provisionales, a ajustar al probar.
const PEOPLE_PER_GATHERING: int = 16
const MAX_GATHERINGS: int = 6
const GATHERING_TIME: Vector2 = Vector2(45.0, 110.0)
const GATHERING_GAP: float = 380.0
const GATHERING_TRIES: int = 24
## Suelo libre que se pide por delante: una casa más al sur la taparía con su fachada.
const FRONT_ROOM: float = 170.0
const CALL_RANGE: float = 900.0
## Lo que se espera entre convocar una reunión y la siguiente.
const CALL_EVERY: float = 6.0
const CROWD_GAP: float = 100.0
const TROUBLE_RANGE: float = 520.0
const PLAYER_GAP: float = 170.0
const ITEM_GAP: float = 130.0
const TALK_CHANCE: float = 0.4
const REPLY_AFTER: float = 3.4
const COMPANY_MAX: int = 3
const COMPANY_CHANCE: float = 0.7
const COMPANY_SIDE: float = 26.0

const PACE: Vector2 = Vector2(58.0, 92.0)
const HURRY_PACE: float = 122.0
const HURRY_CHANCE: float = 0.1
const CHILD_PACE: float = 108.0
const PAUSE: Vector2 = Vector2(3.0, 9.0)
const WALK_TRIES: int = 8
const MIN_WALK: float = 380.0
const ARRIVED: float = 40.0
## Con qué frecuencia el destino es un sitio conocido, y si puede quedar fuera del barrio.
const PLACE_CHANCE: float = 0.65
const AWAY_CHANCE: float = 0.45
## De los que salen del barrio, cuántos van a cualquier rincón de la zona.
const WILD_CHANCE: float = 0.6
const PLACE_RING: Vector2 = Vector2(34.0, 70.0)
const REMEMBERED: int = 3
const LOAD_CHANCE: float = 0.18
const LOADS: Array[String] = ["caja", "acta", "sombrero", "objeto_perdido"]
const IDLE_GESTURES: Array[StringName] = [&"mirar", &"mirar", &"", &"", &"saludar", &"bailar"]

const GREET_RANGE: float = 46.0
const GREET_SEEN: float = 1000.0
const GREET_CHANCE: float = 0.4
const GREET_TIME: Vector2 = Vector2(3.0, 6.0)
const GREET_REST: float = 40.0
const ACTOR_ROOM: float = 260.0
## Cada cuánto va uno a contar una noticia, y hasta dónde se molesta en ir.
const GOSSIP_REST: Vector2 = Vector2(45.0, 110.0)
const GOSSIP_RANGE: float = 450.0
const GOSSIP_REACH: float = 60.0
const GOSSIP_TIME: float = 4.5

var gatherings: Array[Gathering] = []

var _world: LiveWorld
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _activities: Dictionary = {}
var _places: Array[Vector2] = []
## Por vecino: adónde va, a qué paso, hasta cuándo se queda y dónde ha estado.
var _plans: Dictionary = {}
## Por vecino: la reunión en la que está.
var _member_of: Dictionary = {}
## Personajes con nombre que pasean cerca de su sitio: {guardia, terreno}.
var _actors: Dictionary = {}
var _clock: float = 0.0
var _call_left: float = 0.0
## Las primeras reuniones esperan a que la zona esté montada del todo.
var _is_opening: bool = false
var _is_fresh: bool = false
var _reply: Dictionary = {}


func _init(world: LiveWorld) -> void:
	_world = world
	_activities = DataFile.load_dictionary(DATA_PATH)["activities"]


func start(is_fresh: bool) -> void:
	_rng.seed = hash("vida_%d_%d" % [_world.sim.rng.seed, int(_world.sim.elapsed)])
	_places = _known_places()
	_is_opening = true
	_is_fresh = is_fresh


## Un personaje con nombre: pasea, pero sin alejarse de donde se le busca.
func adopt_actor(id: String, guard: Guard, route: Array[Vector2]) -> void:
	var room: Rect2 = Rect2(route[0], Vector2.ZERO)
	for point: Vector2 in route:
		room = room.expand(point)
	_actors[id] = {"guard": guard, "room": room.grow(ACTOR_ROOM).intersection(_world.level.floor_rect())}


func gathering_of(id: String) -> Gathering:
	return _member_of.get(id)


## Cada fotograma: solo los turnos de las reuniones, que son pocas.
func advance(delta: float) -> void:
	_clock += delta
	if _is_opening:
		_open_day()
	for index: int in range(gatherings.size() - 1, -1, -1):
		var gathering: Gathering = gatherings[index]
		if gathering.advance(delta):
			var present: Array[String] = _present_at(gathering)
			if gathering.next_turn(present):
				_play_turn(gathering, present)
		if gathering.time_left <= 0.0 or gathering.places.size() < 2:
			_end(gathering, gathering.time_left <= 0.0)
	_answer()


## Con la zona recién estrenada, las reuniones ya están en marcha al llegar.
func _open_day() -> void:
	_is_opening = false
	for _index: int in range(_wanted_gatherings()):
		_call_gathering(_is_fresh)


## Una vez por segundo.
func round() -> void:
	for gathering: Gathering in gatherings.duplicate():
		_check_members(gathering)
	_call_left -= LiveWorld.DIRECT_INTERVAL
	if _call_left <= 0.0 and gatherings.size() < _wanted_gatherings():
		_call_left = CALL_EVERY
		_call_gathering(false)
	_greet()
	for id: String in _actors.keys():
		_direct_actor(id)


## Le toca decidir a un vecino que no está andando ni metido en otra cosa.
func direct(npc: NpcState, guard: Guard) -> void:
	var gathering: Gathering = _member_of.get(npc.id)
	if gathering != null:
		_attend(gathering, npc.id, guard)
		return
	_go_about(npc.id, guard, _world.roam_of(npc.species), npc.is_child(_world.sim.elapsed), true)


## Tiene una noticia. Va a contársela a alguien de vez en cuando, no a todas horas: una
## noticia dura varios minutos y siempre hay alguna. En una reunión corre sola.
func gossip(npc: NpcState, guard: Guard, target: NpcState) -> void:
	var plan: Dictionary = _plan_of(npc.id, npc.is_child(_world.sim.elapsed))
	var gap: float = INF if target == null else npc.pos.distance_to(target.pos)
	if _member_of.has(npc.id) or _clock < maxf(float(plan["gossip"]), float(plan["until"])) or gap > GOSSIP_RANGE:
		direct(npc, guard)
		return
	if gap > GOSSIP_REACH and int(plan["chase"]) < WALK_TRIES:
		plan["chase"] += 1
		_walk(guard, target.pos.move_toward(npc.pos, GOSSIP_REACH * 0.5), plan["own_pace"])
		return
	plan["chase"] = 0
	plan["gossip"] = _clock + _rng.randf_range(GOSSIP_REST.x, GOSSIP_REST.y)
	if gap > GOSSIP_REACH:
		return
	plan["until"] = _clock + GOSSIP_TIME
	guard.stand(target.pos, &"hablar")
	var listener: Guard = _world.free_citizen(target.id)
	if listener != null and not _member_of.has(target.id) and _can_attend(target.id):
		_plan_of(target.id, false)["until"] = _clock + GOSSIP_TIME
		listener.stand(npc.pos, &"escuchar")


## Deja lo que hacía, porque se lo llevan a otra cosa.
func release(id: String) -> void:
	var gathering: Gathering = _member_of.get(id)
	if gathering != null:
		gathering.places.erase(id)
		_member_of.erase(id)
	if _plans.has(id):
		_drop_load(_world.citizens.get(id))


func forget(id: String) -> void:
	release(id)
	_plans.erase(id)


# Paseos -------------------------------------------------------------------------------------

func _go_about(id: String, guard: Guard, home: Rect2, is_child: bool, can_leave: bool) -> void:
	var plan: Dictionary = _plan_of(id, is_child)
	if _clock < float(plan["until"]):
		return
	var goal: Vector2 = plan["goal"]
	if goal != Vector2.INF and guard.global_position.distance_to(goal) > ARRIVED and int(plan["tries"]) < 3:
		## Se paró por algo: sigue su camino.
		plan["tries"] += 1
		_walk(guard, goal, plan["pace"])
		return
	var mood: Dictionary = _mood_of(id)
	if goal != Vector2.INF:
		plan["goal"] = Vector2.INF
		plan["until"] = _clock + _rng.randf_range(PAUSE.x, PAUSE.y)
		_drop_load(guard)
		var gestures: Array = mood.get("gestures", IDLE_GESTURES)
		guard.stand(plan["look"], StringName(str(gestures[_rng.randi_range(0, gestures.size() - 1)])))
		return
	var stays: bool = not mood.is_empty() and _rng.randf() < float(mood["stays_home"])
	_choose_goal(plan, guard, home, can_leave and not stays)
	if plan["goal"] == Vector2.INF:
		plan["until"] = _clock + PAUSE.x
		return
	var pace: float = HURRY_PACE if _rng.randf() < HURRY_CHANCE else float(plan["own_pace"])
	pace *= float(mood.get("pace", 1.0))
	plan["pace"] = pace
	plan["tries"] = 0
	if _rng.randf() < LOAD_CHANCE:
		guard.visual.carry(LOADS[_rng.randi_range(0, LOADS.size() - 1)])
	_walk(guard, plan["goal"], pace)


## El humor de su raza estos días (ADR 0115); vacío para los personajes con nombre.
func _mood_of(id: String) -> Dictionary:
	var npc: NpcState = _world.sim.npcs.get(id)
	return {} if npc == null else _world.sim.moods.effects_of(npc.species)


## Cada uno tiene su paso; los niños van corriendo a todas partes.
func _plan_of(id: String, is_child: bool) -> Dictionary:
	if not _plans.has(id):
		var own: float = lerpf(PACE.x, PACE.y, float(absi(id.hash()) % 101) / 100.0)
		## No empiezan todos a andar en el mismo segundo.
		_plans[id] = {
			"goal": Vector2.INF, "look": Vector2.ZERO, "pace": own, "own_pace": own, "tries": 0,
			"until": _clock + _rng.randf_range(0.0, PAUSE.x), "greeted": -GREET_REST, "seen": [],
			"chase": 0, "gossip": _clock + _rng.randf_range(0.0, GOSSIP_REST.x),
		}
	if is_child:
		_plans[id]["own_pace"] = CHILD_PACE
	return _plans[id]


## Un sitio que valga el paseo: ni a dos pasos ni donde acaba de estar.
func _choose_goal(plan: Dictionary, guard: Guard, home: Rect2, can_leave: bool) -> void:
	var from: Vector2 = guard.global_position
	var shortest: float = minf(MIN_WALK, home.size.length() * 0.3)
	var seen: Array = plan["seen"]
	for _try: int in range(WALK_TRIES):
		var look: Vector2 = _some_place(home, can_leave) if _rng.randf() < PLACE_CHANCE else _point_in(home)
		if from.distance_to(look) < shortest or seen.has(look):
			continue
		var side: Vector2 = Vector2.from_angle(_rng.randf() * TAU)
		var goal: Vector2 = look + side * _rng.randf_range(PLACE_RING.x, PLACE_RING.y)
		if not _world.is_open(goal) or _is_taken(goal):
			continue
		plan["goal"] = goal
		plan["look"] = look
		seen.append(look)
		if seen.size() > REMEMBERED:
			seen.pop_front()
		return


## Nadie elige como destino el corro de otros.
func _is_taken(at: Vector2) -> bool:
	return gatherings.any(func(other: Gathering) -> bool: return other.center.distance_to(at) < CROWD_GAP)


func _some_place(home: Rect2, can_leave: bool) -> Vector2:
	if can_leave and _rng.randf() < AWAY_CHANCE:
		if _rng.randf() < WILD_CHANCE:
			return _point_in(_world.level.floor_rect())
		return _places[_rng.randi_range(0, _places.size() - 1)]
	var near: Array[Vector2] = _places.filter(func(at: Vector2) -> bool: return home.has_point(at))
	return _point_in(home) if near.is_empty() else near[_rng.randi_range(0, near.size() - 1)]


func _point_in(area: Rect2) -> Vector2:
	return Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))


func _walk(guard: Guard, goal: Vector2, pace: float) -> void:
	guard.stroll(_world.level.nav.find_walk(guard.global_position, goal), pace)


func _drop_load(guard: Variant) -> void:
	if is_instance_valid(guard):
		(guard as Guard).visual.carry("")


## Sitios a los que se va: los de paso, los objetos del decorado y los puntos de guardado.
func _known_places() -> Array[Vector2]:
	var found: Array[Vector2] = _world.level.open_spots().duplicate()
	found.append_array(_world.level.save_point_positions())
	for node: Node in _world.level.actors.get_children():
		if node is WorldProp:
			found.append((node as WorldProp).position)
	var open: Array[Vector2] = found.filter(func(at: Vector2) -> bool: return _world.is_open(at))
	if open.is_empty():
		open.append(_world.level.start_point())
	return open


func _direct_actor(id: String) -> void:
	var guard: Variant = _actors[id]["guard"]
	if not is_instance_valid(guard) or (guard as Guard).is_down():
		_actors.erase(id)
		return
	var walker: Guard = guard
	if walker.passive and _is_free_state(walker):
		_go_about(id, walker, _actors[id]["room"], false, false)


static func _is_free_state(guard: Guard) -> bool:
	return guard.state in [Guard.State.PATROL, Guard.State.WAIT, Guard.State.LOOK_AROUND]


## Dos que se cruzan cerca del jugador se paran a charlar y luego sigue cada uno a lo suyo.
func _greet() -> void:
	var eye: Vector2 = _world.level.player.global_position
	var walkers: Array[String] = []
	for id: String in _plans:
		var guard: Variant = _world.citizens.get(id)
		if (
			is_instance_valid(guard) and (guard as Guard).is_strolling()
			and not _member_of.has(id) and _clock - float(_plans[id]["greeted"]) > GREET_REST
			and (guard as Guard).global_position.distance_to(eye) < GREET_SEEN
		):
			walkers.append(id)
	for index: int in range(walkers.size()):
		for other: int in range(index + 1, walkers.size()):
			var one: Guard = _world.citizens[walkers[index]]
			var two: Guard = _world.citizens[walkers[other]]
			if not one.is_strolling() or not two.is_strolling():
				continue
			if one.global_position.distance_to(two.global_position) > GREET_RANGE:
				continue
			var until: float = _clock + _rng.randf_range(GREET_TIME.x, GREET_TIME.y)
			var stops: bool = _rng.randf() < GREET_CHANCE
			for id: String in [walkers[index], walkers[other]]:
				_plans[id]["greeted"] = _clock
				if stops:
					_plans[id]["until"] = until
			if stops:
				one.stand(two.global_position, &"hablar")
				two.stand(one.global_position, &"escuchar")


# Reuniones ----------------------------------------------------------------------------------

func _wanted_gatherings() -> int:
	return clampi(roundi(float(_world.citizens.size()) / PEOPLE_PER_GATHERING), 1, MAX_GATHERINGS)


## `gathered` los pone ya en su sitio; si no, van andando.
func _call_gathering(gathered: bool) -> void:
	var races: Array[String] = _world.sim.species_ids()
	if races.is_empty() or _is_trouble(_world.level.player.global_position):
		return
	var race: String = races[_rng.randi_range(0, races.size() - 1)]
	var mood: Dictionary = _world.sim.moods.effects_of(race)
	if not mood.is_empty() and _rng.randf() > float(mood["gathers"]):
		return
	var activity: Dictionary = _pick_activity(race)
	var size: Array = activity["size"]
	var count: int = _rng.randi_range(int(size[0]), int(size[1]))
	var center: Vector2 = _pick_center(race, activity["layout"], count)
	if center == Vector2.INF:
		return
	var people: Array[String] = _pick_people(race, center, count, INF if gathered else CALL_RANGE)
	if people.size() < int(size[0]):
		return
	var gathering: Gathering = Gathering.new()
	gathering.activity = activity
	gathering.center = center
	gathering.species = race
	gathering.time_left = _rng.randf_range(GATHERING_TIME.x, GATHERING_TIME.y)
	var spots: Array[Vector2] = Gathering.spots(activity["layout"], center, people.size())
	for index: int in range(people.size()):
		var id: String = people[index]
		gathering.places[id] = spots[index]
		_member_of[id] = gathering
		_drop_load(_world.citizens[id])
		_plans.erase(id)
		if gathered:
			(_world.citizens[id] as Guard).global_position = spots[index]
			(_world.citizens[id] as Guard).stand(center, &"mirar")
			(_world.sim.npcs[id] as NpcState).pos = spots[index]
	gatherings.append(gathering)
	if gathered:
		_show_prop(gathering)


## Lo propio de la raza sale más que lo que hace todo el mundo.
func _pick_activity(race: String) -> Dictionary:
	var now: String = "noche" if _world.level.is_night() else "dia"
	var used: Array = gatherings.map(func(gathering: Gathering) -> Dictionary: return gathering.activity)
	var pool: Array[Dictionary] = []
	for entry: Dictionary in _activities.values():
		if entry.get("when", now) != now or not (entry.get("species", [race]) as Array).has(race):
			continue
		var weight: int = 1 if used.has(entry) else 4
		for _copy: int in range(weight * (3 if entry.has("species") else 1)):
			pool.append(entry)
	return pool[_rng.randi_range(0, pool.size() - 1)]


func _pick_center(race: String, layout: String, count: int) -> Vector2:
	var home: Rect2 = _world.roam_of(race)
	var margin: float = minf(Gathering.RADIUS.x + 10.0, minf(home.size.x, home.size.y) * 0.4)
	home = home.grow(-margin)
	var keep_clear: Array[Vector2] = _world.level.decor_clear_points()
	for _try: int in range(GATHERING_TRIES):
		var at: Vector2 = _point_in(home)
		if at.distance_to(_world.level.player.global_position) < PLAYER_GAP:
			continue
		if gatherings.any(func(other: Gathering) -> bool: return other.center.distance_to(at) < GATHERING_GAP):
			continue
		if keep_clear.any(func(item: Vector2) -> bool: return item.distance_to(at) < ITEM_GAP):
			continue
		if _has_room(at, layout, count):
			return at
	return Vector2.INF


## Cabe todo el mundo, sin una pared por medio.
func _has_room(at: Vector2, layout: String, count: int) -> bool:
	if not _world.is_open(at) or not _world.level.nav.is_clear(at, at + Vector2(0.0, FRONT_ROOM)):
		return false
	for spot: Vector2 in Gathering.spots(layout, at, count):
		if not _world.is_open(spot) or not _world.level.nav.is_clear(at, spot):
			return false
	return true


func _pick_people(race: String, center: Vector2, count: int, reach: float) -> Array[String]:
	var free: Array[String] = _world.citizens_near(center, reach, race).filter(is_free)
	if free.is_empty():
		return free
	# Primero los de la pandilla del que está más cerca; si faltan, el resto (ADR 0114).
	var gang: String = (_world.sim.npcs[free[0]] as NpcState).group
	var found: Array[String] = free.filter(func(id: String) -> bool: return _world.sim.npcs[id].group == gang)
	for id: String in free:
		if not found.has(id):
			found.append(id)
	return found.slice(0, count)


## Ni reunido, ni ocupado en lo suyo, ni metido en un lío.
func is_free(id: String) -> bool:
	return not _member_of.has(id) and not _world.pursuits.is_busy(id) and _can_attend(id)


func _can_attend(id: String) -> bool:
	var guard: Guard = _world.free_citizen(id)
	return (
		guard != null and guard.passive and guard.state != Guard.State.STUNNED
		and not _world.is_borrowed(id) and (_world.sim.npcs[id] as NpcState).mourn_until <= _world.sim.elapsed
	)


func _is_trouble(at: Vector2) -> bool:
	return _world.level.is_in_combat() and at.distance_to(_world.level.player.global_position) < TROUBLE_RANGE


func _check_members(gathering: Gathering) -> void:
	if _is_trouble(gathering.center):
		_end(gathering, false)
		return
	for id: String in gathering.places.keys():
		if not _can_attend(id):
			release(id)


func _attend(gathering: Gathering, id: String, guard: Guard) -> void:
	var spot: Vector2 = gathering.places[id]
	if guard.global_position.distance_to(spot) > Gathering.ARRIVED:
		_walk(guard, spot, _plan_of(id, false)["own_pace"])
	elif guard.gesture().is_empty():
		guard.stand(gathering.center, &"mirar")
		_show_prop(gathering)


func _present_at(gathering: Gathering) -> Array[String]:
	var present: Array[String] = []
	for id: String in gathering.places:
		var guard: Variant = _world.citizens.get(id)
		if is_instance_valid(guard) and (guard as Guard).state == Guard.State.WAIT and not (guard as Guard).gesture().is_empty():
			present.append(id)
	return present


func _show_prop(gathering: Gathering) -> void:
	if gathering.prop != null or str(gathering.activity["prop"]).is_empty():
		return
	gathering.prop = GatheringProp.new()
	gathering.prop.setup(gathering.activity["prop"], gathering.center, _world.level.player)
	_world.level.actors.add_child(gathering.prop)


func _play_turn(gathering: Gathering, present: Array[String]) -> void:
	for id: String in present:
		(_world.citizens[id] as Guard).stand(gathering.center, gathering.gesture_of(id))
	if gathering.prop != null:
		var from: Vector2 = gathering.places[gathering.actor]
		var next: String = present[(present.find(gathering.actor) + 1) % present.size()]
		gathering.prop.play(from - gathering.center, gathering.places[next] - gathering.center, gathering.is_cheering())
	if _reply.is_empty() and _rng.randf() < TALK_CHANCE:
		_chat(gathering, present)


## Uno habla y el siguiente le contesta, siempre sobre lo que están haciendo.
func _chat(gathering: Gathering, present: Array[String]) -> void:
	var near: float = gathering.center.distance_to(_world.level.player.global_position)
	if near > LiveWorld.HEAR_RANGE:
		return
	var talk: Array = gathering.activity["talk"]
	var lines: Array = talk[_rng.randi_range(0, talk.size() - 1)]
	var next: String = present[(present.find(gathering.actor) + 1) % present.size()]
	_world.say_from(_world.sim.npcs[gathering.actor], lines[0])
	_reply = {"at": _clock + REPLY_AFTER, "id": next, "text": lines[1], "gathering": gathering}


func _answer() -> void:
	if _reply.is_empty() or _clock < float(_reply["at"]):
		return
	if _member_of.get(_reply["id"]) == _reply["gathering"]:
		_world.say_from(_world.sim.npcs[_reply["id"]], _reply["text"])
	_reply = {}


## Al acabar, unos cuantos se van juntos dando un paseo.
func _end(gathering: Gathering, in_company: bool) -> void:
	gatherings.erase(gathering)
	if is_instance_valid(gathering.prop):
		gathering.prop.finish()
	var people: Array = gathering.places.keys()
	for id: String in people:
		_member_of.erase(id)
	if in_company and _rng.randf() < COMPANY_CHANCE:
		_leave_together(people.slice(0, _rng.randi_range(2, COMPANY_MAX)), gathering)


## Comparten camino y paso, cada uno a un lado, y así van juntos hasta el final.
func _leave_together(people: Array, gathering: Gathering) -> void:
	var lead: Dictionary = _plan_of(people[0], false)
	_choose_goal(lead, _world.citizens[people[0]], _world.roam_of(gathering.species), true)
	if lead["goal"] == Vector2.INF:
		return
	var path: PackedVector2Array = _world.level.nav.find_walk(gathering.center, lead["goal"])
	if path.is_empty():
		lead["goal"] = Vector2.INF
		return
	for index: int in range(people.size()):
		var id: String = people[index]
		if not _can_attend(id):
			continue
		var guard: Guard = _world.citizens[id]
		var own: PackedVector2Array = _beside(path, (float(index) - float(people.size() - 1) * 0.5) * COMPANY_SIDE)
		var plan: Dictionary = _plan_of(id, false)
		plan["goal"] = own[-1]
		plan["look"] = lead["look"]
		plan["pace"] = lead["own_pace"]
		plan["tries"] = 0
		plan["until"] = 0.0
		plan["greeted"] = _clock
		guard.stroll(own, lead["own_pace"])


func _beside(path: PackedVector2Array, side: float) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for index: int in range(1, path.size()):
		var shifted: Vector2 = path[index] + (path[index] - path[index - 1]).normalized().orthogonal() * side
		var from: Vector2 = path[0] if result.is_empty() else result[-1]
		result.append(shifted if _world.level.nav.is_clear(from, shifted) else path[index])
	return result if not result.is_empty() else path
