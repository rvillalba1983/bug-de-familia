class_name WorldSim
extends RefCounted
## Estado lógico del mundo vivo. No conoce nodos: se puede simular y probar sin escena.

signal npc_added(npc: NpcState)
signal npc_died(npc: NpcState)
## Se marcha de la zona por su pie: deja de contar, pero no ha muerto.
signal npc_left(npc: NpcState)
signal event_happened(record: Dictionary)
signal mission_changed(mission: Dictionary)
signal event_staged(entry: Dictionary)
signal rumor_told(teller: String, hearer: String, event_id: int)
## P-59: un rumor acaba de nacer (primer testigo). Lo usan los avisos de las IAs.
signal rumor_born(event_id: int)

const SPECIES_PATH: String = "res://data/world/species.json"
const STEP: float = 1.0
const FORGET_INTERVAL: int = 30
const CALM_PER_STEP: float = 1.5
const TRAIT_SPREAD: float = 30.0
const NAME_TRIES: int = 12
const PLAYER_ID: String = "protagonista"
const SOMEWHERE: String = "las afueras"
## Desde qué relación entre razas te salpica lo que le haces a la otra, y cuánto. Provisional.
const STRONG_BOND: float = 40.0
const ECHO_STANDING: float = 0.4

var calendar: WorldCalendar = WorldCalendar.new()
var truth: TruthLog = TruthLog.new()
var rumors: RumorEngine = RumorEngine.new()
var events: EventSystem = EventSystem.new()
var population: PopulationSystem = PopulationSystem.new()
var missions: MissionSystem = MissionSystem.new()
var festivals: FestivalSystem = FestivalSystem.new()
## El humor de cada raza tras un suceso gordo (P-14, ADR 0115).
var moods: SpeciesMoods = SpeciesMoods.new()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var species_data: Dictionary = {}
var npcs: Dictionary = {}
## Orden de creación: hace la simulación determinista.
var npc_ids: Array = []
var next_npc: int = 1
var group_beliefs: Dictionary = {}
## Cada sociedad recuerda lo que le hizo el protagonista. No hay reputación universal.
var player_standing: Dictionary = {}
## Cómo se lleva cada pareja de razas (ADR 0104). Sale del lore (P-10) y cambia en cada partida.
var relations: SpeciesRelations = SpeciesRelations.new()
## La relación que más pesa en la zona: la de sus rivales o, si no los hay, la peor.
var species_relation: float:
	get:
		var pair: Array[String] = relations.main_pair(active_species)
		return relations.between(pair[0], pair[1])
## Segundos jugados. Con el juego cerrado no avanza.
var elapsed: float = 0.0
var last_seen_day: int = -1
## Sitios con nombre, {name, area}: vale el primero que contenga el punto. Los pone la zona.
var places: Array[Dictionary] = []
## Puntos de la zona donde se puede estar. Los pone la zona.
var spawn_areas: Dictionary = {}
var open_spots: Array[Vector2] = []
var gates: Dictionary = {}
## Especies presentes en esta zona. Vacío: las que tengan un hogar asignado.
var active_species: Array[String] = []
## Si la zona ha declarado sus especies, aunque la lista esté vacía.
var species_declared: bool = false
## Límites declarados por la zona: {especie: {start, target, max}}.
var species_limits: Dictionary = {}

var _accumulated: float = 0.0
var _steps: int = 0


func _init() -> void:
	species_data = JSON.parse_string(FileAccess.get_file_as_string(SPECIES_PATH))


func start(seed_value: int, data: Dictionary) -> void:
	if data.is_empty():
		_generate(seed_value)
		return
	rng.seed = int(data["seed"])
	rng.state = int(str(data["rng_state"]))
	elapsed = float(data["elapsed"])
	last_seen_day = int(data["last_seen_day"])
	next_npc = int(data["next_npc"])
	group_beliefs = data["group_beliefs"]
	player_standing = data["player_standing"]
	relations.restore(data.get("relations", {}))
	# Las partidas de antes del ADR 0104 solo guardaban un número por zona.
	if not data.has("relations"):
		var pair: Array[String] = relations.main_pair(active_species)
		relations.values[SpeciesRelations.key(pair[0], pair[1])] = float(data["species_relation"])
	truth.restore(data["truth"])
	events.restore(data["events"])
	missions.restore(data["missions"])
	moods.restore(data.get("moods", {}))
	festivals.restore(self, data["festivals"])
	for entry: Dictionary in data["npcs"]:
		var npc: NpcState = NpcState.from_dict(entry)
		npcs[npc.id] = npc
		npc_ids.append(npc.id)


## Devuelve si ha dado algún paso.
func tick(delta: float) -> bool:
	_accumulated += delta
	var stepped: bool = _accumulated >= STEP
	while _accumulated >= STEP:
		_accumulated -= STEP
		elapsed += STEP
		_step()
	return stepped


## Adelanta parte del primer paso, para no coincidir con otras simulaciones.
func stagger(fraction: float) -> void:
	_accumulated = STEP * fraction


func alive_of(species: String) -> Array[NpcState]:
	var result: Array[NpcState] = []
	for id: String in npc_ids:
		var npc: NpcState = npcs[id]
		if npc.alive and npc.species == species:
			result.append(npc)
	return result


## Especies que la simulación puebla. Con lista declarada, esa lista; sin ella,
## las que tienen un hogar asignado: una especie sin casa no se puede colocar
## en el mundo, así que no se simula (quedaría amontonada en la esquina).
func species_ids() -> Array[String]:
	if species_declared:
		return active_species
	var result: Array[String] = []
	for species_id: String in species_data.keys():
		if spawn_areas.has(species_id):
			result.append(species_id)
	return result


## Límite de una especie. La zona puede sustituir los valores del catálogo.
func limit_of(species: String, key: String) -> int:
	var limits: Dictionary = species_limits.get(species, {})
	if limits.has(key):
		return int(limits[key])
	var info: Dictionary = species_data.get(species, {})
	return int(info.get(key, 0))


func random_alive(source: RandomNumberGenerator) -> NpcState:
	var pool: Array[NpcState] = []
	for id: String in npc_ids:
		if (npcs[id] as NpcState).alive:
			pool.append(npcs[id])
	return null if pool.is_empty() else pool[source.randi_range(0, pool.size() - 1)]


func place_name(at: Vector2) -> String:
	for place: Dictionary in places:
		if (place["area"] as Rect2).has_point(at):
			return place["name"]
	return SOMEWHERE


## Un sitio cualquiera de la zona, para quien se inventa dónde pasó.
func random_place() -> String:
	return SOMEWHERE if places.is_empty() else str(places[rng.randi_range(0, places.size() - 1)]["name"])


func spawn(species: String, at: Vector2, origin: String) -> NpcState:
	var info: Dictionary = species_data[species]
	var npc: NpcState = NpcState.new()
	npc.id = "npc_%06d" % next_npc
	next_npc += 1
	npc.species = species
	npc.name = _free_name(species, info)
	npc.role = _needed_role(species)
	Gangs.assign(npc)
	npc.origin = origin
	npc.born = elapsed
	npc.pos = at
	_assign_visual_scale(npc)
	for key: String in NpcState.TRAITS:
		npc.personality[key] = snappedf(clampf(50.0 + rng.randfn(0.0, TRAIT_SPREAD), 0.0, 100.0), 0.1)
	var lore: Array = info["lore"]
	for index: int in range(2):
		var fact: int = rng.randi_range(0, lore.size() - 1)
		if not npc.lore.has(fact):
			npc.lore.append(fact)
	npcs[npc.id] = npc
	npc_ids.append(npc.id)
	npc_added.emit(npc)
	return npc


## Tamaño visual provisional: más adultos, niños crecen a los 5 minutos.
func _assign_visual_scale(npc: NpcState) -> void:
	npc.adult_scale = snappedf(rng.randf_range(NpcState.ADULT_SCALE_MIN, NpcState.ADULT_SCALE_MAX), 0.001)
	if rng.randf() < NpcState.ADULT_CHANCE:
		npc.visual_scale = npc.adult_scale
		npc.child_grows_at = -1.0
	else:
		npc.visual_scale = snappedf(rng.randf_range(NpcState.CHILD_SCALE_MIN, NpcState.CHILD_SCALE_MAX), 0.001)
		npc.child_grows_at = elapsed + NpcState.CHILD_DURATION


func kill(npc_id: String) -> void:
	var npc: NpcState = npcs[npc_id]
	if npc.alive:
		npc.alive = false
		npc.activity = "muerto"
		npc_died.emit(npc)


func leave(npc_id: String) -> void:
	var npc: NpcState = npcs[npc_id]
	if npc.alive:
		npc.alive = false
		npc.activity = "marchado"
		npc_left.emit(npc)


func change_standing(species: String, amount: float) -> void:
	player_standing[species] = float(player_standing.get(species, 0.0)) + amount
	# Los amigos de quien ayudas te lo agradecen un poco y sus enemigos te lo guardan.
	for other: String in active_species:
		if other == species:
			continue
		var bond: float = relations.between(species, other)
		if absf(bond) >= STRONG_BOND:
			player_standing[other] = float(player_standing.get(other, 0.0)) + amount * bond / 100.0 * ECHO_STANDING


## La pareja que manda en la zona, para lo que ocurre entre «las dos razas» sin decir cuáles.
func change_species_relation(amount: float) -> void:
	var pair: Array[String] = relations.main_pair(active_species)
	relations.change(pair[0], pair[1], amount)


## Cada cadena de sucesos, solo hasta donde llegó, para el resumen final.
func chain_summaries(limit: int) -> Array[String]:
	var result: Array[String] = []
	for record: Dictionary in truth.records:
		if int(record["cause"]) >= 0 or result.size() >= limit:
			continue
		var steps: Array[String] = [events.text_for(record["type"], record)]
		var current: int = int(record["id"])
		for other: Dictionary in truth.records:
			if int(other["cause"]) == current:
				steps.append(events.text_for(other["type"], other))
				current = int(other["id"])
		if steps.size() > 1:
			result.append(" → ".join(steps))
	return result


func to_dict() -> Dictionary:
	var list: Array = []
	for id: String in npc_ids:
		list.append((npcs[id] as NpcState).to_dict())
	return {
		"seed": rng.seed, "rng_state": str(rng.state), "elapsed": elapsed,
		"last_seen_day": last_seen_day, "next_npc": next_npc, "group_beliefs": group_beliefs,
		"player_standing": player_standing, "species_relation": species_relation, "relations": relations.values,
		"truth": truth.to_list(), "events": events.to_dict(), "missions": missions.to_dict(),
		"festivals": festivals.to_dict(), "moods": moods.current, "npcs": list,
	}


func _generate(seed_value: int) -> void:
	rng.seed = hash("mundo_%d" % seed_value)
	last_seen_day = WorldCalendar.today()
	for species: String in species_ids():
		var area: Rect2 = spawn_areas.get(species, Rect2(0.0, 0.0, 100.0, 100.0))
		for index: int in range(limit_of(species, "start")):
			var at: Vector2 = Vector2(
				rng.randf_range(area.position.x, area.end.x),
				rng.randf_range(area.position.y, area.end.y)
			)
			spawn(species, at, "inicial")


var stabilized: bool = false

func _step() -> void:
	_steps += 1
	# En un bucle: repartir una resta por habitante entre hilos costaba más que hacerla
	# (ADR 0059).
	for id: String in npc_ids:
		(npcs[id] as NpcState).calm_down(CALM_PER_STEP)
	if _steps % SpeciesMoods.INTERVAL == 0:
		moods.step(self)
	if stabilized:
		return
	rumors.step(self)
	events.step(self)
	missions.step(self)
	festivals.update(self)
	if _steps % PopulationSystem.INTERVAL == 0:
		population.step(self)
	if _steps % FORGET_INTERVAL == 0:
		rumors.forget_step(self)
		rumors.drop_old_beliefs(self)
		rumors.update_collective(self)


## Dos vecinos vivos no se llaman igual: agotados los intentos, se numera.
func _free_name(species: String, info: Dictionary) -> String:
	var taken: Dictionary = {}
	for npc: NpcState in alive_of(species):
		taken[npc.name] = true
	var chosen: String = _pick_name(info)
	for _try: int in range(NAME_TRIES):
		if not taken.has(chosen):
			return chosen
		chosen = _pick_name(info)
	var number: int = 2
	while taken.has("%s %s" % [chosen, _roman(number)]):
		number += 1
	return "%s %s" % [chosen, _roman(number)] if taken.has(chosen) else chosen


static func _roman(number: int) -> String:
	return ["II", "III", "IV", "V"][number - 2] if number <= 5 else str(number)


func _pick_name(info: Dictionary) -> String:
	var first: Array = info["names"]
	var last: Array = info["surnames"]
	return "%s %s" % [first[rng.randi_range(0, first.size() - 1)], last[rng.randi_range(0, last.size() - 1)]]


## El rol es fijo y se asigna al nacer según lo que necesite su grupo.
func _needed_role(species: String) -> String:
	var roles: Array = species_data[species]["roles"]
	var counts: Dictionary = {}
	for npc: NpcState in alive_of(species):
		counts[npc.role] = int(counts.get(npc.role, 0)) + 1
	var best: String = roles[0]
	for role: String in roles:
		if int(counts.get(role, 0)) < int(counts.get(best, 0)):
			best = role
	return best
