class_name Gangs
extends RefCounted
## Las pandillas de cada raza (ADR 0114): quién va con quién dentro de los suyos.
## La pandilla es `NpcState.group`: «raza_número».

const PATH: String = "res://data/world/pursuits.json"

static var _gangs: Dictionary = {}


static func of_race(species: String) -> Array:
	if _gangs.is_empty():
		_gangs = DataFile.load_dictionary(PATH)["gangs"]
	return _gangs.get(species, [])


## La de nacimiento, sin gastar el azar de la simulación.
static func assign(npc: NpcState) -> void:
	var count: int = of_race(npc.species).size()
	if count > 0:
		npc.group = "%s_%d" % [npc.species, absi((npc.id + npc.name).hash()) % count]


static func entry_of(group: String) -> Dictionary:
	var cut: int = group.rfind("_")
	var gangs: Array = of_race(group.left(cut)) if cut > 0 else []
	var index: int = group.substr(cut + 1).to_int()
	return gangs[index] if index < gangs.size() else {}


static func name_of(group: String) -> String:
	return str(entry_of(group).get("name", ""))
