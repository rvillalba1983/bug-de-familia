class_name SpeciesMoods
extends RefCounted
## Un suceso gordo cambia el humor de una raza entera durante unos días (P-14, ADR 0115).
## Los días son de calendario: también pasan con el juego cerrado.

## Ha empezado o se ha acabado un humor, con lo que dicen las IAs.
signal changed(species: String, text: String)

const PATH: String = "res://data/world/moods.json"
const SECONDS_PER_DAY: int = 86400
const INTERVAL: int = 3
const ANGRY: String = "rabia"
const KILL: String = "el_sobrante_mata"
const SLAUGHTER: String = "matanza"
## Cuántos de los suyos en cuánto tiempo jugado para que te cojan miedo. Provisional.
const SLAUGHTER_KILLS: int = 3
const SLAUGHTER_WINDOW: float = 600.0

static var _data: Dictionary = {}

## Por raza: {mood, until, fact}.
var current: Dictionary = {}


func _init() -> void:
	if _data.is_empty():
		_data = DataFile.load_dictionary(PATH)


func restore(data: Dictionary) -> void:
	current = data


func mood_of(species: String) -> String:
	return str(current[species]["mood"]) if current.has(species) else ""


## Cómo se nota al pasear: paso, gestos, si salen de casa y si se reúnen. Vacío si nada.
func effects_of(species: String) -> Dictionary:
	return _data["moods"][mood_of(species)] if current.has(species) else {}


func greetings(species: String) -> Array:
	return _data["greet"].get(species, {}).get(mood_of(species), []) if current.has(species) else []


## Por qué están así, contado por uno de ellos.
func reason(species: String) -> String:
	return str(effects_of(species)["why"]).format({"hecho": current[species]["fact"]})


func announcement(species: String) -> String:
	return str(effects_of(species)["announce"]).format({"raza": SpeciesCatalog.with_article(species)})


func on_event(sim: WorldSim, record: Dictionary) -> void:
	var type: String = record["type"]
	var fact: String = sim.events.text_for(type, record)
	if type == KILL and _is_slaughter(sim, record):
		begin(SLAUGHTER, (sim.npcs[record["actors"][1]] as NpcState).species)
	if not _data["events"].has(type):
		return
	for species: String in _affected(sim, str(_data["events"][type]["who"]), record["actors"]):
		begin(type, species, fact)


## `fact` es lo que pasó, dicho en una frase; lo que no es del catálogo ya trae la suya.
func begin(type: String, species: String, fact: String = "") -> void:
	var spec: Dictionary = _data["events"][type]
	var before: String = mood_of(species)
	current[species] = {
		"mood": spec["mood"], "until": WorldCalendar.now_local() + int(spec["days"]) * SECONDS_PER_DAY,
		"fact": _data["facts"].get(type, "") if fact.is_empty() else fact.left(1).to_upper() + fact.substr(1),
	}
	if before != str(spec["mood"]):
		changed.emit(species, announcement(species))


## Mantiene lo que sienten y retira lo que ya ha pasado.
func step(sim: WorldSim) -> void:
	if current.is_empty():
		return
	var now: int = WorldCalendar.now_local()
	for species: String in current.keys():
		if int(current[species]["until"]) <= now:
			var text: String = str(effects_of(species)["over"]).format({"raza": SpeciesCatalog.with_article(species)})
			current.erase(species)
			changed.emit(species, text)
			continue
		var floor_of: Dictionary = effects_of(species)["feel"]
		for npc: NpcState in sim.alive_of(species):
			for key: String in floor_of:
				npc.emotions[key] = maxf(npc.emotion(key), float(floor_of[key]))


func _affected(sim: WorldSim, who: String, actors: Array) -> Array[String]:
	var result: Array[String] = []
	match who:
		"all":
			result.assign(sim.active_species)
		"host":
			result.append(str(sim.festivals.current.get("host", "")))
		"actors":
			for id: String in actors:
				if sim.npcs.has(id) and not result.has(sim.npcs[id].species):
					result.append(sim.npcs[id].species)
		_:
			result.append(who)
	return result.filter(func(species: String) -> bool: return sim.active_species.has(species))


func _is_slaughter(sim: WorldSim, last: Dictionary) -> bool:
	if not sim.npcs.has(last["actors"][1]):
		return false
	var species: String = sim.npcs[last["actors"][1]].species
	var count: int = 0
	for index: int in range(sim.truth.records.size() - 1, -1, -1):
		var record: Dictionary = sim.truth.records[index]
		if sim.elapsed - float(record["time"]) > SLAUGHTER_WINDOW:
			break
		if record["type"] == KILL and sim.npcs.has(record["actors"][1]) and sim.npcs[record["actors"][1]].species == species:
			count += 1
	return count >= SLAUGHTER_KILLS
