class_name DialogueTrees
extends RefCounted
## Preguntas que se le pueden hacer a un vecino de cada raza.
## Un nodo sin opciones es un final: el diálogo añade cómo seguir (ADR 0090).

const PATH: String = "res://data/conversation/trees.json"

static var _trees: Dictionary = {}


static func tree_for(species: String) -> Dictionary:
	if _trees.is_empty():
		_trees = DataFile.load_dictionary(PATH)
	return _trees.get(species, {}) as Dictionary
