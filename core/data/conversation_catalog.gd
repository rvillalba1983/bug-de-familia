class_name ConversationCatalog
extends RefCounted
## Catálogo de conversaciones por raza (P-42). Cada NPC recibe una conversación
## determinista según su número, para que no la repitan dos habitantes de la misma zona.

## Primo que no divide al tamaño de los catálogos: recorre la lista entera sin repetir.
const STRIDE: int = 67

static var _cache: Dictionary = {}


static func conversations_for(species: String) -> Array:
	if _cache.has(species):
		return _cache[species]
	var path: String = "res://data/conversation/live_%s.json" % species
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		_cache[species] = []
		return []
	var list: Array = (data as Dictionary).get("conversations", [])
	_cache[species] = list
	return list


## `zone_id` hace que el primer habitante de cada zona no cuente siempre lo mismo.
static func pick(species: String, npc_id: String, zone_id: String) -> Dictionary:
	var list: Array = conversations_for(species)
	if list.is_empty():
		return {}
	var index: int = (npc_id.to_int() * STRIDE + absi(hash(zone_id + species))) % list.size()
	return list[index] as Dictionary
