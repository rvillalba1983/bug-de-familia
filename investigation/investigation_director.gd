class_name InvestigationDirector
extends Node
## Caso investigable: pruebas, conversaciones, deducciones y consecuencias.
## El estado es interno: el jugador no ve ningún diario, conforme al diseño.

signal outcome_reached(result: String)
signal flags_changed
## Se ha elegido esta respuesta en un diálogo.
signal option_chosen(option: Dictionary)
signal known_changed
signal spoke(npc_id: String, at: Vector2)

const CASE_PATH: String = "res://data/investigation/case_01.json"
const OUTCOMES: Array[String] = ["paz", "tregua", "guerra"]
const HEAR_RANGE: float = 380.0
const AMBIENT_LINE_TIME: float = 3.6
const OBSERVATION_RANGE: float = 200.0
## Tiempo provisional hasta que el conflicto estalla si nadie interviene.
const NEGLECT_LIMIT: float = 600.0
const TENSION_WARNING: float = 420.0
const ZONE_START_X: float = 1100.0
## Para quien no pertenece a una raza con datos, como las máquinas.
const COLOR_OTHER_RACE: Color = Color("#8fbf60")
## Avisos por insistir con lo mismo antes de llegar a las manos (P-35).
const WARNINGS_BEFORE_FIGHT: int = 2
const COLOR_EVIDENCE_NEAR: float = 1.0

var level: Sandbox
var case_path: String = CASE_PATH
## Misiones cortas de la zona (ADR 0110); vacío si no tiene.
var missions_path: String = ""
## Comprueba las condiciones `when` de una respuesta: devuelve la que falla, o vacío.
var unmet: Callable = Callable()
## Las zonas genéricas no montan caso: solo tienen mundo vivo.
var enabled: bool = true
var case_data: Dictionary = {}
## Reparto de esta partida (ADR 0063). Vacío: el caso tal como está escrito.
var layout: Dictionary = {}
## Da el nodo del personaje guionado de una zona, para los `npcs` con `actor`.
var actor_lookup: Callable
var flags: Dictionary = {}
## Cosas descubiertas (retos conocidos): no son lo mismo que los flags,
## que marcan lo completado. P-32: el chat solo enseña lo descubierto.
var known: Dictionary = {}
var neglect_time: float = 0.0
var zone_entered: bool = false
## Añade a una respuesta quién la vota (ADR 0077). Recibe las opciones y devuelve una nota por cada una.
var annotate: Callable = Callable()
var current_node: String = ""
var answer_time_left: float = 0.0
var bar: ConversationBar
var bubbles: Dictionary = {}
var npc_nodes: Dictionary = {}
## Personajes de paso, que no forman parte del caso.
var visitors: Dictionary = {}

## Repeticiones por pregunta: al agotarla desaparece, y a la tercera salta la pelea (ADR 0090).
var _option_uses: Dictionary = {}
var _option_limits: Dictionary = {}
var _warnings: Dictionary = {}

var _ambient_index: int = 0
var _line_index: int = 0
var _line_time: float = 0.0
var _observed: Dictionary = {}
var _announced: bool = false
var _tension_warned: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not enabled:
		return
	case_data = CaseFile.read(case_path, missions_path, layout)
	if case_data.is_empty():
		return
	bar = ConversationBar.new()
	add_child(bar)
	_build_world()


func _unhandled_input(event: InputEvent) -> void:
	if current_node.is_empty():
		return
	if event.is_action_pressed(&"close_panel") and not event.is_echo() and answer_time_left <= 0.0:
		_close()
		get_viewport().set_input_as_handled()
		return
	for index: int in range(ActionSystem.MAX_KEYS):
		if event.is_action_pressed(StringName("action_%d" % (index + 1))):
			choose(index)
			return


func _process(delta: float) -> void:
	if not enabled:
		return
	_tick_answer_limit(delta)
	if get_tree().paused:
		return
	if level.player.global_position.x >= float(case_data.get("start_x", ZONE_START_X)):
		zone_entered = true
	tick_ambient(delta)
	advance_neglect(delta)
	_observe_nearby()


func validate() -> Array[String]:
	var problems: Array[String] = []
	if not enabled:
		return problems
	var npc_ids: Array = case_data["npcs"].map(func(npc: Dictionary) -> String: return npc["id"])
	var nodes: Dictionary = case_data["dialogue"]
	for npc: Dictionary in case_data["npcs"]:
		if not nodes.has(npc["dialogue"]):
			problems.append("npcs.%s.dialogue: no existe" % npc["id"])
		for later: Dictionary in npc.get("later", []):
			if not nodes.has(later["dialogue"]):
				problems.append("npcs.%s.later: no existe %s" % [npc["id"], later["dialogue"]])
	for id: String in nodes:
		if not npc_ids.has(nodes[id]["speaker"]):
			problems.append("dialogue.%s.speaker: no existe" % id)
		for option: Dictionary in nodes[id]["options"]:
			if not (option["next"] as String).is_empty() and not nodes.has(option["next"]):
				problems.append("dialogue.%s: destino %s no existe" % [id, option["next"]])
	return problems


func set_flag(flag: String) -> void:
	flags[flag] = true
	flags_changed.emit()


## Para quien pone varias marcas de golpe: avisa una sola vez y comprueba el desenlace.
func announce_flags() -> void:
	flags_changed.emit()
	_check_outcome()


func clear_flag(flag: String) -> void:
	flags.erase(flag)


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func set_known(key: String) -> void:
	if not known.has(key):
		known[key] = true
		known_changed.emit()


func has_known(key: String) -> bool:
	return known.has(key)


func clear_known(key: String) -> void:
	if known.has(key):
		known.erase(key)
		known_changed.emit()


func is_resolved() -> bool:
	for result: String in OUTCOMES:
		if has_flag(result):
			return true
	return false


func examine(evidence_id: String) -> void:
	for evidence: Dictionary in case_data["evidence"]:
		if evidence["id"] == evidence_id:
			set_flag(evidence_id)
			level.ai.bubble.say(evidence["text"], Color.WHITE, 6.0)
			return


func open_dialogue(npc_id: String) -> void:
	if npc_nodes.has(npc_id):
		var node: Variant = npc_nodes[npc_id]
		if is_instance_valid(node) and node is Interactable and (node as Interactable).used:
			return
	for npc: Dictionary in case_data["npcs"]:
		if npc["id"] == npc_id:
			level.pause.begin_modal()
			_show_node(_entry_node(npc))
			return


## `later` cambia la conversación inicial cuando se cumplen sus marcas.
func _entry_node(npc: Dictionary) -> String:
	for later: Dictionary in npc.get("later", []):
		if meets(later):
			return later["dialogue"]
	return npc["dialogue"]


## Las máquinas y quienes no tienen cuerpo no se enfadan por insistir (`patient`).
func _is_patient(npc_id: String) -> bool:
	for npc: Dictionary in case_data["npcs"]:
		if npc["id"] == npc_id:
			return npc.get("patient", false)
	return false


func available_options(node_id: String) -> Array:
	var result: Array = []
	var options: Array = case_data["dialogue"][node_id]["options"]
	for index: int in range(options.size()):
		var option: Dictionary = options[index]
		if _option_exhausted(node_id, index):
			continue
		if meets(option):
			result.append(option)
	return result


func _option_key(node_id: String, index: int) -> String:
	return "%s|%d" % [node_id, index]


func _option_exhausted(node_id: String, index: int) -> bool:
	var key: String = _option_key(node_id, index)
	if not _option_limits.has(key):
		return false
	return int(_option_uses.get(key, 0)) > int(_option_limits[key])


func choose(index: int) -> void:
	if current_node.is_empty():
		return
	var options: Array = available_options(current_node)
	if index < 0 or index >= options.size():
		return
	var option: Dictionary = options[index]
	var original: int = _original_option_index(current_node, option)
	if original >= 0 and _register_option_use(current_node, original):
		_exhaust_option()
		return
	if option.get("cost_piece", false):
		pay_one_spare()
	for flag: String in option["sets"]:
		flags[flag] = true
	option_chosen.emit(option)
	flags_changed.emit()
	_check_outcome()
	var next_node: String = option["next"]
	if next_node.is_empty():
		_close()
	else:
		_show_node(next_node)


func _original_option_index(node_id: String, option: Dictionary) -> int:
	var options: Array = case_data["dialogue"][node_id]["options"]
	for index: int in range(options.size()):
		if options[index] == option:
			return index
	return -1


func _register_option_use(node_id: String, index: int) -> bool:
	if not _tires(node_id, index):
		return false
	var key: String = _option_key(node_id, index)
	if not _option_limits.has(key):
		_option_limits[key] = level.rng.randi_range(2, 5)
	var uses: int = int(_option_uses.get(key, 0)) + 1
	_option_uses[key] = uses
	return uses > int(_option_limits[key])


## Solo cansan las preguntas repetidas que no llevan a nada más: ni despedirse ni avanzar el caso.
func _tires(node_id: String, index: int) -> bool:
	var nodes: Dictionary = case_data["dialogue"]
	var option: Dictionary = nodes[node_id]["options"][index]
	if _is_patient(nodes[node_id]["speaker"]) or not str(option["text"]).contains("?"):
		return false
	if not (option["sets"] as Array).is_empty() or str(option["next"]).is_empty():
		return false
	for answer: Dictionary in nodes[option["next"]]["options"]:
		if not (answer["sets"] as Array).is_empty() or not str(answer["next"]).is_empty():
			return false
	return true


## P-35: la pregunta agotada desaparece con una queja; a la tercera, pelea.
func _exhaust_option() -> void:
	var speaker: String = case_data["dialogue"][current_node]["speaker"]
	var warnings: int = int(_warnings.get(speaker, 0)) + 1
	_warnings[speaker] = warnings
	if warnings > WARNINGS_BEFORE_FIGHT:
		_close()
		_attack_speaker(speaker)
		return
	var key: String = "CASE_THREAT" if warnings == WARNINGS_BEFORE_FIGHT else "CASE_ANNOYED"
	_show_node(current_node, tr(key))


func _attack_speaker(speaker: String) -> void:
	if level.has_method("attack_dialogue_speaker"):
		level.call("attack_dialogue_speaker", speaker)
		return
	if level.live_world != null and level.live_world.citizens.has(speaker):
		level.attack_citizen(level.live_world.citizens[speaker])


func tick_ambient(delta: float) -> void:
	_line_time -= delta
	if _line_time > 0.0:
		return
	_line_time = AMBIENT_LINE_TIME
	var groups: Array = case_data["ambient"].filter(meets)
	if groups.is_empty():
		return
	_ambient_index = _ambient_index % groups.size()
	var lines: Array = groups[_ambient_index]["lines"]
	if _line_index >= lines.size():
		_line_index = 0
		_ambient_index = (_ambient_index + 1) % groups.size()
		lines = groups[_ambient_index]["lines"]
	var line: Array = lines[_line_index]
	_line_index += 1
	_speak_ambient(line[0], line[1])


func advance_neglect(delta: float) -> void:
	if is_resolved() or not zone_entered:
		return
	neglect_time += delta
	if neglect_time >= TENSION_WARNING and not _tension_warned:
		_tension_warned = true
		level.show_notice(_notice("tension", "CASE_TENSION"))
	if neglect_time >= NEGLECT_LIMIT:
		flags["guerra"] = true
		_check_outcome()


func to_dict() -> Dictionary:
	# Las huellas de los progenitores muertos llevan además su sitio y su texto.
	var details: Dictionary = {}
	for flag: String in flags:
		if flags[flag] is Dictionary:
			details[flag] = flags[flag]
	return {"flags": flags.keys(), "flag_details": details, "known": known.keys(), "neglect": neglect_time, "zone": zone_entered}


func restore(data: Dictionary) -> void:
	flags.clear()
	for flag: Variant in data.get("flags", []):
		flags[flag] = true
	flags.merge(data.get("flag_details", {}), true)
	known.clear()
	for key: Variant in data.get("known", []):
		known[key] = true
	neglect_time = float(data.get("neglect", 0.0))
	zone_entered = bool(data.get("zone", false))
	_announced = is_resolved()
	_apply_outcome_look()


func meets(entry: Dictionary) -> bool:
	for flag: String in entry.get("requires", []):
		if not has_flag(flag):
			return false
	for flag: String in entry.get("forbids", []):
		if has_flag(flag):
			return false
	if entry.has("when") and unmet.is_valid() and not str(unmet.call(entry["when"])).is_empty():
		return false
	return not entry.get("cost_piece", false) or _has_spare()


func _has_spare() -> bool:
	for slot: int in ModularBody.Slot.values():
		if not level.player.body.spares(slot as ModularBody.Slot).is_empty():
			return true
	return false


func pay_one_spare() -> void:
	for slot: int in ModularBody.Slot.values():
		if not level.player.body.spares(slot as ModularBody.Slot).is_empty():
			level.player.body.discard_spare(slot as ModularBody.Slot, 0)
			return


## En un encuentro tenso, callar también es responder: se elige la última opción.
func _tick_answer_limit(delta: float) -> void:
	if answer_time_left <= 0.0:
		return
	answer_time_left -= delta
	if answer_time_left <= 0.0 and not current_node.is_empty():
		choose(available_options(current_node).size() - 1)


## Devuelve 0 si la conversación no tiene límite de tiempo.
func _roll_answer_limit(node: Dictionary) -> float:
	if not node.has("limit"):
		return 0.0
	var limits: Array = node["limit"]
	return level.rng.randf_range(float(limits[0]), float(limits[1]))


## `line` sustituye lo que dice el nodo cuando el otro se ha hartado.
func _show_node(node_id: String, line: String = "") -> void:
	current_node = node_id
	var node: Dictionary = case_data["dialogue"][node_id]
	answer_time_left = _roll_answer_limit(node)
	if answer_time_left > 0.0:
		level.show_notice(tr("UI_ANSWER_NOW"))
	var said: String = str(node["text"]) if line.is_empty() else line
	var text: String = level.ai.nicknames.resolve(said, node["speaker"], level.rng)
	_bubble_for(node["speaker"]).say(text, Color.BLACK, 3600.0)
	spoke.emit(node["speaker"], _bubble_for(node["speaker"]).global_position)
	var entries: Array = []
	var options: Array = available_options(node_id)
	var notes: Array = annotate.call(options) if annotate.is_valid() else []
	for index: int in range(options.size()):
		var note: String = "" if notes.is_empty() else str(notes[index])
		entries.append([str(options[index]["text"]) + note, choose.bind(index)])
	bar.show_options(entries)


func _close() -> void:
	var speaker: String = case_data["dialogue"][current_node]["speaker"]
	_bubble_for(speaker).clear()
	current_node = ""
	answer_time_left = 0.0
	bar.clear()
	level.pause.end_modal()


func _bubble_for(npc_id: String) -> SpeechBubble:
	return bubbles[npc_id]


func _speak_ambient(npc_id: String, text: String) -> void:
	var npc: Node2D = npc_nodes[npc_id]
	if is_instance_valid(npc) and level.player.global_position.distance_to(npc.global_position) <= HEAR_RANGE:
		_bubble_for(npc_id).say(text, Color.BLACK, AMBIENT_LINE_TIME - 0.3)
		spoke.emit(npc_id, npc.global_position)


func _observe_nearby() -> void:
	for evidence: Dictionary in case_data["evidence"]:
		var id: String = evidence["id"]
		if _observed.has(id) or has_flag(id):
			continue
		var at: Array = evidence["pos"]
		var point: Vector2 = Vector2(float(at[0]), float(at[1]))
		if level.player.global_position.distance_to(point) <= OBSERVATION_RANGE:
			_observed[id] = true
			level.ai.say_custom(evidence["observation"])


func _check_outcome() -> void:
	for result: String in OUTCOMES:
		if has_flag(result):
			_apply_outcome_look()
			if not _announced:
				_announced = true
				level.show_notice(_notice(result, "CASE_OUTCOME_%s" % result))
			outcome_reached.emit(result)
			if level.fight.phase == FightDirector.Phase.CALM and current_node.is_empty():
				level.autosave()
			return


## Cada caso puede traer sus propios avisos en `notices`.
func _notice(id: String, default_key: String) -> String:
	return str((case_data.get("notices", {}) as Dictionary).get(id, tr(default_key)))


## Alguien de paso que no es del caso (ADR 0062). Se quita con `remove_visitor`.
func add_visitor(npc: Dictionary, dialogue: Dictionary) -> Interactable:
	(case_data["npcs"] as Array).append(npc)
	(case_data["dialogue"] as Dictionary).merge(dialogue, true)
	visitors[npc["id"]] = true
	return _build_npc(npc)


func remove_visitor(npc_id: String) -> void:
	(npc_nodes[npc_id] as Node).queue_free()
	npc_nodes.erase(npc_id)
	bubbles.erase(npc_id)
	visitors.erase(npc_id)
	case_data["npcs"] = (case_data["npcs"] as Array).filter(
		func(npc: Dictionary) -> bool: return npc["id"] != npc_id
	)


func _apply_outcome_look() -> void:
	var tint: Color = Color.WHITE
	if has_flag("guerra"):
		tint = Color(1.0, 0.45, 0.45)
	elif has_flag("paz") or has_flag("tregua"):
		tint = Color(0.75, 1.0, 0.8)
	for npc_id: String in npc_nodes:
		if is_instance_valid(npc_nodes[npc_id]) and not visitors.has(npc_id):
			(npc_nodes[npc_id] as Node2D).modulate = tint


func _build_world() -> void:
	for npc: Dictionary in case_data["npcs"]:
		_build_npc(npc)
	for evidence: Dictionary in case_data["evidence"]:
		_spawn(evidence, Interactable.Kind.EVIDENCE, Color.TRANSPARENT)


func _build_npc(npc: Dictionary) -> Interactable:
	var race: String = npc["race"]
	var color: Color = SpeciesCatalog.color(race) if SpeciesCatalog.has(race) else COLOR_OTHER_RACE
	var item: Interactable = _spawn(npc, Interactable.Kind.NPC, color)
	npc_nodes[npc["id"]] = item
	var bubble: SpeechBubble = SpeechBubble.new()
	bubble.position = Vector2(0.0, -120.0 if npc.get("actor", false) else -60.0)
	bubble.visible = false
	item.add_child(bubble)
	bubbles[npc["id"]] = bubble
	return item


func _spawn(entry: Dictionary, kind: Interactable.Kind, color: Color) -> Interactable:
	var item: Interactable = Interactable.new()
	var at: Array = entry["pos"]
	item.setup(entry["id"], kind, Vector2(float(at[0]), float(at[1])))
	item.custom_label = entry["name"]
	item.custom_color = color
	item.reusable = true
	item.art_entry = entry.get("art", [])
	item.activated.connect(level.on_item_activated)
	if entry.get("actor", false):
		item.position = Vector2.ZERO
		item.body_hidden = true
		(actor_lookup.call(entry["id"]) as Node2D).add_child(item)
	else:
		level.actors.add_child(item)
	return item
