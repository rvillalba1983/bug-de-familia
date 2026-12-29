class_name NpcState
extends RefCounted
## Estado individual de un habitante. La lógica no depende de su representación gráfica.

const TRAITS: Array[String] = [
	"agresividad", "curiosidad", "sociabilidad", "egoismo", "generosidad",
	"cobardia", "ambicion", "honestidad", "suspicacia", "empatia", "rareza",
]
const EMOTIONS: Array[String] = [
	"miedo", "ira", "alegria", "confianza", "tristeza", "frustracion", "intriga", "ansiedad",
]
const MAX_VALUE: float = 100.0

const CHILD_DURATION: float = 300.0
const ADULT_SCALE_MIN: float = 0.66
const ADULT_SCALE_MAX: float = 0.8
const CHILD_SCALE_MIN: float = 0.36
const CHILD_SCALE_MAX: float = 0.5
const ADULT_CHANCE: float = 0.8

var id: String = ""
var species: String = ""
var name: String = ""
var role: String = ""
var group: String = ""
var origin: String = "inicial"
var born: float = 0.0
var alive: bool = true
var pos: Vector2 = Vector2.ZERO
var activity: String = "trabajar"
var personality: Dictionary = {}
var emotions: Dictionary = {}
## Asimétricas: lo que este personaje siente por otro.
var relations: Dictionary = {}
var memories: Array = []
## event_id (texto) -> creencia. Nunca se confunde con la verdad objetiva.
var beliefs: Dictionary = {}
var lore: Array = []
## Ya le regaló una pieza al jugador en una charla.
var gave_piece: bool = false
## Escala visual del habitante (30 %-80 %). Solo visual.
var visual_scale: float = 0.7
var adult_scale: float = 0.7
var child_grows_at: float = -1.0
## Duelo junto a los muertos: permanece en el lugar hasta este instante simulado.
var mourn_until: float = 0.0
var mourn_at: Vector2 = Vector2.ZERO


func feel(key: String, amount: float) -> void:
	emotions[key] = clampf(float(emotions.get(key, 0.0)) + amount, 0.0, MAX_VALUE)


func emotion(key: String) -> float:
	return float(emotions.get(key, 0.0))


func trait_value(key: String) -> float:
	return float(personality.get(key, 50.0))


## Una emoción que se apaga del todo se quita: casi todos están tranquilos casi siempre.
func calm_down(amount: float) -> void:
	if emotions.is_empty():
		return
	for key: String in emotions.keys():
		var left: float = float(emotions[key]) - amount
		if left > 0.0:
			emotions[key] = left
		else:
			emotions.erase(key)


func relate(other: String, key: String, amount: float) -> void:
	var entry: Dictionary = relations.get(other, {"confianza": 50.0, "afecto": 50.0, "miedo": 0.0})
	entry[key] = clampf(float(entry.get(key, 0.0)) + amount, 0.0, MAX_VALUE)
	relations[other] = entry


func relation(other: String, key: String) -> float:
	var fallback: float = 0.0 if key == "miedo" else 50.0
	return float((relations.get(other, {}) as Dictionary).get(key, fallback))


func remember(event_id: int, importance: float, time: float, summary: String) -> void:
	memories.append({
		"event": event_id, "importance": importance, "time": time, "summary": summary,
	})


func is_child(now: float) -> bool:
	return child_grows_at > 0.0 and now < child_grows_at


func current_visual_scale(now: float) -> float:
	return visual_scale if is_child(now) else adult_scale


## Escala adulta estable para actores guionados fuera de WorldSim: sin RNG global.
static func stable_adult_scale(id: String) -> float:
	var span: float = ADULT_SCALE_MAX - ADULT_SCALE_MIN
	var steps: int = absi(id.hash()) % 1001
	var result: float = ADULT_SCALE_MIN + span * float(steps) / 1000.0
	return clampf(result, ADULT_SCALE_MIN, ADULT_SCALE_MAX)


## Con 80 habitantes por zona, lo que está vacío no se escribe (ADR 0067).
func to_dict() -> Dictionary:
	var data: Dictionary = {
		"id": id, "species": species, "name": name, "role": role, "group": group,
		"origin": origin, "born": born, "alive": alive,
		"x": snappedf(pos.x, 0.1), "y": snappedf(pos.y, 0.1),
		"activity": activity, "lore": lore, "visual_scale": visual_scale,
		# En el orden de TRAITS.
		"personality": TRAITS.map(trait_value),
	}
	if adult_scale != visual_scale:
		data["adult_scale"] = adult_scale
	if child_grows_at > 0.0:
		data["child_grows_at"] = child_grows_at
	if gave_piece:
		data["gave_piece"] = true
	if mourn_until > 0.0:
		data["mourn_until"] = mourn_until
		data["mourn_x"] = mourn_at.x
		data["mourn_y"] = mourn_at.y
	var extras: Dictionary = {
		"emotions": emotions, "relations": relations, "memories": memories, "beliefs": beliefs,
	}
	for key: String in extras:
		if not extras[key].is_empty():
			data[key] = extras[key]
	return data


static func from_dict(data: Dictionary) -> NpcState:
	var npc: NpcState = NpcState.new()
	npc.id = data["id"]
	npc.species = data["species"]
	npc.name = data["name"]
	npc.role = data["role"]
	npc.group = data["group"]
	# Las partidas de antes de las pandillas guardan la raza (ADR 0114).
	if npc.group == npc.species:
		Gangs.assign(npc)
	npc.origin = data["origin"]
	npc.born = float(data["born"])
	npc.alive = bool(data["alive"])
	npc.pos = Vector2(float(data["x"]), float(data["y"]))
	npc.activity = data["activity"]
	# Las partidas de antes de la ADR 0067 la guardan con los nombres.
	if data["personality"] is Dictionary:
		npc.personality = data["personality"]
	else:
		for index: int in range(TRAITS.size()):
			npc.personality[TRAITS[index]] = float(data["personality"][index])
	npc.emotions = data.get("emotions", {})
	npc.relations = data.get("relations", {})
	npc.memories = data.get("memories", [])
	npc.beliefs = data.get("beliefs", {})
	npc.lore = data["lore"]
	npc.gave_piece = bool(data.get("gave_piece", false))
	npc.child_grows_at = float(data.get("child_grows_at", -1.0))
	npc.visual_scale = float(data.get("visual_scale", data.get("adult_scale", 0.7)))
	# Las partidas de antes de subir los mínimos traen gente más pequeña.
	npc.adult_scale = maxf(float(data.get("adult_scale", npc.visual_scale)), ADULT_SCALE_MIN)
	npc.visual_scale = maxf(npc.visual_scale, CHILD_SCALE_MIN if npc.child_grows_at > 0.0 else ADULT_SCALE_MIN)
	npc.mourn_until = float(data.get("mourn_until", 0.0))
	npc.mourn_at = Vector2(float(data.get("mourn_x", 0.0)), float(data.get("mourn_y", 0.0)))
	return npc
