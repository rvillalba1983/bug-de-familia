class_name ZoneChallenges
extends Node
## Retos de una zona, leídos del archivo de su caso (`data/investigation/`).
## Todo el estado vive en las marcas de la investigación, que se guardan con la partida.
##
## Secciones que lee del caso, todas opcionales salvo `challenges`:
## - `challenges`: {id, name, done, ai, goal}. `goal` es {flags} y/o {area: [x, y, w, h]};
##   si están las dos, hacen falta las dos. `at` dice hacia dónde mandar al jugador.
## - `objects`: {id, name, pos, sets, requires, forbids, crouch, missing, done, noise, art,
##   reusable, when, cost_piece}. `when` son condiciones de `ZoneShortMissions`. `missing` es un texto o {marca que falta: texto}, con «crouch» para agacharse.
## - `doors`: {id, rect, flag, name, noise}. Se abren al ponerse su marca.
## - `noises`: {flag, at, radius}. Ruido al ponerse una marca, por ejemplo desde un diálogo.
## - `gone`: {actor, flag, notice}. Marca al caer o convertirse un personaje guionado.

signal challenge_completed(id: String)

const DOOR_HEIGHT: float = 110.0
const WAR_BATTLE: String = "batalla_guerra"
const TRUCE_FLAGS: Array[String] = ["paz", "tregua"]

var level: ZoneBase
var case_data: Dictionary = {}
var objects: Dictionary = {}
var doors: Dictionary = {}
## Los interiores no cambian: se calculan una vez.
var _indoors: Array[Rect2] = []

var _applying_save: bool = false
var _noises_done: Dictionary = {}
var _truce_applied: bool = false


## Las puertas cerradas tienen que estar en la rejilla antes de montar la zona.
static func door_rects_of(data: Dictionary) -> Array[Rect2]:
	var result: Array[Rect2] = []
	for entry: Dictionary in data.get("doors", []):
		result.append(_to_rect(entry["rect"]))
	return result


func build() -> void:
	for entry: Dictionary in case_data.get("doors", []):
		var door: Wall = level.add_case_door(_to_rect(entry["rect"]), DOOR_HEIGHT)
		door.label_key = str(entry["name"])
		var skin: String = _skin_of(entry["id"])
		if not skin.is_empty():
			door.dress(skin)
		doors[entry["id"]] = door
	for entry: Dictionary in case_data.get("objects", []):
		var at: Array = entry["pos"]
		var item: Interactable = Interactable.new()
		item.setup(entry["id"], Interactable.Kind.TERMINAL, Vector2(float(at[0]), float(at[1])))
		item.custom_label = str(entry["name"])
		item.reusable = true
		item.art_entry = entry.get("art", [])
		level.actors.add_child(item)
		item.activated.connect(_use_object.bind(entry))
		objects[entry["id"]] = item


## Las puertas de una misión corta llevan su nombre delante; las demás son del recinto del caso.
func _skin_of(door_id: String) -> String:
	for room: Dictionary in case_data.get("enclosures", []):
		if door_id.begins_with(str(room["id"]) + "_"):
			return str(room["skin"])
	return level.zone_definition().wall_skin()


func ids() -> Array[String]:
	var result: Array[String] = []
	for entry: Dictionary in case_data["challenges"]:
		result.append(str(entry["id"]))
	return result


func is_done(id: String) -> bool:
	return level.investigation.has_flag(id)


## P-32: solo los retos conocidos y sin completar.
func pending_names() -> Array[String]:
	var result: Array[String] = []
	for entry: Dictionary in case_data["challenges"]:
		if not is_done(entry["id"]) and level.investigation.has_known(entry["id"]):
			result.append(str(entry["name"]))
	return result


func discover_next() -> void:
	for id: String in ids():
		if not is_done(id) and not level.investigation.has_known(id):
			level.investigation.set_known(id)
			return


## Aplica al mundo lo que dicen las marcas. Se puede repetir sin efectos dobles.
func apply_flags() -> void:
	for entry: Dictionary in case_data.get("doors", []):
		var door: Wall = doors[entry["id"]]
		if door.is_open or not level.investigation.has_flag(entry["flag"]):
			continue
		level.open_case_door(door, _to_rect(entry["rect"]))
		if not _applying_save:
			_make_noise(_to_rect(entry["rect"]).get_center(), entry)
	for entry: Dictionary in case_data.get("objects", []):
		var item: Interactable = objects[entry["id"]]
		if not item.used and not entry.get("reusable", false) and _all_set(entry.get("sets", [])):
			item.reusable = false
			item.mark_used()
	for entry: Dictionary in case_data.get("noises", []):
		if level.investigation.has_flag(entry["flag"]) and not _noises_done.has(entry["flag"]):
			_noises_done[entry["flag"]] = true
			if not _applying_save:
				var at: Array = entry["at"]
				level.noise_bus.emit_noise(Vector2(float(at[0]), float(at[1])), float(entry["radius"]))
	_apply_truce()
	_start_war()


## El primer reto sin hacer y hacia dónde queda, para Ma-Ma-Matriz.
func next_route() -> Dictionary:
	for entry: Dictionary in case_data["challenges"]:
		if is_done(entry["id"]):
			continue
		var at: Variant = _place_of_challenge(entry)
		if at != null:
			return {"meta": str(entry["name"]).to_lower(), "dir": _compass((at as Vector2) - level.player.global_position)}
	return {}


## Dónde se cumple un reto: su sala o el objeto que pone la marca que falta.
func _place_of(goal: Dictionary) -> Variant:
	for flag: String in goal.get("flags", []):
		if level.investigation.has_flag(flag):
			continue
		for entry: Dictionary in case_data.get("objects", []):
			if (entry.get("sets", []) as Array).has(flag):
				return Vector2(float(entry["pos"][0]), float(entry["pos"][1]))
	return _to_rect(goal["area"]).get_center() if goal.has("area") else null


func _place_of_challenge(entry: Dictionary) -> Variant:
	return Vector2(float(entry["at"][0]), float(entry["at"][1])) if entry.has("at") else _place_of(entry["goal"])


func _compass(to: Vector2) -> String:
	if absf(to.x) > absf(to.y):
		return "este" if to.x > 0.0 else "oeste"
	return "sur" if to.y > 0.0 else "norte"


func closed_doors() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for entry: Dictionary in case_data.get("doors", []):
		if not (doors[entry["id"]] as Wall).is_open:
			result.append(_to_rect(entry["rect"]))
	return result


func open_nearest_door(from: Vector2) -> void:
	var best: Dictionary = {}
	for entry: Dictionary in case_data.get("doors", []):
		if (doors[entry["id"]] as Wall).is_open:
			continue
		var gap: float = _to_rect(entry["rect"]).get_center().distance_to(from)
		if best.is_empty() or gap < _to_rect(best["rect"]).get_center().distance_to(from):
			best = entry
	if not best.is_empty():
		level.investigation.set_flag(best["flag"])


## Con paz o tregua, los vigilantes de la zona dejan de atacar.
func _apply_truce() -> void:
	if _truce_applied or not TRUCE_FLAGS.any(is_done):
		return
	_truce_applied = true
	for enemy: Guard in level.hostile_actors():
		enemy.set_passive(true)


## La guerra estalla de verdad: una batalla entre los dos bandos, una sola vez.
func _start_war() -> void:
	if not is_done("guerra") or is_done(WAR_BATTLE) or _applying_save:
		return
	if not BattleDirector.auto_start or level.battles == null or not level.live_world.started:
		return
	level.investigation.flags[WAR_BATTLE] = true
	level.battles.begin()


## Un personaje guionado ha caído o lo han convertido.
func on_actor_gone(actor_id: String) -> void:
	var node: Variant = level.investigation.npc_nodes.get(actor_id)
	if is_instance_valid(node):
		(node as Interactable).mark_used()
	for entry: Dictionary in case_data.get("gone", []):
		if entry["actor"] != actor_id or level.investigation.has_flag(entry["flag"]):
			continue
		level.investigation.set_flag(entry["flag"])
		if entry.has("notice"):
			level.show_notice(str(entry["notice"]))


## Al cargar, lo que ya pasó no vuelve a hacer ruido.
func apply_saved_flags() -> void:
	_applying_save = true
	apply_flags()
	_applying_save = false


func _physics_process(_delta: float) -> void:
	for entry: Dictionary in case_data["challenges"]:
		if not is_done(entry["id"]) and _goal_met(entry["goal"]):
			_complete(entry)


func _goal_met(goal: Dictionary) -> bool:
	if not _all_set(goal.get("flags", [])):
		return false
	return not goal.has("area") or _to_rect(goal["area"]).has_point(level.player.global_position)


func _complete(entry: Dictionary) -> void:
	var id: String = entry["id"]
	level.investigation.set_flag(id)
	level.investigation.clear_known(id)
	level.show_notice(str(entry["done"]))
	level.ai.say_custom(str(entry["ai"]))
	challenge_completed.emit(id)
	if level.fight.phase == FightDirector.Phase.CALM:
		level.autosave()


func _use_object(item: Interactable, entry: Dictionary) -> void:
	level.player.gesture_for(item.kind, item.item_id)
	var missing: String = _missing_text(entry)
	if not missing.is_empty():
		level.show_notice(missing)
		return
	level.show_notice(str(entry["done"]))
	_make_noise(item.global_position, entry)
	if entry.get("cost_piece", false):
		level.investigation.pay_one_spare()
	for flag: String in entry.get("sets", []):
		level.investigation.flags[flag] = true
	level.investigation.announce_flags()


## Texto de lo primero que falta para usar el objeto; vacío si se puede usar.
func _missing_text(entry: Dictionary) -> String:
	var lacking: String = ""
	for flag: String in entry.get("requires", []):
		if lacking.is_empty() and not level.investigation.has_flag(flag):
			lacking = flag
	if lacking.is_empty() and entry.get("crouch", false) and not level.player.is_crouching:
		lacking = "crouch"
	if lacking.is_empty():
		lacking = level.short_missions.first_unmet(entry.get("when", []))
	if lacking.is_empty() and not level.investigation.meets(entry):
		lacking = "forbids"
	if lacking.is_empty():
		return ""
	var texts: Variant = entry["missing"]
	return str(texts.get(lacking, lacking)) if texts is Dictionary else str(texts)


func _make_noise(at: Vector2, entry: Dictionary) -> void:
	var radius: float = float(entry.get("noise", 0.0))
	if radius > 0.0:
		level.noise_bus.emit_noise(at, radius)


func _all_set(flags: Array) -> bool:
	return flags.all(func(flag: String) -> bool: return level.investigation.has_flag(flag))


## Interiores de la zona: las áreas donde se cumple algún reto.
func indoor_rects() -> Array[Rect2]:
	if not _indoors.is_empty():
		return _indoors
	var result: Array[Rect2] = []
	for entry: Dictionary in case_data["challenges"]:
		if (entry["goal"] as Dictionary).has("area"):
			result.append(_to_rect(entry["goal"]["area"]))
	for room: Dictionary in case_data.get("enclosures", []):
		for part: Array in room["inside"]:
			result.append(_to_rect(part))
	_indoors = result
	return result


static func _to_rect(value: Array) -> Rect2:
	return Rect2(float(value[0]), float(value[1]), float(value[2]), float(value[3]))
