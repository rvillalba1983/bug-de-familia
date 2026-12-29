class_name Wanderers
extends RefCounted
## Grupos errantes: viajan de zona en zona y recuerdan lo que les haces (ADR 0062).
##
## Solo lleva cuentas (dónde está cada grupo, cuánto le queda y qué recuerda). Quien los
## dibuja y les da conversación en la zona actual es `ZoneWanderers`.

## Un grupo ha salido de una zona hacia otra vecina.
signal moved(id: String, from_zone: String, to_zone: String)
## Dos grupos rivales se han cruzado y uno ha salido corriendo.
signal clashed(winner: String, loser: String, zone_id: String)

const DATA_PATH: String = "res://data/world/wanderers.json"
const FRIEND: String = "amigo"
const ANGRY: String = "enfadado"
const BEATEN: String = "vencido"
## Lo que un grupo recuerda para siempre, esté en la zona que esté.
const MEMORIES: Array[String] = [FRIEND, ANGRY, BEATEN]
## Lo que apuntan de ti, con cuántas veces (ADR 0112). No se borra nunca.
const GIFT: String = "regalo"
const INSULT: String = "insulto"
const THRASHING: String = "paliza"
const RAN_AWAY: String = "huida"
## Los mandaste a por su rival, o mandaste a su rival a por ellos.
const SENT: String = "caza"
const BETRAYED: String = "chivatazo"

## Valores provisionales, a ajustar al probar. En segundos de mundo.
const STAY_MIN: float = 80.0
const STAY_MAX: float = 160.0
const HUNT_STAY: float = 25.0
## Lo que tarda en volver a los caminos un grupo derrotado.
const REST_TIME: float = 480.0
const FULL_SIZE: int = 3

var groups: Dictionary = {}
## Cómo habla por ti cada IA cuando te dan el alto: {style, line}.
var ais: Dictionary = {}
var graph: WorldGraph
## Devuelve si un paso entre dos zonas está hundido.
var is_cut: Callable
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Grupos ocupados con el jugador: no se marchan a mitad de una pelea.
var held: Dictionary = {}

var _state: Dictionary = {}


func setup(world_graph: WorldGraph, cut_check: Callable, seed_value: int) -> void:
	graph = world_graph
	is_cut = cut_check
	rng.seed = seed_value
	var data: Dictionary = DataFile.load_dictionary(DATA_PATH)
	groups = data["groups"]
	ais = data["ais"]
	for id: String in groups:
		_state[id] = {
			"zone": groups[id]["start"], "from": "", "left": rng.randf_range(STAY_MIN, STAY_MAX),
			"size": FULL_SIZE, "hunting": false, "memory": [], "history": [],
		}


func ids() -> Array:
	return groups.keys()


func zone_of(id: String) -> String:
	return _state[id]["zone"]


func size_of(id: String) -> int:
	return _state[id]["size"]


func is_hunting(id: String) -> bool:
	return _state[id]["hunting"]


func remembers(id: String, memory: String) -> bool:
	return (_state[id]["memory"] as Array).has(memory)


## Lo último que les has hecho es lo que cuenta: un recuerdo sustituye al anterior.
func remember(id: String, memory: String) -> void:
	_state[id]["memory"] = [memory]


## Apunta algo que les has hecho. Lo último queda al final de la lista.
func note(id: String, what: String) -> void:
	var history: Array = _state[id]["history"]
	var entry: Array = [what, times(id, what) + 1]
	_state[id]["history"] = history.filter(func(one: Array) -> bool: return one[0] != what) + [entry]


func times(id: String, what: String) -> int:
	for entry: Array in _state[id]["history"]:
		if entry[0] == what:
			return int(entry[1])
	return 0


## Todo lo apuntado, de lo más reciente a lo más antiguo.
func history_of(id: String) -> Array[String]:
	var result: Array[String] = []
	for entry: Array in _state[id]["history"]:
		result.push_front(str(entry[0]))
	return result


func in_zone(zone_id: String) -> Array[String]:
	var result: Array[String] = []
	for id: String in _state:
		if _state[id]["zone"] == zone_id:
			result.append(id)
	return result


## Sale a buscar a su grupo rival por el camino más corto.
func hunt(id: String) -> void:
	_state[id]["hunting"] = true
	_state[id]["left"] = minf(_state[id]["left"], HUNT_STAY)


func lose_member(id: String) -> void:
	_state[id]["size"] = maxi(int(_state[id]["size"]) - 1, 0)


## Fuera de los caminos una temporada; después vuelve completo a su zona de partida.
func scatter(id: String) -> void:
	var state: Dictionary = _state[id]
	state["zone"] = ""
	state["from"] = ""
	state["hunting"] = false
	state["left"] = REST_TIME


func advance(seconds: float) -> void:
	for id: String in _state:
		if held.has(id):
			continue
		var state: Dictionary = _state[id]
		state["left"] -= seconds
		while state["left"] <= 0.0:
			_step(id)


func to_dict() -> Dictionary:
	return _state.duplicate(true)


## Los grupos nuevos de una versión posterior conservan su estado inicial.
func restore(data: Dictionary) -> void:
	for id: String in _state:
		if not data.has(id):
			continue
		var saved: Dictionary = data[id]
		if not str(saved["zone"]).is_empty() and not graph.has(saved["zone"]):
			continue
		_state[id] = saved.duplicate(true)
		_state[id]["size"] = int(saved["size"])
		# Las partidas de antes de la ADR 0112 solo guardaban lo último.
		if not saved.has("history"):
			_state[id]["history"] = []


func _step(id: String) -> void:
	var state: Dictionary = _state[id]
	if str(state["zone"]).is_empty():
		state["zone"] = groups[id]["start"]
		state["size"] = FULL_SIZE
		state["left"] += _stay(id)
		moved.emit(id, "", state["zone"])
		return
	state["left"] += _stay(id)
	var from: String = state["zone"]
	var target: String = _next_zone(id)
	if target.is_empty():
		return
	state["from"] = from
	state["zone"] = target
	moved.emit(id, from, target)
	if state["hunting"] and zone_of(groups[id]["rival"]) == target:
		_clash(id, groups[id]["rival"])


func _stay(id: String) -> float:
	return HUNT_STAY if _state[id]["hunting"] else rng.randf_range(STAY_MIN, STAY_MAX)


## Vecina a la que va: de caza, la que más acerca al rival; si no, una libre al azar.
func _next_zone(id: String) -> String:
	var state: Dictionary = _state[id]
	var from: String = state["zone"]
	var open: Array[String] = graph.neighbours(from).filter(
		func(zone_id: String) -> bool: return not is_cut.call(from, zone_id)
	)
	if state["hunting"]:
		return _toward(open, zone_of(groups[id]["rival"]))
	open = open.filter(func(zone_id: String) -> bool: return in_zone(zone_id).is_empty())
	# Solo vuelve por donde vino si no queda otro camino.
	if open.size() > 1:
		open.erase(state["from"])
	return "" if open.is_empty() else open[rng.randi_range(0, open.size() - 1)]


## Un rival derrotado no está en ninguna zona: se espera a que vuelva.
func _toward(open: Array[String], target: String) -> String:
	var best: String = ""
	var best_hops: int = graph.size()
	var distances: Dictionary = graph.distances_from(target)
	for zone_id: String in open:
		if int(distances.get(zone_id, graph.size())) < best_hops:
			best = zone_id
			best_hops = distances[zone_id]
	return best


## El que gana te lo agradece; el que pierde sabe quién los ha mandado.
func _clash(hunter: String, prey: String) -> void:
	var zone_id: String = zone_of(hunter)
	_state[hunter]["hunting"] = false
	if held.has(prey):
		return
	var hunter_wins: bool = rng.randf() < 0.5
	var winner: String = hunter if hunter_wins else prey
	var loser: String = prey if hunter_wins else hunter
	remember(hunter, FRIEND if hunter_wins else ANGRY)
	remember(prey, ANGRY)
	note(prey, BETRAYED)
	scatter(loser)
	clashed.emit(winner, loser, zone_id)
