class_name Trial
extends RefCounted
## Reglas del juicio por ser tú (ADR 0074): tres cargos, tus IAs de defensa y una vendida.

const DATA_PATH: String = "res://data/world/trial.json"
const ROUNDS: int = 3
const FREED: String = "absuelto"
const FINED: String = "multa"
const GUILTY: String = "condenado"
## Provisionales.
const SELF_CHANCE: float = 0.4
const FREED_POINTS: int = 2
const FINED_POINTS: int = 0

var data: Dictionary = {}
var race: String = ""
var lawyers: Array = []
var traitor: String = ""
var charges: Array[String] = []
var round_index: int = 0
var points: int = 0
var verdict: String = ""
## Si has señalado bien a la vendida.
var caught_traitor: bool = false

var _rng: RandomNumberGenerator


func _init(new_race: String, crimes: int, team: Array, rng: RandomNumberGenerator) -> void:
	data = DataFile.load_dictionary(DATA_PATH)
	race = new_race
	lawyers = team.duplicate()
	_rng = rng
	# Con una sola IA no hay a quién descubrir.
	if lawyers.size() > 1:
		traitor = lawyers[_rng.randi_range(0, lawyers.size() - 1)]
	charges.append(str(data["charges"][0]) % [crimes, SpeciesCatalog.plural(race)])
	var others: Array = data["charges"].slice(1)
	while charges.size() < ROUNDS:
		charges.append(others.pop_at(_rng.randi_range(0, others.size() - 1)))


## Lo que te susurra cada IA antes de empezar: la vendida se delata a quien escuche.
func whisper(id: String) -> String:
	return pick(data["shady" if id == traitor else "loyal"])


func is_over() -> bool:
	return not verdict.is_empty()


func in_rounds() -> bool:
	return round_index < ROUNDS


## Hay que señalar a la vendida después de los tres cargos.
func must_accuse() -> bool:
	return not in_rounds() and not is_over() and not traitor.is_empty()


## Defiende el cargo actual; `id` vacío: te defiendes tú. Devuelve [alegato, reacción del juez].
func defend(id: String) -> Array[String]:
	var good: bool = _rng.randf() < SELF_CHANCE if id.is_empty() else id != traitor
	var speech: String = ""
	if id.is_empty():
		speech = pick(data["self_good" if good else "self_bad"])
	else:
		speech = str(data["defence" if good else "betrayal"][id])
	points += 1 if good else -1
	round_index += 1
	if not in_rounds() and traitor.is_empty():
		_decide()
	return [speech, pick(data["judge_good" if good else "judge_bad"])]


func accuse(id: String) -> bool:
	caught_traitor = id == traitor
	points += 1 if caught_traitor else -1
	_decide()
	return caught_traitor


func _decide() -> void:
	if points >= FREED_POINTS:
		verdict = FREED
	else:
		verdict = FINED if points >= FINED_POINTS else GUILTY


func pick(lines: Array) -> String:
	return str(lines[_rng.randi_range(0, lines.size() - 1)])
