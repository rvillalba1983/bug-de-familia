class_name LiveWorld
extends Node
## Une la simulación lógica con la escena: pone a cada habitante en el mapa y le da órdenes.

signal spoke(npc_id: String, who: Node2D)

const DIRECT_INTERVAL: float = 1.0
## Provisional: suelo que le toca a cada habitante. El barrio crece con su gente.
const ROOM_PER_PERSON: float = 25000.0
const ROAM_TRIES: int = 8
const ROAM_BORDER: float = 80.0
const HEAR_RANGE: float = 620.0
const BUBBLE_TIME: float = 3.2
const SEE_RANGE: float = 700.0
const BUBBLE_SPACING: float = 260.0
const CALL_RANGE: float = 320.0
const CALL_INTERVAL: float = 25.0
const FEST_NOISE: float = 700.0
const FEST_RANGE: float = 320.0
## Los invitados se reparten en anillos alrededor de los adornos.
const FEST_RING: Vector2 = Vector2(80.0, 230.0)
const FEST_REACH: float = 24.0
const FEST_LINE_CHANCE: float = 0.05
const ID_TRACE: String = "rastro_"
const ID_LOST: String = "perdido_"

## Veces que el jugador ha malmetido entre razas desde la última batalla provocada.
var provocations: int = 0
var level: ZoneBase
var sim: WorldSim = WorldSim.new()
var dialogue: LiveDialogue
## Paseos, saludos y reuniones de quien no tiene nada mejor que hacer.
var life: DailyLife
## Lo que algunos deciden hacer por su cuenta (ADR 0114).
var pursuits: NeighbourPursuits
var citizens: Dictionary = {}
var started: bool = false
## El golpe que cae ahora viene de una batalla, no del jugador.
var battle_casualty: bool = false

var _talk_items: Dictionary = {}
var _bubbles: Dictionary = {}
var _direct_time: float = 0.0
## Reparto de las órdenes dentro del segundo: a quién le toca y cuánto se debe.
var _direct_queue: Array = []
var _direct_debt: float = 0.0
var _direct_festival: bool = false
## Por dónde se mueve cada raza: su barrio, ensanchado según los que son.
var _roam: Dictionary = {}
var _call_time: float = 0.0
var _decor: FestivalDecor
var _mission_items: Dictionary = {}
## Misión que ha lanzado la batalla en curso, o -1.
var _battle_mission: int = -1


func _ready() -> void:
	dialogue = LiveDialogue.new()
	dialogue.world = self
	add_child(dialogue)


func start(data: Dictionary) -> void:
	if level.battles != null:
		sim.missions.battle_launcher = _launch_mission_battle
		level.battles.finished.connect(_on_battle_finished)
	var zone: ZoneDefinition = level.zone_definition()
	adopt_population(zone)
	sim.open_spots = level.open_spots()
	sim.start(level.rng.seed, data)
	sim.missions.reopen_interrupted_battles()
	var added_traces: Array = sim.festivals.collect_traces(sim, sim.last_seen_day)
	sim.last_seen_day = WorldCalendar.today()
	sim.festivals.update(sim)
	for id: String in sim.npc_ids:
		var npc: NpcState = sim.npcs[id]
		if not npc.alive:
			continue
		# Quien se guardó donde ahora hay un edificio sale a la calle (ADR 0106).
		if data.is_empty() or not level.nav.is_walkable(npc.pos):
			npc.pos = _roam_point(npc.species)
		_show_citizen(npc)
	sim.npc_added.connect(_show_citizen)
	sim.npc_died.connect(_on_npc_died)
	sim.npc_left.connect(_on_npc_left)
	sim.rumor_told.connect(_on_rumor_told)
	sim.rumor_born.connect(_on_rumor_born)
	sim.event_happened.connect(_on_event_happened)
	sim.event_staged.connect(_on_event_staged)
	sim.mission_changed.connect(_on_mission_changed)
	sim.relations.shifted.connect(_on_relation_shifted)
	if data.is_empty() and sim.active_species.size() > 1:
		level.ai.say_custom(sim.relations.arrival_text(sim.active_species))
	for species: String in sim.active_species:
		if not sim.moods.mood_of(species).is_empty():
			level.ai.say_custom(sim.moods.announcement(species))
	sim.moods.changed.connect(_on_mood_changed)
	level.noise_bus.noise_emitted.connect(_on_noise)
	_build_festival_view(added_traces)
	for mission: Dictionary in sim.missions.open_missions():
		_show_mission_item(mission)
	life = DailyLife.new(self)
	pursuits = NeighbourPursuits.new(self)
	life.start(data.is_empty())
	var actors: Dictionary = level.strolling_actors()
	for id: String in actors:
		life.adopt_actor(id, actors[id][0], actors[id][1])
	started = true


## Quién vive en la zona, dónde y cuántos. Una guerra puede cambiarlo sobre la marcha.
func adopt_population(zone: ZoneDefinition) -> void:
	var active: Array[String] = zone.active_species()
	for species: String in active:
		sim.spawn_areas[species] = zone.home_area(species)
		sim.gates[species] = zone.home_gate(species)
	sim.active_species = active
	sim.species_declared = true
	sim.species_limits = zone.population()
	sim.places = zone.places()
	_roam.clear()
	for species: String in active:
		_roam[species] = _grown(zone.home_area(species), sim.limit_of(species, "target"))


func _physics_process(delta: float) -> void:
	if not started or get_tree().paused:
		return
	sim.tick(delta)
	life.advance(delta)
	_direct_time -= delta
	_direct_some(delta)
	if _direct_time <= 0.0:
		_direct_time = DIRECT_INTERVAL
		_direct_some(DIRECT_INTERVAL)
		_start_round()
		_check_player_missions()
		_call_player(delta)


func to_dict() -> Dictionary:
	_sync_positions()
	if OS.is_debug_build():
		for problem: String in ConsistencyChecker.check(sim):
			push_error("Mundo incoherente: %s" % problem)
	return sim.to_dict()


## El cuerpo de un vecino, o null si no está para nada: muerto, en guardia o en una batalla.
func free_citizen(id: String) -> Guard:
	var guard: Variant = citizens.get(id)
	if not is_instance_valid(guard) or (guard as Guard).is_down() or (guard as Guard).is_alert():
		return null
	if level.battles != null and level.battles.is_fighter(id):
		return null
	return guard as Guard


func bubble_of(id: String) -> SpeechBubble:
	return _bubbles[id]


func handles_item(item: Interactable) -> bool:
	if item.item_id.begins_with(ID_TRACE):
		_read_trace(item)
		return true
	if item.item_id.begins_with(ID_LOST):
		sim.missions.item_taken(sim, item.item_id.trim_prefix(ID_LOST).to_int())
		_remove_mission_item(item.item_id)
		return true
	if not sim.npcs.has(item.item_id):
		return false
	var npc: NpcState = sim.npcs[item.item_id]
	if npc.alive and not dialogue.is_open():
		dialogue.open(npc)
	return true


## Opciones que añaden otros sistemas, como las misiones.
func extra_options(npc: NpcState) -> Array:
	var entries: Array = []
	for option: Array in sim.missions.options_for(npc):
		entries.append([option[0], _do_mission.bind(option[1], option[2])])
	if sim.festivals.is_running() and not sim.festivals.joined and not sim.festivals.ruined:
		entries.append([tr("LIVE_JOIN_FEST"), _join_festival])
	if not sim.festivals.traces.is_empty():
		entries.append([tr("LIVE_ASK_FEST"), _ask_trace])
	if level.zone_pranks != null:
		entries.append_array(level.zone_pranks.options_for(npc))
	if level.zone_memories != null:
		entries.append_array(level.zone_memories.options_for(npc))
	entries.append([tr("LIVE_ASK_LIFE"), pursuits.answer.bind(npc)])
	if not sim.moods.mood_of(npc.species).is_empty():
		entries.append([tr("LIVE_ASK_MOOD"), func() -> void: dialogue.reply(sim.moods.reason(npc.species))])
	return entries


## Un habitante ha caído o se ha convertido por lo que sea.
func on_citizen_gone(id: String) -> void:
	if not sim.npcs.has(id) or not (sim.npcs[id] as NpcState).alive:
		return
	var npc: NpcState = sim.npcs[id]
	if is_instance_valid(citizens.get(id)):
		npc.pos = (citizens[id] as Guard).global_position
	sim.kill(id)
	if battle_casualty:
		return
	if level.zone_fame != null:
		level.zone_fame.on_kill(npc)
	if level.zone_memories != null:
		level.zone_memories.on_kill(npc.id)
	if level.zone_cult != null:
		level.zone_cult.on_kill(npc)
	sim.events.report(sim, "el_sobrante_mata", WorldSim.PLAYER_ID, id, npc.pos)


func say_from(npc: NpcState, text: String) -> void:
	_speak(npc, text)


func home_of(species: String) -> Rect2:
	if sim.spawn_areas.has(species):
		return sim.spawn_areas[species] as Rect2
	for area: Variant in sim.spawn_areas.values():
		if area is Rect2:
			return area as Rect2
	return Rect2(0.0, 0.0, 100.0, 100.0)


func _sync_positions() -> void:
	for id: String in citizens:
		if is_instance_valid(citizens[id]):
			(sim.npcs[id] as NpcState).pos = (citizens[id] as Guard).global_position


func _show_citizen(npc: NpcState) -> void:
	var guard: Guard = level.add_citizen(npc.id, npc.species, npc.pos, roam_of(npc.species))
	guard.visual.individual_scale = npc.current_visual_scale(sim.elapsed)
	citizens[npc.id] = guard
	var item: Interactable = Interactable.new()
	item.setup(npc.id, Interactable.Kind.NPC, Vector2.ZERO)
	item.custom_label = npc.name
	item.body_hidden = true
	item.reusable = true
	item.activated.connect(level.on_item_activated)
	guard.add_child(item)
	_talk_items[npc.id] = item
	var bubble: SpeechBubble = SpeechBubble.new()
	bubble.position = Vector2(0.0, -120.0)
	bubble.visible = false
	guard.add_child(bubble)
	_bubbles[npc.id] = bubble
	guard.tree_exiting.connect(_forget_citizen.bind(npc.id))


func _forget_citizen(id: String) -> void:
	citizens.erase(id)
	if life != null:
		life.forget(id)
		pursuits.forget(id)
	_talk_items.erase(id)
	_bubbles.erase(id)


## Cada segundo todos reciben su orden, repartidos entre los fotogramas (ADR 0067).
func _start_round() -> void:
	_sync_positions()
	_direct_festival = _festival_running()
	_direct_queue = citizens.keys()
	_direct_debt = 0.0
	life.round()
	pursuits.round()


func _direct_some(delta: float) -> void:
	_direct_debt += float(citizens.size()) * delta / DIRECT_INTERVAL
	while _direct_debt > 0.0 and not _direct_queue.is_empty():
		_direct_debt -= 1.0
		_direct_one(_direct_queue.pop_back())


func _direct_one(id: String) -> void:
	if not is_instance_valid(citizens.get(id)) or not (sim.npcs[id] as NpcState).alive:
		return
	var npc: NpcState = sim.npcs[id]
	var guard: Guard = citizens[id]
	_update_growth(npc, guard)
	if level.battles != null and level.battles.is_fighter(id):
		return
	if is_borrowed(id):
		life.release(id)
		pursuits.forget(id)
		return
	if guard.state in [Guard.State.PATROL, Guard.State.WAIT, Guard.State.LOOK_AROUND]:
		_direct(npc, guard, Motivation.choose(sim, npc, _direct_festival))


## Está en una broma, en un entierro o rezando: esos le dicen a dónde ir.
func is_borrowed(id: String) -> bool:
	return (level.zone_pranks != null and level.zone_pranks.victims.has(id)) \
		or (level.zone_funeral != null and level.zone_funeral.guests.has(id)) \
		or (level.zone_cult != null and level.zone_cult.followers.has(id)) \
		or (level.zone_grux != null and level.zone_grux.is_busy_with(id))


## Vecinos libres a esa distancia, del más cercano al más lejano. Sin raza, los de todas.
func citizens_near(at: Vector2, distance: float = INF, race: String = "") -> Array[String]:
	var found: Array[String] = []
	for id: String in citizens:
		var guard: Guard = free_citizen(id)
		if guard != null and (race.is_empty() or sim.npcs[id].species == race) and guard.global_position.distance_to(at) <= distance:
			found.append(id)
	found.sort_custom(func(one: String, two: String) -> bool:
		return free_citizen(one).global_position.distance_squared_to(at) < free_citizen(two).global_position.distance_squared_to(at)
	)
	return found


func _update_growth(npc: NpcState, guard: Guard) -> void:
	var scale: float = npc.current_visual_scale(sim.elapsed)
	if is_equal_approx(guard.visual.individual_scale, scale):
		return
	guard.visual.individual_scale = scale
	guard.visual.reset_rigs()
	guard.queue_redraw()


func _festival_running() -> bool:
	return sim.festivals.is_running() and not sim.festivals.ruined


const MOURN_TIME: float = 20.0
const MOURN_REACH: float = 48.0


func _start_mourning(record: Dictionary, at: Vector2) -> void:
	for id: Variant in record.get("actors", []):
		var sid: String = str(id)
		if not sim.npcs.has(sid):
			continue
		var npc: NpcState = sim.npcs[sid]
		npc.mourn_until = sim.elapsed + MOURN_TIME
		npc.mourn_at = at
		if is_instance_valid(citizens.get(sid)):
			(citizens[sid] as Guard).investigate(at)


func _direct(npc: NpcState, guard: Guard, activity: String) -> void:
	if npc.mourn_until > sim.elapsed:
		npc.activity = "duelo"
		life.release(npc.id)
		if npc.pos.distance_to(npc.mourn_at) > MOURN_REACH:
			guard.investigate(npc.mourn_at)
		else:
			guard.stand(npc.mourn_at, &"triste")
		if sim.rng.randf() < 0.02:
			_speak(npc, _random_line(npc, "sad"))
		return
	npc.activity = activity
	if activity in ["trabajar", "cotillear"]:
		if pursuits.direct(npc, guard):
			return
	else:
		pursuits.forget(npc.id)
	match activity:
		"cotillear":
			life.gossip(npc, guard, _nearest_unaware(npc))
		"llorar":
			life.release(npc.id)
			guard.stand(npc.pos + Vector2.DOWN, &"triste")
		"fiesta":
			life.release(npc.id)
			var place: Vector2 = _party_place(npc)
			if npc.pos.distance_to(place) > FEST_REACH:
				guard.stroll(level.nav.find_walk(npc.pos, place), DailyLife.HURRY_PACE)
				return
			guard.stand(sim.festivals.spot, &"bailar" if npc.trait_value("sociabilidad") > 50.0 else &"aplaudir")
			if sim.rng.randf() < FEST_LINE_CHANCE:
				var said: Array = sim.festivals.current["lines"]
				_speak(npc, said[sim.rng.randi_range(0, said.size() - 1)])
		"huir":
			guard.investigate(_home_point(npc.species))
		"rarezas":
			var lines: Array = sim.species_data[npc.species]["weird"]
			_speak(npc, lines[sim.rng.randi_range(0, lines.size() - 1)])
		"trabajar":
			life.direct(npc, guard)


func roam_of(species: String) -> Rect2:
	return _roam.get(species, home_of(species))


## Ensancha un barrio desde su centro hasta que quepan todos, sin salirse de la zona.
func _grown(area: Rect2, people: int) -> Rect2:
	var missing: float = float(people) * ROOM_PER_PERSON / maxf(area.get_area(), 1.0)
	if missing <= 1.0:
		return area
	var size: Vector2 = area.size * sqrt(missing)
	var limits: Rect2 = level.floor_rect().grow(-ROAM_BORDER)
	size = size.min(limits.size)
	var from: Vector2 = (area.get_center() - size * 0.5).clamp(limits.position, limits.end - size)
	return Rect2(from, size)


## Un sitio libre del barrio: ni dentro de un muro ni en los interiores de los retos.
func _roam_point(species: String) -> Vector2:
	var area: Rect2 = roam_of(species)
	for _try: int in range(ROAM_TRIES):
		var point: Vector2 = Vector2(
			sim.rng.randf_range(area.position.x, area.end.x),
			sim.rng.randf_range(area.position.y, area.end.y)
		)
		if is_open(point):
			return point
	return _home_point(species)


func is_open(point: Vector2) -> bool:
	if not level.nav.is_walkable(point):
		return false
	return not level.indoor_rects().any(func(inside: Rect2) -> bool: return inside.has_point(point))


## Ese punto, o el libre más cercano si cae dentro de una pared.
func _nearest_open(at: Vector2) -> Vector2:
	if level.nav.is_walkable(at):
		return at
	var path: PackedVector2Array = level.nav.find_path(at, at)
	return at if path.is_empty() else path[0]


func _home_point(species: String) -> Vector2:
	var area: Rect2 = home_of(species)
	return Vector2(
		sim.rng.randf_range(area.position.x, area.end.x),
		sim.rng.randf_range(area.position.y, area.end.y)
	)


func _nearest_unaware(npc: NpcState) -> NpcState:
	var news: int = sim.rumors.fresh_news(sim, npc)
	var best: NpcState = null
	for id: String in sim.npc_ids:
		var other: NpcState = sim.npcs[id]
		if other == npc or not other.alive or other.beliefs.has(str(news)):
			continue
		if best == null or npc.pos.distance_to(other.pos) < npc.pos.distance_to(best.pos):
			best = other
	return best


## Cada invitado tiene su sitio en la fiesta, siempre el mismo.
func _party_place(npc: NpcState) -> Vector2:
	var seed_value: int = absi(npc.id.hash())
	var far: float = lerpf(FEST_RING.x, FEST_RING.y, float(seed_value % 97) / 96.0)
	var side: Vector2 = Vector2.from_angle(TAU * float(seed_value % 360) / 360.0) * Vector2(1.0, 0.7)
	for share: float in [1.0, 0.7, 0.45]:
		if is_open(sim.festivals.spot + side * far * share):
			return sim.festivals.spot + side * far * share
	return sim.festivals.spot


## Nunca dos bocadillos encima: si alguien cerca ya habla, este se calla.
func _crowded(npc: NpcState) -> bool:
	for id: String in _bubbles:
		var other: NpcState = sim.npcs[id]
		if other != npc and other.pos.distance_to(npc.pos) < BUBBLE_SPACING:
			if (_bubbles[id] as SpeechBubble).is_busy():
				return true
	return false


func _speak(npc: NpcState, text: String) -> void:
	if not _bubbles.has(npc.id) or dialogue.npc == npc or _crowded(npc):
		return
	if npc.pos.distance_to(level.player.global_position) <= HEAR_RANGE:
		(_bubbles[npc.id] as SpeechBubble).say(text, Color.BLACK, BUBBLE_TIME)
		spoke.emit(npc.id, citizens[npc.id])


func _random_line(npc: NpcState, key: String) -> String:
	var info: Dictionary = sim.species_data.get(npc.species, {})
	var lines: Array = info.get(key, info.get("angry", ["..."]))
	if lines.is_empty():
		return "..."
	return lines[absi((npc.id + key + str(npc.memories.size())).hash()) % lines.size()]


func _on_npc_died(npc: NpcState) -> void:
	var guard: Variant = citizens.get(npc.id)
	if is_instance_valid(guard):
		(guard as Guard).die_quietly()


## Se les ve echar a andar hacia la salida más cercana antes de desaparecer.
func _on_npc_left(npc: NpcState) -> void:
	var guard: Variant = citizens.get(npc.id)
	if not is_instance_valid(guard) or (guard as Guard).is_down():
		return
	(guard as Guard).investigate(level.nearest_exit((guard as Guard).global_position))
	get_tree().create_timer(ZoneFront.LEAVE_TIME, false).timeout.connect(level.remove_entity.bind(npc.id))


func _on_rumor_told(teller: String, hearer: String, event_id: int) -> void:
	var said: Dictionary = (sim.npcs[hearer] as NpcState).beliefs[str(event_id)]
	_speak(sim.npcs[teller], sim.rumors.phrase(sim, said))


## P-59: las IAs avisan en el chat cuando nace un rumor.
func _on_rumor_born(event_id: int) -> void:
	if level.ai == null:
		return
	var record: Dictionary = sim.truth.get_record(event_id)
	if record.is_empty():
		return
	level.ai.announce_rumor(event_id, sim.events.text_for(str(record["type"]), record))


func _on_relation_shifted(one: String, two: String, state: Dictionary, better: bool) -> void:
	if sim.active_species.has(one) and sim.active_species.has(two):
		level.ai.say_custom(sim.relations.shift_text(one, two, state, better))


func _on_mood_changed(species: String, text: String) -> void:
	if sim.active_species.has(species):
		level.ai.say_custom(text)


func _on_event_staged(entry: Dictionary) -> void:
	var place: Vector2 = Vector2(float(entry["x"]), float(entry["y"]))
	for id: String in entry["actors"]:
		var guard: Variant = citizens.get(id)
		if is_instance_valid(guard) and not (guard as Guard).is_alert():
			(guard as Guard).investigate(place)


## Las IAs dicen lo que ven, sin explicar la causa. Si nadie mira, se descubrirá después.
func _on_event_happened(record: Dictionary) -> void:
	var at: Vector2 = Vector2(float(record["px"]), float(record["py"]))
	var observe: String = sim.events.catalog[record["type"]]["observe"]
	var seen: bool = level.player.global_position.distance_to(at) <= SEE_RANGE
	if seen and not observe.is_empty():
		level.ai.say_custom(observe)
	if sim.npcs.has(record["actors"][0]):
		_speak(sim.npcs[record["actors"][0]], sim.events.text_for(record["type"], record))
	if record["type"] == "luto":
		_start_mourning(record, at)


func _build_festival_view(added: Array) -> void:
	_decor = FestivalDecor.new()
	level.actors.add_child(_decor)
	_refresh_decor()
	for trace: Dictionary in sim.festivals.traces:
		var item: Interactable = Interactable.new()
		item.setup(ID_TRACE + str(trace["id"]), Interactable.Kind.EVIDENCE, Vector2(float(trace["x"]), float(trace["y"])))
		item.custom_label = tr("LIVE_TRACE_LABEL")
		item.custom_color = FestivalDecor.COLOR_RUIN
		item.reusable = true
		item.activated.connect(level.on_item_activated)
		level.actors.add_child(item)
	if not added.is_empty():
		level.ai.say_custom("%s: %s" % [added[-1]["name"], added[-1]["text"]])
	if sim.festivals.is_running():
		level.ai.say_custom(tr("LIVE_TODAY_FEST") % sim.festivals.current["name"])


func _refresh_decor() -> void:
	var festivals: FestivalSystem = sim.festivals
	_decor.visible = festivals.is_running()
	if festivals.is_running():
		_decor.show_at(festivals.spot, festivals.current["name"], festivals.ruined)


func _read_trace(item: Interactable) -> void:
	for trace: Dictionary in sim.festivals.traces:
		if ID_TRACE + str(trace["id"]) == item.item_id:
			trace["read"] = true
			level.ai.bubble.say("%s: %s" % [trace["name"], trace["text"]], Color.WHITE, 6.0)


func _ask_trace() -> void:
	var trace: Dictionary = sim.festivals.traces[-1]
	dialogue.reply("Eso fue %s. Tú no estabas, claro." % trace["name"])


func _join_festival() -> void:
	sim.festivals.join(sim)
	dialogue.reply(tr("LIVE_JOINED"))


func _do_mission(id: int, action: String) -> void:
	var was: Dictionary = sim.missions._by_id(id)
	var text: String = sim.missions.perform(sim, id, action)
	if action == "entregar":
		level.reward_piece()
	if was["state"] == "cerrada":
		_remove_mission_item(ID_LOST + str(id))
	if action == "bronca" and _is_between_species(was):
		provoke_battle(text)
		return
	if action == "luchar" and was["stage"] == "en_batalla":
		var speaker: NpcState = dialogue.npc
		dialogue.close()
		say_from(speaker, text)
		return
	dialogue.reply(text)


func _is_between_species(mission: Dictionary) -> bool:
	var teller: NpcState = sim.npcs[mission["teller"]]
	var target: NpcState = sim.npcs[mission["target"]]
	return teller.species != target.species


## Malmeter entre razas acaba a golpes: estalla la batalla entre los dos bandos.
func provoke_battle(text: String) -> void:
	var speaker: NpcState = dialogue.npc
	dialogue.close()
	say_from(speaker, text)
	if level.battles != null:
		level.battles.begin()


func _launch_mission_battle(mission_id: int, side: String) -> bool:
	if not level.battles.begin_joined(side):
		return false
	_battle_mission = mission_id
	return true


## Las batallas que no vienen de una misión no cierran ninguna.
func _on_battle_finished(winner: String) -> void:
	for species: String in level.battles.species:
		if not winner.is_empty():
			sim.moods.begin("batalla_ganada" if species == winner else "batalla_perdida", species)
	if _battle_mission < 0:
		return
	var mission: Dictionary = sim.missions._by_id(_battle_mission)
	var text: String = sim.missions.on_battle_ended(sim, _battle_mission, winner)
	_battle_mission = -1
	if text.is_empty():
		return
	level.ai.say_custom(text)
	if mission["result"] == "victoria_batalla":
		var info: Dictionary = sim.missions.templates["batalla"]
		var piece: BodyPiece = level.reward_battle_piece(winner)
		level.show_notice(str(info["prize_full"]) if piece == null else str(info["prize"]) % piece.label)


func _on_mission_changed(mission: Dictionary) -> void:
	if mission["stage"] == "sin_contar" and mission["state"] == "abierta":
		_show_mission_item(mission)
		var teller: NpcState = sim.npcs[mission["teller"]]
		if teller.pos.distance_to(level.player.global_position) <= SEE_RANGE:
			level.ai.say_custom(sim.missions.hint(mission))
	if mission["state"] == "cerrada":
		_remove_mission_item(ID_LOST + str(int(mission["id"])))


func _show_mission_item(mission: Dictionary) -> void:
	if mission["template"] != "pertenencia" or mission["stage"] == "recogido":
		return
	var id: String = ID_LOST + str(int(mission["id"]))
	if _mission_items.has(id):
		return
	var item: Interactable = Interactable.new()
	item.setup(id, Interactable.Kind.EVIDENCE, _nearest_open(Vector2(float(mission["x"]), float(mission["y"]))))
	item.custom_label = sim.missions.templates["pertenencia"]["item"]
	item.custom_color = FestivalDecor.COLOR_LOST
	item.activated.connect(level.on_item_activated)
	level.actors.add_child(item)
	_mission_items[id] = item


func _remove_mission_item(id: String) -> void:
	if _mission_items.has(id):
		(_mission_items[id] as Interactable).queue_free()
		_mission_items.erase(id)


func _check_player_missions() -> void:
	var feet: Vector2 = level.player.global_position
	var mission: Dictionary = sim.missions.player_at(sim, feet)
	if not mission.is_empty():
		level.ai.say_custom(sim.missions.done_text(mission))
		var lore: Array = sim.species_data[(sim.npcs[mission["teller"]] as NpcState).species]["lore"]
		level.ai.say_custom(str((lore[int(mission["id"]) % lore.size()] as Dictionary)["text"]))


## Quien tiene un problema te llama si pasas cerca. No hay marcadores.
func _call_player(delta: float) -> void:
	_call_time -= DIRECT_INTERVAL
	if _call_time > 0.0:
		return
	var _unused: float = delta
	for mission: Dictionary in sim.missions.open_missions():
		var teller: NpcState = sim.npcs[mission["teller"]]
		if mission["stage"] == "sin_contar" and teller.pos.distance_to(level.player.global_position) <= CALL_RANGE:
			_speak(teller, "¡Eh, tú, el de los brazos!")
			_call_time = CALL_INTERVAL
			return


func _on_noise(origin: Vector2, radius: float) -> void:
	if _festival_running() and radius >= FEST_NOISE and origin.distance_to(sim.festivals.spot) <= FEST_RANGE:
		sim.festivals.ruin(sim)
		_refresh_decor()
