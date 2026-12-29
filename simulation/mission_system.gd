class_name MissionSystem
extends RefCounted
## Misiones emergentes: nacen de sucesos, sin lista ni marcadores (P-11).

const PATH: String = "res://data/world/missions.json"
const BATTLES_PATH: String = "res://data/combat/battles.json"
const MAX_ACTIVE: int = 2
const REACH_RANGE: float = 140.0
const ITEM_OFFSET: Vector2 = Vector2(90.0, 40.0)

var templates: Dictionary = {}
var battle_catalog: Dictionary = {}
## Lo pone la escena (LiveWorld) donde hay batallas visibles: recibe el id de la misión y la
## especie apoyada, y devuelve si la batalla ha empezado. Sin él no nacen misiones de batalla.
var battle_launcher: Callable = Callable()
var missions: Array = []
var next_id: int = 1


func _init() -> void:
	templates = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	var battles_data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(BATTLES_PATH)) as Dictionary
	for entry: Dictionary in battles_data.get("battles", []):
		battle_catalog[str(entry["id"])] = entry


func open_missions() -> Array:
	return missions.filter(func(m: Dictionary) -> bool: return m["state"] == "abierta")


func on_event(sim: WorldSim, record: Dictionary) -> void:
	var spec: Dictionary = sim.events.catalog[record["type"]]
	if not spec.has("mission") or open_missions().size() >= MAX_ACTIVE:
		return
	var actors: Array = record["actors"]
	if not _is_alive(sim, actors[0]) or str(record["victim"]) == actors[0]:
		return
	var template: String = spec["mission"]
	var mission: Dictionary = {
		"id": next_id, "template": template, "event": int(record["id"]), "teller": actors[0],
		"target": actors[1] if actors.size() > 1 else "", "stage": "sin_contar", "state": "abierta",
		"deadline": sim.elapsed + float(templates[template]["deadline"]), "result": "",
		"x": float(record["px"]) + ITEM_OFFSET.x, "y": float(record["py"]) + ITEM_OFFSET.y,
		"a": record["a"], "b": record["b"], "thing": record["x"], "where": record["where"],
	}
	if template == "recado" and not _is_alive(sim, mission["target"]):
		return
	if template == "batalla" and not _battle_link(sim, mission):
		return
	next_id += 1
	missions.append(mission)
	sim.mission_changed.emit(mission)


func step(sim: WorldSim) -> void:
	for mission: Dictionary in open_missions():
		var teller_alive: bool = _is_alive(sim, mission["teller"])
		## El narrador pelea en su propia batalla: si cae, la misión espera al resultado.
		if not teller_alive and mission["stage"] != "en_batalla":
			_finish(sim, mission, "sin_nadie")
		elif sim.elapsed >= float(mission["deadline"]):
			_finish(sim, mission, "ignorada")
			if not teller_alive:
				continue
			var teller: NpcState = sim.npcs[mission["teller"]]
			sim.events.report(sim, "oportunidad_perdida", teller.id, "", teller.pos)


func hint(mission: Dictionary) -> String:
	return templates[mission["template"]]["hint"]


## Opciones de conversación según el estado de cada misión. Cada una es [texto, id, acción].
func options_for(npc: NpcState) -> Array:
	var result: Array = []
	for mission: Dictionary in open_missions():
		var info: Dictionary = templates[mission["template"]]
		if mission["teller"] == npc.id and mission["stage"] == "sin_contar":
			result.append([info["ask"], int(mission["id"]), "contar"])
		elif mission["teller"] == npc.id and mission["stage"] == "recogido":
			result.append([info["deliver"], int(mission["id"]), "entregar"])
		elif mission["teller"] == npc.id and mission["stage"] == "contada" \
				and mission["template"] == "batalla" and battle_launcher.is_valid():
			result.append([info["fight"], int(mission["id"]), "luchar"])
		elif mission["target"] == npc.id and mission["stage"] == "contada":
			if mission["template"] == "recado":
				result.append([_fill(info["peace"], mission), int(mission["id"]), "paz"])
				result.append([_fill(info["war"], mission), int(mission["id"]), "bronca"])
	return result


## Devuelve lo que responde el personaje.
func perform(sim: WorldSim, id: int, action: String) -> String:
	var mission: Dictionary = _by_id(id)
	var info: Dictionary = templates[mission["template"]]
	match action:
		"contar":
			mission["stage"] = "contada"
			return _fill(info["told"], mission)
		"entregar":
			_finish(sim, mission, "devuelto")
			sim.change_standing((sim.npcs[mission["teller"]] as NpcState).species, 3.0)
			return _fill(info["done"], mission)
		"paz":
			_relate(sim, mission, 12.0)
			_finish(sim, mission, "paz")
			return _fill(info["peace_done"], mission)
		"bronca":
			_relate(sim, mission, -20.0)
			_finish(sim, mission, "bronca")
			return _fill(info["war_done"], mission)
		"luchar":
			return _start_battle(mission, info)
	return ""


## Enlaza la misión con su batalla: solo donde puede haberla y si el narrador es de una
## facción en liza.
func _battle_link(sim: WorldSim, mission: Dictionary) -> bool:
	if not battle_launcher.is_valid():
		return false
	if not sim.npcs.has(mission["target"]):
		return false
	var teller: NpcState = sim.npcs[mission["teller"]]
	var battle_id: String = _battle_between(
		teller.species, (sim.npcs[mission["target"]] as NpcState).species)
	if battle_id.is_empty():
		return false
	mission["battle_id"] = battle_id
	mission["supported_faction"] = teller.species
	return true


## Batalla del catálogo entre esas dos razas, en cualquier orden; vacío si no la hay.
func _battle_between(one: String, other: String) -> String:
	for battle_id: String in battle_catalog:
		var entry: Dictionary = battle_catalog[battle_id]
		var factions: Array = [str(entry["faction_a"]), str(entry["faction_b"])]
		if one != other and factions.has(one) and factions.has(other):
			return battle_id
	return ""


## Pide a la escena la batalla visible, con el jugador en el bando del narrador.
## Si ahora no se puede (otra batalla en marcha o poca gente), la misión sigue igual.
func _start_battle(mission: Dictionary, info: Dictionary) -> String:
	if mission["stage"] != "contada":
		return ""
	if not battle_launcher.is_valid():
		push_error("MissionSystem: la misión %d pide luchar donde no hay batallas"
			% int(mission["id"]))
		return ""
	if not bool(battle_launcher.call(int(mission["id"]), str(mission["supported_faction"]))):
		return _fill(str(info["battle_busy"]), mission)
	mission["stage"] = "en_batalla"
	return _fill(str(info["fighting"]), mission)


## Cierra la misión al terminar su batalla. `winner` es la especie que gana, o vacío si hay
## tablas. Devuelve el texto, o vacío si la misión ya estaba cerrada.
func on_battle_ended(sim: WorldSim, id: int, winner: String) -> String:
	var mission: Dictionary = _by_id(id)
	if mission.is_empty() or mission["state"] != "abierta" or mission["stage"] != "en_batalla":
		return ""
	var info: Dictionary = templates[mission["template"]]
	var supported: String = str(mission["supported_faction"])
	if winner.is_empty():
		_finish(sim, mission, "tablas_batalla")
		return _fill(str(info["battle_draw"]), mission)
	if winner != supported:
		_finish(sim, mission, "derrota_batalla")
		return _fill(str(info["battle_lost"]), mission)
	_finish(sim, mission, "victoria_batalla")
	sim.change_standing(supported, 3.0)
	return _fill(str(info["battle_won"]), mission)


## P-64: al volver a la zona o recargar, la batalla que estaba en marcha ya no existe.
## La misión vuelve a estar contada, así que se puede pedir luchar otra vez.
func reopen_interrupted_battles() -> void:
	for mission: Dictionary in open_missions():
		if mission["stage"] == "en_batalla":
			mission["stage"] = "contada"


func item_taken(sim: WorldSim, id: int) -> void:
	var mission: Dictionary = _by_id(id)
	if mission["state"] == "abierta" and mission["template"] == "pertenencia":
		mission["stage"] = "recogido"
		sim.mission_changed.emit(mission)


## Llegar al sitio cierra los avisos ya contados.
func player_at(sim: WorldSim, at: Vector2) -> Dictionary:
	for mission: Dictionary in open_missions():
		var place: Vector2 = Vector2(float(mission["x"]), float(mission["y"]))
		var told: bool = mission["stage"] == "contada"
		if mission["template"] == "aviso" and told and at.distance_to(place) <= REACH_RANGE:
			_finish(sim, mission, "comprobado")
			sim.change_standing((sim.npcs[mission["teller"]] as NpcState).species, 2.0)
			return mission
	return {}


func done_text(mission: Dictionary) -> String:
	return _fill(templates[mission["template"]]["done"], mission)


func to_dict() -> Dictionary:
	return {"missions": missions, "next_id": next_id}


func restore(data: Dictionary) -> void:
	missions = data["missions"]
	next_id = int(data["next_id"])


func _fill(text: String, mission: Dictionary) -> String:
	return text.format({
		"a": mission["a"], "b": mission["b"], "x": mission["thing"], "w": mission["where"],
	})


func _by_id(id: int) -> Dictionary:
	for mission: Dictionary in missions:
		if int(mission["id"]) == id:
			return mission
	return {}


func _is_alive(sim: WorldSim, id: String) -> bool:
	return sim.npcs.has(id) and (sim.npcs[id] as NpcState).alive


func _finish(sim: WorldSim, mission: Dictionary, result: String) -> void:
	mission["state"] = "cerrada"
	mission["result"] = result
	sim.mission_changed.emit(mission)


func _relate(sim: WorldSim, mission: Dictionary, amount: float) -> void:
	var teller: NpcState = sim.npcs[mission["teller"]]
	var target: NpcState = sim.npcs[mission["target"]]
	target.relate(teller.id, "afecto", amount)
	teller.relate(target.id, "afecto", amount)
	if teller.species != target.species:
		sim.relations.change(teller.species, target.species, amount * 0.5)
