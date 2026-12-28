class_name FamilyGrades
extends RefCounted
## Notas de la reunión de progenitores (ADR 0075): cada uno mira una sola cosa de lo que has hecho.

const DATA_PATH: String = "res://data/world/reunion.json"
const PROUD: String = "orgullo"
const ADVICE: String = "consejo"
const SHAME: String = "bochorno"

## Valores provisionales, a ajustar al probar.
const GOOD_BASE: float = 3.0
const GOOD_STEP: float = 2.0
const BAD_BASE: float = 9.0
const BAD_STEP: float = 1.5
const PASS: int = 5
const PROUD_FROM: float = 6.5
const ADVICE_FROM: float = 4.5
const BONUS: float = 0.5

var data: Dictionary
## Nota de cada progenitor, de 1 a 10.
var grades: Dictionary = {}
var bonus: float = 0.0


func _init(deeds: Deeds) -> void:
	data = DataFile.load_dictionary(DATA_PATH)
	for id: String in data["judges"]:
		var judge: Dictionary = data["judges"][id]
		var times: float = float(deeds.count(judge["watch"]))
		var raw: float = GOOD_BASE + times * GOOD_STEP if int(judge["sign"]) > 0 else BAD_BASE - times * BAD_STEP
		grades[id] = clampi(roundi(raw), 1, 10)


func opinion(id: String) -> String:
	return str(data["judges"][id]["high" if int(grades[id]) >= PASS else "low"])


func average() -> float:
	var sum: float = 0.0
	for id: String in grades:
		sum += float(grades[id])
	return clampf(sum / float(grades.size()) + bonus, 1.0, 10.0)


func ending() -> String:
	if average() >= PROUD_FROM:
		return PROUD
	return ADVICE if average() >= ADVICE_FROM else SHAME


## Los que más tienen que decir: las notas más lejos del aprobado, sorteando los empates.
func speakers(amount: int, rng: RandomNumberGenerator) -> Array[String]:
	var order: Dictionary = {}
	for id: String in grades:
		order[id] = absf(float(grades[id]) - float(PASS)) + rng.randf()
	var ids: Array[String] = []
	ids.assign(grades.keys())
	ids.sort_custom(func(one: String, two: String) -> bool: return order[one] > order[two])
	return ids.slice(0, amount)


func neighbour(id: String, rng: RandomNumberGenerator) -> String:
	var lines: Array = data["neighbour"]
	return str(lines[rng.randi_range(0, lines.size() - 1)]) % mini(int(grades[id]) + 1, 10)
