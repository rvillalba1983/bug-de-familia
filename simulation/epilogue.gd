class_name Epilogue
extends RefCounted
## Final a tu medida (ADR 0079): repasa la partida y escribe sus páginas. No cierra nada: se puede
## seguir jugando después.

const DATA_PATH: String = "res://data/world/epilogue.json"
const EXAMPLES: int = 3

var data: Dictionary = DataFile.load_dictionary(DATA_PATH)
var deeds: Deeds
var manager: ZoneManager
var team: AiTeam

var _rng: RandomNumberGenerator


## La partida ha de estar guardada: la fama de cada raza se lee de las zonas visitadas.
func _init(new_manager: ZoneManager, new_team: AiTeam, rng: RandomNumberGenerator) -> void:
	manager = new_manager
	deeds = manager.deeds
	team = new_team
	_rng = rng


static func decided_zones(from: Deeds) -> Dictionary:
	var zones: Dictionary = {}
	for key: String in from.once:
		var parts: PackedStringArray = key.split("|")
		if InvestigationDirector.OUTCOMES.has(parts[0]):
			zones[parts[1]] = parts[0]
	return zones


func is_ready() -> bool:
	return decided_zones(deeds).size() >= int(data["min_zones"])


## Páginas {title, text}, en orden. La de las IAs lleva además `ais`: {id: frase}.
func pages(title: String) -> Array:
	return [_cover(title), _zones(), _races(), _pieces(), _family(), _ais(), ending()]


func _cover(title: String) -> Dictionary:
	var name: String = str(data["unknown"]) if title.is_empty() else title.to_upper()
	return {
		"title": str(data["cover"]["title"]).format({"mote": name}),
		"text": str(data["cover"]["text"]).format({"hazanas": deeds.total()}),
	}


func _zones() -> Dictionary:
	var zones: Dictionary = decided_zones(deeds)
	var counts: Dictionary = {"paz": 0, "tregua": 0, "guerra": 0, "nada": manager.registry.ids().size() - zones.size()}
	for zone: String in zones:
		counts[zones[zone]] += 1
	var text: String = str(data["zones"]["count"]).format(counts)
	var names: Array = zones.keys()
	var used: Dictionary = {}
	for _index: int in range(mini(EXAMPLES, names.size())):
		var zone: String = names.pop_at(_rng.randi_range(0, names.size() - 1))
		var lines: Array = data["zones"][zones[zone]]
		var turn: int = int(used.get(zones[zone], 0))
		used[zones[zone]] = turn + 1
		text += "\n" + str(lines[turn % lines.size()]).format({"zona": manager.registry.zone(zone).display_name})
	return {"title": data["zones"]["title"], "text": text}


## Lo que piensa de ti cada raza, sumando todas las zonas que has pisado.
func standings() -> Dictionary:
	var sums: Dictionary = {}
	for zone_id: String in manager.records:
		var world: Dictionary = (manager.records[zone_id] as ZoneRecord).world
		var known: Dictionary = world.get("player_standing", {})
		for race: String in known:
			sums[race] = float(sums.get(race, 0.0)) + float(known[race])
	return sums


func _races() -> Dictionary:
	var texts: Dictionary = data["races"]
	var sums: Dictionary = standings()
	var order: Array = sums.keys()
	order.sort_custom(func(one: String, two: String) -> bool: return sums[one] < sums[two])
	var lines: Array[String] = []
	if not order.is_empty() and sums[order[0]] < 0.0:
		var worst: String = order[0]
		lines.append(str(texts["hate"]).format({"raza": SpeciesCatalog.plural(worst)}))
		var kills: int = deeds.count_race(Deeds.KILLED, worst)
		if kills > 0:
			lines.append(str(texts["hate_kills"]).format({"muertes": kills}))
	else:
		lines.append(str(texts["none"]))
	if not order.is_empty() and sums[order[-1]] > 0.0:
		lines.append(str(texts["love"]).format({"raza": SpeciesCatalog.plural(order[-1])}))
	return {"title": texts["title"], "text": "\n\n".join(lines)}


func _pieces() -> Dictionary:
	var texts: Dictionary = data["pieces"]
	var lines: Array[String] = []
	var lost: int = deeds.count(Deeds.PIECE_LOST)
	lines.append(str(texts["none"] if lost == 0 else texts["some"]).format({"n": lost, "e": deeds.count(Deeds.BURIED)}))
	if deeds.count(Deeds.DOUBLE_BEATEN) > 0:
		lines.append(str(texts["double"]).format({"d": deeds.count(Deeds.DOUBLE_BEATEN)}))
	if deeds.count(Deeds.MEMORY) > 0:
		lines.append(str(texts["dead"]).format({"r": deeds.count(Deeds.MEMORY)}))
	return {"title": texts["title"], "text": "\n\n".join(lines)}


func _family() -> Dictionary:
	var grades: FamilyGrades = FamilyGrades.new(deeds)
	var ids: Array = grades.grades.keys()
	ids.sort_custom(func(one: String, two: String) -> bool: return grades.grades[one] < grades.grades[two])
	return {"title": data["family"]["title"], "text": str(data["family"]["text"]).format({
		"nota": ("%.1f" % grades.average()).replace(".", ","),
		"mejor": ProgenitorCatalog.entry(ids[-1])["name"], "peor": ProgenitorCatalog.entry(ids[0])["name"],
	})}


## Cada voz juzga por lo que le has hecho a ella y, si no hay queja, por cómo te ha ido.
func opinion(id: String) -> String:
	if team.lost.has(id):
		return str(data["ais"]["lost"])
	var is_happy: bool = int(team.offenses.get(id, 0)) == 0 and FamilyGrades.new(deeds).average() >= FamilyGrades.ADVICE_FROM
	return str(data["ais"]["lines"][id]["good" if is_happy else "bad"])


func _ais() -> Dictionary:
	var opinions: Dictionary = {}
	for id: String in team.ais:
		opinions[id] = opinion(id)
	return {"title": data["ais"]["title"], "text": "", "ais": opinions}


## El final más repetido de tu partida. Matar o bromear mucho pesa más que cualquier acuerdo.
func ending() -> Dictionary:
	var best: Dictionary = {}
	var best_count: int = -1
	for entry: Dictionary in data["endings"]:
		var count: int = deeds.count(entry["kind"])
		if count < int(entry["min"]):
			continue
		if int(entry["min"]) > 1:
			return entry
		if count > best_count:
			best = entry
			best_count = count
	return best
