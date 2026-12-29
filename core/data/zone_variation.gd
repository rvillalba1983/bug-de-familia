class_name ZoneVariation
extends RefCounted
## Lo que cambia de una zona entre partidas (ADR 0063). El mapa y la historia son fijos.
##
## La zona declara en `variation` qué puede moverse y a qué puntos:
## - `spots`: puntos libres y accesibles para personajes, pruebas y objetos.
## - `npcs`, `evidence`: ids del caso que se reparten por esos puntos.
## - `points`: claves de `geometry` con un punto (cajas y piezas sueltas).
## - `routes`: claves de `geometry` con una ruta, que se muda entera (progenitores).
## - `mine_spots`: puntos entre los que se eligen las minas.
## - `sets`: más repartos como el de arriba, cada uno con sus `spots` (ADR 0113).
## - `bundles`: cosas que solo tienen sentido juntas. Cada una es una lista de opciones
##   {grupo: {id: punto}} y en cada partida toca una.
## El caso puede traer `secret`: {from, to, texts}. En la mitad de las partidas lo que
## destraba un reto no lo cuenta `from`, sino `to`, y sus frases cambian por las de `texts`.
##
## El reparto se sortea una vez por zona y partida, y se guarda en `ZoneRecord`.

const GROUPS: Array[String] = ["npcs", "evidence", "points", "routes"]


static func generate(zone: ZoneDefinition, case_data: Dictionary, seed_value: int) -> Dictionary:
	var spec: Dictionary = zone.data.get("variation", {})
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("reparto_%s_%d" % [zone.id, seed_value])
	var layout: Dictionary = {"swap_secret": case_data.has("secret") and rng.randf() < 0.5}
	if zone.data.has("plan"):
		layout["plan"] = int(zone.data["plan"])
	if spec.is_empty():
		return layout
	for group: String in GROUPS:
		layout[group] = {}
	_deal(spec, layout, rng)
	for part: Dictionary in spec.get("sets", []):
		_deal(part, layout, rng)
	for options: Array in spec.get("bundles", []):
		var chosen: Dictionary = options[rng.randi_range(0, options.size() - 1)]
		for group: String in chosen:
			(layout[group] as Dictionary).merge(chosen[group])
	if spec.has("mine_spots"):
		var count: int = zone.points(_mines_key(zone)).size()
		layout["mines"] = _shuffled(spec["mine_spots"], rng).slice(0, count)
	return layout


static func _deal(part: Dictionary, layout: Dictionary, rng: RandomNumberGenerator) -> void:
	var spots: Array = _shuffled(part["spots"], rng)
	for group: String in GROUPS:
		for id: String in part.get(group, []):
			layout[group][id] = spots.pop_back()


## Copia de la zona con los objetos, las rutas y las minas de este reparto.
static func apply_to_zone(zone: ZoneDefinition, layout: Dictionary) -> ZoneDefinition:
	var geometry: Dictionary = {}
	geometry.merge(layout.get("points", {}))
	var routes: Dictionary = layout.get("routes", {})
	for key: String in routes:
		geometry[key] = _moved_route(zone.points(key), routes[key])
	if layout.has("mines"):
		geometry[_mines_key(zone)] = layout["mines"]
	return zone.with_geometry(geometry)


## Cambia en su sitio los datos del caso, recién leídos del archivo.
static func apply_to_case(case_data: Dictionary, layout: Dictionary) -> void:
	for group: String in ["npcs", "evidence"]:
		var placed: Dictionary = layout.get(group, {})
		for entry: Dictionary in case_data.get(group, []):
			if placed.has(entry["id"]):
				entry["pos"] = placed[entry["id"]]
	if layout.get("swap_secret", false) and case_data.has("secret"):
		_swap_secret(case_data)


static func _swap_secret(case_data: Dictionary) -> void:
	var secret: Dictionary = case_data["secret"]
	var nodes: Dictionary = case_data["dialogue"]
	for id: String in secret["texts"]:
		nodes[id]["text"] = secret["texts"][id]
	var heard: String = "oido_" + str(secret["from"])
	var heard_now: String = "oido_" + str(secret["to"])
	for id: String in nodes:
		# Lo que hablan los dos testigos entre sí de la historia no cambia.
		if nodes[id]["speaker"] in [secret["from"], secret["to"]]:
			continue
		for option: Dictionary in nodes[id]["options"]:
			var needs: Array = option["requires"]
			if needs.has(heard):
				needs[needs.find(heard)] = heard_now


static func _mines_key(zone: ZoneDefinition) -> String:
	# La primera ciudad monta sus minas sin pasar por `hazards`.
	return zone.data["hazards"]["mines"]["at"] if zone.data.has("hazards") else "mines"


## La ruta conserva su forma y pasa a empezar en `at`.
static func _moved_route(route: Array[Vector2], at: Array) -> Array:
	var shift: Vector2 = Vector2(float(at[0]), float(at[1])) - route[0]
	return route.map(func(point: Vector2) -> Array: return [point.x + shift.x, point.y + shift.y])


static func _shuffled(source: Array, rng: RandomNumberGenerator) -> Array:
	var result: Array = source.duplicate()
	for index: int in range(result.size() - 1, 0, -1):
		var other: int = rng.randi_range(0, index)
		var kept: Variant = result[index]
		result[index] = result[other]
		result[other] = kept
	return result
