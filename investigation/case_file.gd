class_name CaseFile
extends RefCounted
## Lee el caso de una zona con sus misiones cortas ya dentro (ADR 0110): para el resto del juego
## son más personajes, objetos, puertas y diálogos del mismo caso.


static func read(case_path: String, missions_path: String, layout: Dictionary) -> Dictionary:
	var data: Dictionary = DataFile.load_dictionary(case_path)
	if data.is_empty():
		return data
	if not missions_path.is_empty():
		_add(data, DataFile.load_dictionary(missions_path))
	ZoneVariation.apply_to_case(data, layout)
	return data


static func _add(data: Dictionary, missions: Dictionary) -> void:
	for section: String in missions:
		if missions[section] is Dictionary:
			(data[section] as Dictionary).merge(missions[section])
		elif data.has(section):
			(data[section] as Array).append_array(missions[section])
		else:
			data[section] = missions[section]
