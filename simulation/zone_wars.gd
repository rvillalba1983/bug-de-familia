class_name ZoneWars
extends RefCounted
## Guerras entre zonas (ADR 0064): la zona cuyo caso acaba en guerra manda a una de sus
## razas contra la raza rival de una vecina. Si gana, se queda a vivir allí.
##
## Solo lleva cuentas. `ZoneManager` cambia la población y `ZoneFront` lo enseña en la zona
## actual, donde la batalla se pelea de verdad.

signal declared(war: Dictionary)
signal called_off(war: Dictionary)
## El plazo ha vencido con el jugador en la zona atacada: hay que pelearla.
signal arrived(war: Dictionary)
signal resolved(war: Dictionary, won: bool)

const ATTACKER: String = "atacante"
const DEFENDER: String = "defensor"

## Valores provisionales, a ajustar al probar. En segundos de mundo.
const MARCH_TIME: float = 180.0
const PARTY: int = 8
## Cuánto inclina el resultado que el jugador haya apoyado a un bando y no esté.
const SUPPORT_WEIGHT: float = 0.25
## Por debajo de esta población una raza no ataca ni merece la pena atacarla.
const MIN_PEOPLE: int = 15
## Población tras una conquista: los que mandan y los que se quedan.
const RULERS: Dictionary = {"start": 60, "target": 66, "max": 75}
const REMNANT: Dictionary = {"start": 12, "target": 12, "max": 14}
const REFUGEES: int = 10

var wars: Array = []
## Zonas cuyo final en guerra ya ha provocado la suya.
var spent: Dictionary = {}
## Zonas que acabaron en paz: nadie las ataca.
var sheltered: Dictionary = {}
## Zona conquistada -> raza que manda.
var conquered: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _registry: ZoneRegistry
var _is_cut: Callable
## Habitantes de una raza en una zona: func(zona, raza) -> int.
var _people: Callable


func setup(registry: ZoneRegistry, cut_check: Callable, people: Callable, seed_value: int) -> void:
	_registry = registry
	_is_cut = cut_check
	_people = people
	rng.seed = seed_value


func shelter(zone_id: String) -> void:
	sheltered[zone_id] = true


## Una zona solo provoca una guerra por partida. Devuelve la guerra, o vacío si no hay contra quién.
func declare(zone_id: String) -> Dictionary:
	if spent.has(zone_id) or is_busy(zone_id):
		return {}
	var choices: Array = _choices(zone_id)
	if choices.is_empty():
		return {}
	var pick: Array = choices[rng.randi_range(0, choices.size() - 1)]
	var war: Dictionary = {
		"from": zone_id, "to": pick[1], "race": pick[0], "left": MARCH_TIME,
		"support": "", "fighting": false,
	}
	spent[zone_id] = true
	wars.append(war)
	declared.emit(war)
	return war


func war_of(zone_id: String) -> Dictionary:
	for war: Dictionary in wars:
		if war["from"] == zone_id or war["to"] == zone_id:
			return war
	return {}


func is_busy(zone_id: String) -> bool:
	return not war_of(zone_id).is_empty()


func call_off(war: Dictionary) -> void:
	wars.erase(war)
	called_off.emit(war)


## `current` es la zona donde está el jugador: allí no se decide nada a sus espaldas.
func advance(seconds: float, current: String) -> void:
	for war: Dictionary in wars.duplicate():
		if war["fighting"]:
			if war["to"] != current:
				resolve(war, _wins_alone(war))
			continue
		war["left"] -= seconds
		if war["left"] > 0.0:
			continue
		if war["to"] == current:
			war["fighting"] = true
			arrived.emit(war)
		else:
			resolve(war, _wins_alone(war))


func resolve(war: Dictionary, won: bool) -> void:
	wars.erase(war)
	if won:
		conquered[war["to"]] = war["race"]
	resolved.emit(war, won)


static func side_race(war: Dictionary, side: String) -> String:
	return war["race"] if side == ATTACKER else SpeciesCatalog.rival(war["race"])


func to_dict() -> Dictionary:
	return {
		"wars": wars.duplicate(true), "spent": spent, "sheltered": sheltered,
		"conquered": conquered, "rng_state": str(rng.state),
	}


func restore(data: Dictionary) -> void:
	if data.is_empty():
		return
	wars = (data["wars"] as Array).duplicate(true)
	spent = data["spent"]
	sheltered = data["sheltered"]
	conquered = data["conquered"]
	rng.state = int(str(data["rng_state"]))


## Parejas [raza que ataca, zona vecina] posibles.
func _choices(zone_id: String) -> Array:
	var result: Array = []
	for race: String in _registry.zone(zone_id).active_species():
		if int(_people.call(zone_id, race)) < MIN_PEOPLE:
			continue
		for other: String in _registry.graph.neighbours(zone_id):
			if sheltered.has(other) or conquered.has(other) or is_busy(other) or _is_cut.call(zone_id, other):
				continue
			var rival: String = SpeciesCatalog.rival(race)
			if _registry.zone(other).active_species().has(rival) and int(_people.call(other, rival)) >= MIN_PEOPLE:
				result.append([race, other])
	return result


func _wins_alone(war: Dictionary) -> bool:
	var defenders: int = mini(int(_people.call(war["to"], side_race(war, DEFENDER))), PARTY)
	var chance: float = float(PARTY) / float(PARTY + defenders)
	if war["support"] == ATTACKER:
		chance += SUPPORT_WEIGHT
	elif war["support"] == DEFENDER:
		chance -= SUPPORT_WEIGHT
	return rng.randf() < chance
