class_name Deeds
extends RefCounted
## Lo que ha hecho el protagonista en toda la partida (ADR 0073). Lo usan la fama, el periódico
## y el final. Cuenta por tipo, por raza y por zona, y guarda aparte lo más reciente.

signal noted(deed: Dictionary)

const PRANK: String = "broma"
const KILLED: String = "muerte"
const CONVERTED: String = "conversion"
const DARE: String = "reto"
const DARE_LOST: String = "reto_perdido"
const BOSS: String = "jefe"
const WAR_STOPPED: String = "guerra_parada"
const PIECE_LOST: String = "pieza_rota"
const BURIED: String = "entierro"
const DOUBLE_BEATEN: String = "doble_vencido"
const MEMORY: String = "recuerdo"
const REUNION: String = "reunion"
const CULT: String = "culto"
const CRITTER: String = "bichito"
const ERRAND: String = "mision"
## Provisional: hazañas recientes que se recuerdan una a una.
const MAX_LOG: int = 60

var counts: Dictionary = {}
var by_race: Dictionary = {}
var log: Array = []
## Lo que solo puede pasar una vez por zona, ya apuntado.
var once: Dictionary = {}
## Faltas pendientes con cada raza.
var crimes: Dictionary = {}
## Mote que ya se le ha anunciado.
var title: String = ""


func note(kind: String, zone: String, race: String = "", detail: String = "") -> void:
	counts[kind] = count(kind) + 1
	if not race.is_empty():
		var races: Dictionary = by_race.get(kind, {})
		races[race] = int(races.get(race, 0)) + 1
		by_race[kind] = races
	var deed: Dictionary = {
		"kind": kind, "zone": zone, "race": race, "detail": detail, "day": WorldCalendar.today(),
	}
	log.append(deed)
	if log.size() > MAX_LOG:
		log.pop_front()
	noted.emit(deed)


func note_once(kind: String, zone: String, detail: String = "") -> void:
	var key: String = "%s|%s|%s" % [kind, zone, detail]
	if not once.has(key):
		once[key] = true
		note(kind, zone, "", detail)


func accuse(race: String, amount: float) -> void:
	crimes[race] = maxf(wanted(race) + amount, 0.0)


func wanted(race: String) -> float:
	return float(crimes.get(race, 0.0))


func forgive(race: String) -> void:
	crimes.erase(race)


func count(kind: String) -> int:
	return int(counts.get(kind, 0))


## Cuántas cosas ha hecho en total.
func total() -> int:
	return counts.values().reduce(func(sum: int, amount: Variant) -> int: return sum + int(amount), 0)


func count_race(kind: String, race: String) -> int:
	return int((by_race.get(kind, {}) as Dictionary).get(race, 0))


func to_dict() -> Dictionary:
	return {"counts": counts, "by_race": by_race, "log": log, "once": once, "crimes": crimes, "title": title}


func restore(data: Dictionary) -> void:
	counts = data.get("counts", {})
	by_race = data.get("by_race", {})
	log = data.get("log", [])
	once = data.get("once", {})
	crimes = data.get("crimes", {})
	title = str(data.get("title", ""))
