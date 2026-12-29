class_name ZoneManager
extends Node
## Gestor multi-zona (ADR 0027): carga la zona actual, simula las demás y
## conserva su estado entre visitas.

signal transition_started(from_zone: String, to_zone: String)
signal transition_finished(zone_id: String)
signal zone_loaded(zone_id: String)
## Una zona vecina se ha oído por rumor y ya es destino de viaje rápido.
signal zone_rumored(zone_id: String)
## P-59: un grupo de NPCs ha cambiado de zona (población estadística).
signal population_migrated(
	zone_id: String, zone_name: String, species: String, species_name: String, delta: int
)

const DESPLEGUE_CERO_SCENE: String = "res://scenes/despliegue_cero/despliegue_cero_zone.tscn"
const ZONE_SCENE: String = "res://scenes/zones/zone.tscn"
## Tiempo mínimo de carga entre zonas (decisión 2).
const MIN_TRANSITION: float = 5.0
## Provisional: segundos de mundo por salto en viaje rápido.
const TRAVEL_SECONDS_PER_HOP: float = 60.0
## Provisional: individuos por segundo que una zona estadística se acerca a su objetivo.
const STATISTICAL_RATE: float = 0.05
## Turnos en que se reparten las zonas vecinas dentro de cada segundo.
const SIM_TURNS: int = 5

var registry: ZoneRegistry = ZoneRegistry.load_default()
var host: Node = null
var current_zone: ZoneBase = null
var current_id: String = ""
var records: Dictionary = {}
var world_seconds: float = 0.0
## Cambios permanentes entre zonas (puentes rotos, misiones cerradas, etc.).
var persistent_changes: Dictionary = {}
## Datos globales del protagonista: cuerpo, semilla y muerte. Las zonas no los pisan.
var profile: Dictionary = {}
## Las pruebas lo bajan a 0 para no esperar. En partida vale MIN_TRANSITION.
var min_transition: float = MIN_TRANSITION
## Las pruebas pueden sustituir la fábrica por una escena mínima.
var zone_factory: Callable = Callable()

var loading: bool = false
var transition_target: String = ""
var transition_elapsed: float = 0.0

## Grupos que viajan entre zonas (ADR 0062).
var wanderers: Wanderers = Wanderers.new()
var pursuer: Pursuer = Pursuer.new()
## Lo que ha hecho el protagonista en toda la partida (ADR 0073).
var deeds: Deeds = Deeds.new()
## El periódico: última edición y lo que ya ha contado (ADR 0078).
var press: Press = Press.new()
## Pistas abiertas de los recuerdos de las piezas (ADR 0076).
var memory_leads: Array = []
## Rarezas de la partida: sombra, culto, vecino enterado y bichito (ADR 0080 a 0083).
var oddities: Dictionary = {}
## Guerras entre zonas vecinas (ADR 0064).
var wars: ZoneWars = ZoneWars.new()

var _sims: Dictionary = {}
## Fracción de persona pendiente de mudarse, por zona y raza.
var _moving: Dictionary = {}
## Con qué se reparten las zonas; 0 en las partidas anteriores al reparto (ADR 0063).
var layout_seed: int = 0

var _saved_wanderers: Dictionary = {}
var _saved_wars: Dictionary = {}


func setup(zone_host: Node) -> void:
	host = zone_host
	## La transición depende del temporizador de `_process`; si el árbol está
	## pausado, la pantalla de carga se quedaría visible para siempre (pantalla
	## gris). Se fuerza a que procese siempre.
	process_mode = Node.PROCESS_MODE_ALWAYS


## Carga la zona guardada o la de inicio. Devuelve si se ha montado.
func start(start_zone_id: String = "despliegue_cero") -> bool:
	var loaded: Dictionary = SaveSystem.read()
	if loaded["status"] == SaveSystem.Status.OK:
		_restore(loaded["data"])
	if profile.is_empty():
		profile = {
			"body": {},
			"seed": Sandbox.forced_seed if Sandbox.forced_seed >= 0 else randi(),
			"dead": false,
		}
		layout_seed = LevelSaveState.layout_seed(profile["seed"])
	wanderers.setup(registry.graph, is_passage_cut, hash("errantes_%d_%d" % [int(profile["seed"]), int(world_seconds)]))
	wanderers.restore(_saved_wanderers)
	wars.setup(registry, is_passage_cut, _people_in, hash("guerras_%d" % int(profile["seed"])))
	wars.restore(_saved_wars)
	wars.resolved.connect(_on_war_resolved)
	var target: String = current_id if not current_id.is_empty() else start_zone_id
	if not registry.has(target):
		push_error("ZoneManager: la zona de inicio «%s» no existe" % target)
		return false
	var result: bool = _load_zone(target, "")
	if result:
		autosave()
	return result


func _process(delta: float) -> void:
	# Con el juego en pausa, por ejemplo hablando, el mundo entero espera.
	if loading or not get_tree().paused:
		_advance_world(delta)
		world_seconds += delta
	if not loading and not get_tree().paused:
		wanderers.advance(delta)
		pursuer.advance(delta)
		wars.advance(delta, current_id)
	if not loading:
		return
	transition_elapsed += delta
	if transition_elapsed >= min_transition:
		_complete_transition()


## Cruza a otra zona con pantalla de carga. Falso si no es posible.
func enter(zone_id: String) -> bool:
	if loading or zone_id == current_id or not registry.has(zone_id):
		return false
	transition_target = zone_id
	transition_elapsed = 0.0
	loading = true
	if current_zone != null:
		current_zone.freeze_player(true)
	transition_started.emit(current_id, zone_id)
	if min_transition <= 0.0:
		_complete_transition()
	return true


## Zonas a las que se puede viajar desde un punto de guardado.
func travel_destinations() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for zone_id: String in registry.ids():
		if not can_fast_travel(zone_id):
			continue
		var zone: ZoneDefinition = registry.zone(zone_id)
		result.append({
			"id": zone_id,
			"name": zone.display_name,
			"hops": int(registry.graph.hops(current_id, zone_id)),
		})
	result.sort_custom(_by_distance)
	return result


func _by_distance(a: Dictionary, b: Dictionary) -> bool:
	if int(a["hops"]) != int(b["hops"]):
		return int(a["hops"]) < int(b["hops"])
	return str(a["name"]) < str(b["name"])


func can_fast_travel(zone_id: String) -> bool:
	if loading or not registry.has(zone_id) or zone_id == current_id:
		return false
	var record: ZoneRecord = records.get(zone_id) as ZoneRecord
	if record == null or not record.is_known():
		return false
	if registry.graph.hops(current_id, zone_id) < 1:
		return false
	return current_zone == null or not current_zone.is_in_combat()


## El tiempo del mundo avanza y las demás zonas se simulan durante el viaje.
func fast_travel(zone_id: String) -> bool:
	if not can_fast_travel(zone_id):
		return false
	var hops: int = int(registry.graph.hops(current_id, zone_id))
	var seconds: float = TRAVEL_SECONDS_PER_HOP * float(hops)
	_advance_world(seconds)
	wanderers.advance(seconds)
	wars.advance(seconds, zone_id)
	_persist_sims()
	world_seconds += seconds
	## P-14/P-02: el viaje rápido cuesta desgaste de piernas y tokens de las
	## IAs activas, conforme a la decisión del director.
	if current_zone != null:
		_apply_travel_cost(current_zone, hops)
	zone_loaded.connect(_on_travel_arrived, CONNECT_ONE_SHOT)
	return enter(zone_id)


func _on_travel_arrived(_zone_id: String) -> void:
	if current_zone != null and current_zone.protagonist != null:
		current_zone.protagonist.comment("fast_travel", ProtagonistVoice.LONG_COOLDOWN)


static func _apply_travel_cost(zone: ZoneBase, hops: int) -> void:
	if zone.player != null and zone.player.body != null:
		zone.player.body.wear_legs(64.0 * float(hops))
	if zone.ai != null and zone.ai.team != null:
		for id: String in zone.ai.team.active.duplicate():
			zone.ai.team.spend(id, zone.rng)


func refresh_levels() -> void:
	for zone_id: String in registry.ids():
		var record: ZoneRecord = _record(zone_id)
		if zone_id == current_id:
			record.level = ZoneRecord.Level.FULL
		elif record.rumored and not record.visited:
			## Oída pero no pisada: no tiene simulación individual que sostener.
			record.level = ZoneRecord.Level.STATISTICAL
		elif registry.graph.neighbours(current_id).has(zone_id):
			record.level = ZoneRecord.Level.SIMPLIFIED
		else:
			record.level = ZoneRecord.Level.STATISTICAL


func level_of(zone_id: String) -> int:
	return _record(zone_id).level


## Un paso hundido corta los dos lados, lo haya provocado la zona que lo haya provocado.
func is_passage_cut(zone_id: String, other_id: String) -> bool:
	return _has_cut(zone_id, other_id) or _has_cut(other_id, zone_id)


func _has_cut(zone_id: String, to_zone: String) -> bool:
	var record: ZoneRecord = records.get(zone_id) as ZoneRecord
	if record == null or not registry.has(zone_id):
		return false
	for entry: Dictionary in registry.zone(zone_id).data.get("changes", []):
		if entry["kind"] == ZoneChanges.CUT and entry["to"] == to_zone and record.changes.has(entry["id"]):
			return true
	return false


func is_known(zone_id: String) -> bool:
	var record: ZoneRecord = records.get(zone_id) as ZoneRecord
	return record != null and record.is_known()


## Oír hablar de una zona la hace conocida y simulable en nivel estadístico.
## Idempotente: no altera una zona ya visitada ni la zona actual.
func hear_about_zone(zone_id: String) -> bool:
	if loading or zone_id == current_id or not registry.has(zone_id):
		return false
	if is_known(zone_id):
		return false
	var record: ZoneRecord = _record(zone_id)
	record.mark_rumored()
	record.level = ZoneRecord.Level.STATISTICAL
	if record.population.is_empty():
		var limits: Dictionary = definition_of(zone_id).population()
		for species_id: String in limits:
			var initial: int = int((limits[species_id] as Dictionary).get("start", 0))
			record.population[species_id] = initial
	zone_rumored.emit(zone_id)
	autosave()
	return true


## Guarda la zona actual y el estado de todas las zonas conocidas.
func autosave() -> bool:
	if current_zone == null:
		return false
	_capture_current()
	_persist_sims()
	var record: ZoneRecord = _record(current_id)
	var payload: Dictionary = record.level_state.duplicate(true)
	payload["body"] = profile.get("body", payload.get("body", {}))
	payload["seed"] = int(profile.get("seed", payload.get("seed", 0)))
	payload["dead"] = bool(profile.get("dead", payload.get("dead", false)))
	payload["world_zones"] = {"current": current_id, "records": record_dicts()}
	payload["world_seconds"] = world_seconds
	payload["persistent_changes"] = persistent_changes
	payload["layout_seed"] = layout_seed
	payload["wanderers"] = wanderers.to_dict()
	payload["wars"] = wars.to_dict()
	payload["pursuer"] = pursuer.to_dict()
	payload["deeds"] = deeds.to_dict()
	payload["memory_leads"] = memory_leads
	payload["oddities"] = oddities
	payload["press"] = press.to_dict()
	return SaveSystem.write(payload)


func record_dicts() -> Dictionary:
	var result: Dictionary = {}
	for zone_id: String in registry.ids():
		var record: ZoneRecord = records.get(zone_id) as ZoneRecord
		if record == null:
			continue
		if not record.is_known() and record.level_state.is_empty() and record.world.is_empty():
			continue
		result[zone_id] = record.to_dict()
	return result


func _load_zone(zone_id: String, from_zone: String) -> bool:
	if host == null:
		push_error("ZoneManager: falta setup(host) antes de cargar «%s»" % zone_id)
		return false
	var zone_definition: ZoneDefinition = definition_of(zone_id)
	if zone_definition == null:
		push_error("ZoneManager: no existe la zona «%s»" % zone_id)
		return false
	var record: ZoneRecord = _record(zone_id)
	_persist_sim(zone_id)
	_sims.erase(zone_id)
	Sandbox.pending_save = _zone_state(zone_id, record, zone_definition)
	var zone: ZoneBase = _factory(zone_id)
	if zone == null:
		Sandbox.pending_save = {}
		push_error("ZoneManager: no se pudo instanciar la zona «%s»" % zone_id)
		return false
	_ensure_layout(record, zone_definition)
	zone.layout = record.layout
	zone.set_definition(ZoneVariation.apply_to_zone(zone_definition, record.layout))
	zone.zone_manager = self
	zone.world_mode = true
	host.add_child(zone)
	Sandbox.pending_save = {}
	current_zone = zone
	current_id = zone_id
	record.mark_visited(WorldCalendar.today())
	record.visited = true
	zone.transition_requested.connect(_on_transition_requested)
	zone.after_enter(from_zone)
	if zone.ai != null and not population_migrated.is_connected(zone.ai.announce_migration):
		population_migrated.connect(zone.ai.announce_migration)
	refresh_levels()
	if record.population.is_empty():
		record.population = zone.population_counts()
	zone_loaded.emit(zone_id)
	return true


## Sortea el reparto la primera vez que se pisa la zona. Las partidas de antes no cambian,
## salvo que la zona estrene plano: los puntos del reparto viejo ya no valen (ADR 0106).
func _ensure_layout(record: ZoneRecord, zone_definition: ZoneDefinition) -> void:
	var has_new_plan: bool = int(record.layout.get("plan", 1)) != int(zone_definition.data.get("plan", 1))
	if layout_seed == 0 or not (record.layout.is_empty() or has_new_plan):
		return
	var case_path: String = zone_definition.data.get("case", "")
	var case_data: Dictionary = {} if case_path.is_empty() else DataFile.load_dictionary(case_path)
	record.layout = ZoneVariation.generate(zone_definition, case_data, layout_seed)


func _factory(zone_id: String) -> ZoneBase:
	if zone_factory.is_valid():
		return zone_factory.call(zone_id) as ZoneBase
	var path: String = DESPLEGUE_CERO_SCENE if zone_id == "despliegue_cero" else ZONE_SCENE
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return null
	return packed.instantiate() as ZoneBase


func _on_transition_requested(to_zone: String) -> void:
	enter.call_deferred(to_zone)


func _complete_transition() -> void:
	var from_zone: String = current_id
	var target: String = transition_target
	_capture_current()
	_persist_sims()
	if current_zone != null:
		host.remove_child(current_zone)
		current_zone.queue_free()
		current_zone = null
	loading = false
	transition_elapsed = 0.0
	transition_target = ""
	var moved: bool = _load_zone(target, from_zone)
	if not moved:
		push_warning("ZoneManager: no se pudo cargar «%s»; intento volver a «%s»" % [target, from_zone])
		moved = _load_zone(from_zone, "")
	if not moved:
		push_error("ZoneManager: no se pudo montar ni la zona destino ni la de origen («%s»)" % from_zone)
	transition_finished.emit(current_id)
	refresh_levels()
	autosave()


func _capture_current() -> void:
	if current_zone == null:
		return
	var record: ZoneRecord = _record(current_id)
	record.level_state = current_zone.snapshot()
	record.world = record.level_state.get("world", {})
	record.population = ZoneRecord.counts_from_world(record.world)
	record.visited = true
	record.last_seen_day = WorldCalendar.today()
	record.changes = record.level_state.get("changes", {})
	profile["body"] = record.level_state.get("body", {})
	profile["seed"] = int(record.level_state.get("seed", 0))
	profile["dead"] = bool(record.level_state.get("dead", false))


func _restore(data: Dictionary) -> void:
	world_seconds = float(data.get("world_seconds", 0.0))
	layout_seed = int(data.get("layout_seed", 0))
	_saved_wanderers = data.get("wanderers", {})
	_saved_wars = data.get("wars", {})
	pursuer.restore(data.get("pursuer", {}))
	deeds.restore(data.get("deeds", {}))
	memory_leads = data.get("memory_leads", [])
	oddities = data.get("oddities", {})
	press.restore(data.get("press", {}))
	profile = {
		"body": data.get("body", {}),
		"seed": int(data.get("seed", 0)),
		"dead": bool(data.get("dead", false)),
	}
	var zones: Dictionary = data.get("world_zones", {})
	if zones.is_empty():
		## Partida de la despliegue cero de antes del gestor multi-zona.
		var record: ZoneRecord = _record("despliegue_cero")
		record.level_state = data
		record.visited = true
		record.last_seen_day = WorldCalendar.today()
		current_id = "despliegue_cero"
		return
	current_id = SaveSystem.migrate_zone_id(str(zones.get("current", "")))
	var stored: Dictionary = zones.get("records", {})
	for zone_id: Variant in stored:
		var entry: Dictionary = stored[zone_id]
		var migrated: String = SaveSystem.migrate_zone_id(str(zone_id))
		var record: ZoneRecord = ZoneRecord.from_dict(entry)
		record.zone_id = migrated
		records[migrated] = record
		if persistent_changes and migrated in persistent_changes:
			record.changes = persistent_changes[migrated]
			var merged_changes: Dictionary = persistent_changes[migrated].duplicate()
			for clave in record.changes.keys():
				merged_changes[clave] = record.changes[clave]
			persistent_changes[migrated] = merged_changes


func _record(zone_id: String) -> ZoneRecord:
	var record: ZoneRecord = records.get(zone_id) as ZoneRecord
	if record == null:
		record = ZoneRecord.create(zone_id)
		records[zone_id] = record
	return record


## Guardado que recibe la escena: cuerpo global y estado propio de la zona.
## Si un objeto de esa zona ya se ha usado o recogido.
func has_used(zone_id: String, item_id: String) -> bool:
	return (_record(zone_id).level_state.get("used", []) as Array).has(item_id)


func _zone_state(zone_id: String, record: ZoneRecord, zone: ZoneDefinition) -> Dictionary:
	var state: Dictionary
	if record.level_state.is_empty():
		state = LevelSaveState.fresh(zone.start(), _zone_seed(zone_id), _profile_body())
	else:
		state = record.level_state.duplicate(true)
	# Lo que ha pasado en la zona mientras no estabas.
	if not record.world.is_empty():
		state["world"] = record.world.duplicate(true)
	state["body"] = profile.get("body", state.get("body", {}))
	state["dead"] = bool(profile.get("dead", state.get("dead", false)))
	return state


func _profile_body() -> ModularBody:
	var body: ModularBody = ModularBody.from_dict(profile.get("body", {}))
	if body == null:
		body = Sandbox.default_body()
	return body


## Semilla estable por zona, derivada de la semilla global de la partida.
func _zone_seed(zone_id: String) -> int:
	var base: int = int(profile.get("seed", 0))
	if zone_id == "despliegue_cero":
		return base
	return hash("zona_%s_%d" % [zone_id, base])


func _advance_world(seconds: float) -> void:
	for zone_id: String in registry.ids():
		if zone_id == current_id:
			continue
		var record: ZoneRecord = records.get(zone_id) as ZoneRecord
		if record == null or not record.is_known():
			continue
		if record.level == ZoneRecord.Level.SIMPLIFIED:
			_tick_simplified(record, seconds)
		elif record.level == ZoneRecord.Level.STATISTICAL:
			_advance_statistical(record, seconds)


func _tick_simplified(record: ZoneRecord, seconds: float) -> void:
	var sim: WorldSim = _sims.get(record.zone_id) as WorldSim
	if sim == null:
		var zone: ZoneDefinition = definition_of(record.zone_id)
		if zone == null or zone.species().is_empty():
			return
		sim = WorldSim.new()
		_configure_sim(sim, zone)
		sim.start(0, record.world)
		# Las vecinas no dan su paso en el mismo fotograma (ADR 0067).
		sim.stagger(float(_sims.size() % SIM_TURNS) / float(SIM_TURNS))
		_sims[record.zone_id] = sim
		record.population = ZoneRecord.aggregate(sim)
	if sim.tick(seconds):
		record.population = ZoneRecord.aggregate(sim)


func _configure_sim(sim: WorldSim, zone: ZoneDefinition) -> void:
	var active: Array[String] = zone.active_species()
	sim.active_species = active
	sim.species_declared = true
	sim.species_limits = zone.population()
	sim.places = zone.places()
	for species_id: String in active:
		sim.spawn_areas[species_id] = zone.home_area(species_id)
		sim.gates[species_id] = zone.home_gate(species_id)
	sim.open_spots = zone.points("open_spots") if zone.has("open_spots") else [zone.start()]


func _advance_statistical(record: ZoneRecord, seconds: float) -> void:
	var zone: ZoneDefinition = definition_of(record.zone_id)
	if zone == null:
		return
	for species_id: String in zone.species():
		var limits: Dictionary = zone.population().get(species_id, {})
		if limits.is_empty():
			continue
		var count: float = float(record.population.get(species_id, int(limits.get("start", 0))))
		var target: float = float(limits.get("target", count))
		var maximum: int = int(limits.get("max", int(maxf(count, target))))
		# Se mueven personas enteras: lo que sobra se guarda para la próxima vez.
		var key: String = "%s/%s" % [record.zone_id, species_id]
		var due: float = float(_moving.get(key, 0.0)) + STATISTICAL_RATE * seconds
		var before: int = int(round(count))
		var after: int = clampi(int(move_toward(count, target, floorf(due))), 0, maximum)
		_moving[key] = due - floorf(due)
		record.population[species_id] = after
		if after != before:
			## P-59: la diferencia es el grupo que entra o sale de la zona.
			population_migrated.emit(
				record.zone_id, zone.display_name, species_id,
				SpeciesCatalog.plural(species_id), after - before
			)


## La zona con la población que le haya dejado una guerra.
func definition_of(zone_id: String) -> ZoneDefinition:
	var zone: ZoneDefinition = registry.zone(zone_id)
	var record: ZoneRecord = records.get(zone_id) as ZoneRecord
	if zone == null or record == null or record.people_rules.is_empty():
		return zone
	return zone.with_population(record.people_rules)


func _people_in(zone_id: String, race: String) -> int:
	if zone_id == current_id and current_zone != null:
		return int(current_zone.population_counts().get(race, 0))
	var limits: Dictionary = definition_of(zone_id).population().get(race, {})
	var record: ZoneRecord = records.get(zone_id) as ZoneRecord
	if record == null or record.population.is_empty():
		return int(limits.get("start", 0))
	return int(record.population.get(race, 0))


## El que gana se queda la zona, los vencidos se reducen a unos pocos y el resto se refugia
## donde ya vivan los suyos.
func _on_war_resolved(war: Dictionary, won: bool) -> void:
	var target: String = war["to"]
	var loser: String = ZoneWars.side_race(war, ZoneWars.DEFENDER)
	if won:
		var rulers: Dictionary = ZoneWars.RULERS.duplicate()
		var before: Dictionary = definition_of(target).population().get(war["race"], {})
		for key: String in rulers:
			rulers[key] = maxi(rulers[key], int(before.get(key, 0)))
		_record(target).people_rules.merge(
			{war["race"]: rulers, loser: ZoneWars.REMNANT.duplicate()}, true
		)
		_give_refuge(target, loser)
	_apply_people(target, func(sim: WorldSim) -> void: _settle(sim, war["race"], loser, won))


func _give_refuge(from: String, race: String) -> void:
	for zone_id: String in registry.graph.neighbours(from):
		if is_passage_cut(from, zone_id) or not registry.zone(zone_id).active_species().has(race):
			continue
		if wars.conquered.has(zone_id):
			continue
		var limits: Dictionary = (definition_of(zone_id).population()[race] as Dictionary).duplicate()
		for key: String in limits:
			limits[key] = mini(int(limits[key]) + ZoneWars.REFUGEES, SpeciesCatalog.most(race))
		_record(zone_id).people_rules[race] = limits
		_apply_people(zone_id, Callable())
		return


## Cambia la población de una zona, esté montada, simulada o solo contada.
func _apply_people(zone_id: String, change: Callable) -> void:
	var record: ZoneRecord = _record(zone_id)
	if zone_id == current_id and current_zone != null:
		current_zone.adopt_population(definition_of(zone_id))
		if change.is_valid():
			change.call(current_zone.live_world.sim)
		return
	if record.world.is_empty() and not _sims.has(zone_id):
		if change.is_valid() and record.is_known():
			record.population = {}
			var limits: Dictionary = definition_of(zone_id).population()
			for race: String in limits:
				record.population[race] = int(limits[race]["start"])
		return
	var sim: WorldSim = _sims.get(zone_id) as WorldSim
	if sim == null:
		sim = WorldSim.new()
		_configure_sim(sim, definition_of(zone_id))
		sim.start(0, record.world)
		_sims[zone_id] = sim
	_configure_sim(sim, definition_of(zone_id))
	if change.is_valid():
		change.call(sim)
	_persist_sim(zone_id)


static func _settle(sim: WorldSim, race: String, loser: String, won: bool) -> void:
	var invaders: Array[NpcState] = sim.alive_of(race).filter(
		func(npc: NpcState) -> bool: return npc.origin == ZoneFront.INVADER
	)
	for npc: NpcState in invaders:
		if won:
			npc.origin = "llegado"
		else:
			sim.leave(npc.id)
	if not won:
		sim.missions.step(sim)
		return
	for _index: int in range(sim.limit_of(race, "start") - sim.alive_of(race).size()):
		sim.spawn(race, sim.gates[race], "llegado")
	var losers: Array[NpcState] = sim.alive_of(loser)
	for index: int in range(sim.limit_of(loser, "start"), losers.size()):
		sim.leave(losers[index].id)
	# Los encargos de quien se ha ido se cierran ya, antes de guardar.
	sim.missions.step(sim)


func _persist_sims() -> void:
	for zone_id: String in _sims.keys():
		_persist_sim(zone_id)
		# La que ya no es vecina deja de simularse: guardarla otra vez no cambia nada.
		if _record(zone_id).level != ZoneRecord.Level.SIMPLIFIED:
			_sims.erase(zone_id)


func _persist_sim(zone_id: String) -> void:
	var sim: WorldSim = _sims.get(zone_id) as WorldSim
	if sim == null:
		return
	var record: ZoneRecord = _record(zone_id)
	record.world = sim.to_dict()
	record.population = ZoneRecord.aggregate(sim)
