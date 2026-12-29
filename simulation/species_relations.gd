class_name SpeciesRelations
extends RefCounted
## Cómo se llevan las seis razas, por parejas (ADR 0104). De -100 (odio) a 100 (amistad).

## Una pareja ha cambiado de trato; `better` dice si a mejor.
signal shifted(one: String, two: String, state: Dictionary, better: bool)

const PATH: String = "res://data/world/species_relations.json"
## Para una zona sin dos razas.
const FALLBACK: Array[String] = ["jubilado", "mohocrata"]

## Clave «raza|raza», en orden alfabético.
var values: Dictionary = {}

var _data: Dictionary = {}


func _init() -> void:
	_data = DataFile.load_dictionary(PATH)
	restore({})


static func key(one: String, two: String) -> String:
	return "%s|%s" % ([one, two] if one < two else [two, one])


## Lo que no venga guardado empieza como dice el lore.
func restore(saved: Dictionary) -> void:
	values = {}
	for pair: String in _data["pairs"]:
		values[pair] = float(saved.get(pair, _data["pairs"][pair]["start"]))


func between(one: String, two: String) -> float:
	return 100.0 if one == two else float(values.get(key(one, two), 0.0))


func why(one: String, two: String) -> String:
	return str(_data["pairs"][key(one, two)]["why"])


func change(one: String, two: String, amount: float) -> void:
	var pair: String = key(one, two)
	if not values.has(pair):
		return
	var before: int = _state_index(values[pair])
	values[pair] = clampf(float(values[pair]) + amount, -100.0, 100.0)
	var after: int = _state_index(values[pair])
	if after != before:
		shifted.emit(one, two, _data["states"][after], after > before)


func state_of(one: String, two: String) -> String:
	return str(_data["states"][_state_index(between(one, two))]["id"])


## Los rivales de la zona; si no los hay, la pareja que peor se lleva.
func main_pair(species: Array[String]) -> Array[String]:
	var worst: Array[String] = FALLBACK.duplicate()
	var lowest: float = INF
	for index: int in range(species.size()):
		for other: String in species.slice(index + 1):
			if SpeciesCatalog.rival(species[index]) == other:
				return [species[index], other]
			if between(species[index], other) < lowest:
				lowest = between(species[index], other)
				worst = [species[index], other]
	return worst


func shift_text(one: String, two: String, state: Dictionary, better: bool) -> String:
	return _fill(str(state["better" if better else "worse"]), one, two)


## Lo primero que cuentan las IAs al llegar a una zona.
func arrival_text(species: Array[String]) -> String:
	if species.size() < 2:
		return ""
	var pair: Array[String] = main_pair(species)
	return _fill(str(_data["arrival" if between(pair[0], pair[1]) < 0.0 else "arrival_good"]), pair[0], pair[1])


func _fill(text: String, one: String, two: String) -> String:
	return text.format({"a": SpeciesCatalog.plural(one), "b": SpeciesCatalog.plural(two), "why": why(one, two)})


func _state_index(value: float) -> int:
	var states: Array = _data["states"]
	for index: int in range(states.size() - 1, 0, -1):
		if value >= float(states[index]["from"]):
			return index
	return 0
