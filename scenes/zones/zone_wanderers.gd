class_name ZoneWanderers
extends Node
## Grupos errantes que están ahora en la zona (ADR 0062): los dibuja, los pasea, te dan el
## alto y ejecuta lo que decidas en la conversación. Lo que dura más que la visita lo
## guarda `Wanderers`, que es del mundo entero.

## Marcas que ponen las respuestas de `data/world/wanderers.json`.
const FIGHT: String = "pelea"
const HUNT: String = "caza"
const TIP: String = "pista"
const GIFT: String = "regalo"
const EXCUSE: String = "recuerda_regalo"

## Valores provisionales, a ajustar al probar.
const STOP_RANGE: float = 170.0
const SIGHT_RANGE: float = 620.0
const SPAWN_CLEARANCE: float = 700.0
const WALK_SPEED: float = 75.0
const LEAVE_SPEED: float = 150.0
const ARRIVED: float = 4.0
const ART_SIZE: float = 77.0
## Segundos sin que nadie del grupo te persiga para dar la pelea por terminada.
const CALM_TIME: float = 6.0
const FIGHTER_SPREAD: float = 46.0
## Cuántas veces cuela el mismo cuento antes de que escarmienten.
const FOOLED: int = 2
const RECALLED: int = 2
const AI_CHANCE: float = 0.7
## Segundos de más para contestar por cada recuerdo que hay que leer.
const READ_TIME: float = 4.0

var level: ZoneBase
var wanderers: Wanderers

## Por grupo: {node, goal, path, index, leaving, stopped, seen}.
var _present: Dictionary = {}
## Por grupo: {fighters, calm, at}.
var _fights: Dictionary = {}
var _fight_count: int = 0


func build() -> void:
	wanderers.moved.connect(_on_moved)
	wanderers.clashed.connect(_on_clashed)
	for id: String in wanderers.in_zone(_zone_id()):
		_enter(id, _quiet_spot())


func _exit_tree() -> void:
	for id: String in _fights:
		wanderers.held.erase(id)


func node_of(id: String) -> Interactable:
	return _present[id]["node"] if _present.has(id) else null


func fighters_of(id: String) -> Array:
	return _fights[id]["fighters"] if _fights.has(id) else []


func _physics_process(delta: float) -> void:
	for id: String in _present.keys():
		_apply_answers(id)
	for id: String in _present.keys():
		_walk(id, delta)
	for id: String in _fights.keys():
		_follow_fight(id, delta)
	_check_meetings()


func _zone_id() -> String:
	return level.zone_definition().id


func _data(id: String) -> Dictionary:
	return wanderers.groups[id]


## Marca de un grupo dentro del caso de la zona.
func _flag(id: String, mark: String) -> String:
	return "%s_%s" % [id, mark]


## Un sitio de paso lejos del jugador, para no aparecerle encima.
func _quiet_spot() -> Vector2:
	var spots: Array[Vector2] = level.open_spots()
	var feet: Vector2 = level.player.global_position
	var far: Array[Vector2] = spots.filter(
		func(at: Vector2) -> bool: return at.distance_to(feet) >= SPAWN_CLEARANCE
	)
	var choices: Array[Vector2] = spots if far.is_empty() else far
	return choices[level.rng.randi_range(0, choices.size() - 1)]


func _enter(id: String, at: Vector2) -> void:
	var data: Dictionary = _data(id)
	var case: InvestigationDirector = level.investigation
	var entry: Dictionary = {
		"id": id, "name": data["name"], "race": data["race"], "patient": true, "pos": [at.x, at.y],
		"dialogue": _flag(id, "alto"),
		"later": [
			{"requires": [_flag(id, Wanderers.BEATEN)], "dialogue": _flag(id, "vencido")},
			{"requires": [_flag(id, Wanderers.FRIEND)], "dialogue": _flag(id, "amigo")},
			{"requires": [_flag(id, Wanderers.ANGRY)], "dialogue": _flag(id, "enfado")},
		],
		"art": _art(id),
	}
	_sync_memory(id)
	for mark: String in [FIGHT, HUNT, TIP, GIFT, EXCUSE]:
		case.clear_flag(_flag(id, mark))
	var node: Interactable = case.add_visitor(entry, _dialogue(id))
	node.drawn_when_used = true
	_present[id] = {
		"node": node, "goal": at, "path": PackedVector2Array(), "index": 0,
		"leaving": false, "stopped": false, "seen": false,
	}


## Las conversaciones se escriben con nombres cortos, comunes a todos los grupos.
func _dialogue(id: String) -> Dictionary:
	var result: Dictionary = {}
	var nodes: Dictionary = _data(id)["dialogue"]
	for key: String in nodes:
		var node: Dictionary = (nodes[key] as Dictionary).duplicate(true)
		node["speaker"] = id
		for option: Dictionary in node["options"]:
			if not str(option["next"]).is_empty():
				option["next"] = _flag(id, option["next"])
			option["sets"] = (option["sets"] as Array).map(func(mark: String) -> String: return _flag(id, mark))
		result[_flag(id, key)] = node
	_add_history(id, result)
	return result


## Lo que les has hecho cambia lo que dicen y lo que se creen (ADR 0112).
func _add_history(id: String, nodes: Dictionary) -> void:
	var recall: String = recall_text(id)
	for key: String in ["alto", "enfado", "amigo", "vencido"]:
		var node: Dictionary = nodes[_flag(id, key)]
		if recall.is_empty():
			continue
		node["text"] += " " + recall
		if node.has("limit"):
			var extra: float = READ_TIME * mini(wanderers.history_of(id).size(), RECALLED)
			node["limit"] = (node["limit"] as Array).map(func(time: float) -> float: return time + extra)
	if wanderers.times(id, Wanderers.SENT) >= FOOLED:
		for node: Dictionary in nodes.values():
			for option: Dictionary in node["options"]:
				if (option["sets"] as Array).has(_flag(id, HUNT)):
					option["sets"] = []
					option["next"] = _flag(id, "escarmentados")
	if wanderers.times(id, Wanderers.THRASHING) >= FOOLED:
		for option: Dictionary in nodes[_flag(id, "vencido")]["options"]:
			if option["next"] == _flag(id, "perdon"):
				option["sets"] = []
				option["next"] = _flag(id, "no_cuela")
	if wanderers.times(id, Wanderers.GIFT) > wanderers.times(id, EXCUSE):
		(nodes[_flag(id, "enfado")]["options"] as Array).push_front({
			"text": tr("WANDER_REMEMBER_GIFT"), "next": _flag(id, "por_el_regalo"), "requires": [],
			"sets": [_flag(id, Wanderers.FRIEND), _flag(id, EXCUSE)],
		})


## Lo que sacan a relucir al verte: lo más reciente, sin repetir lo que ya dice el saludo.
func recall_text(id: String) -> String:
	var lines: Dictionary = _data(id)["recall"]
	var said: Array[String] = []
	for what: String in wanderers.history_of(id):
		if lines.has(what) and said.size() < RECALLED:
			var count: int = wanderers.times(id, what)
			var times_text: String = tr("WANDER_ONCE") if count == 1 else tr("WANDER_TIMES") % count
			said.append(str(lines[what]).replace("{veces}", times_text))
	return " ".join(said)


func _note(id: String, what: String) -> void:
	wanderers.note(id, what)
	_refresh_dialogue(id)


func _refresh_dialogue(id: String) -> void:
	if _present.has(id):
		(level.investigation.case_data["dialogue"] as Dictionary).merge(_dialogue(id), true)


## Una de tus IAs se ofrece a contestar por ti. Según cómo sea, ayuda, sabotea o cualquiera sabe.
func _offer_ai(id: String) -> void:
	_refresh_dialogue(id)
	var speakers: Array = level.ai.team.speakers()
	if speakers.is_empty() or level.rng.randf() > AI_CHANCE:
		return
	add_ai_option(id, speakers[level.rng.randi_range(0, speakers.size() - 1)])


func add_ai_option(id: String, ai_id: String) -> void:
	var data: Dictionary = wanderers.ais[ai_id]
	var helps: bool = data["style"] == "ayuda" or (data["style"] == "mezcla" and level.rng.randf() < 0.5)
	var nodes: Dictionary = level.investigation.case_data["dialogue"]
	var ai_name: String = level.ai.team.ais[ai_id]["name"]
	var answer: String = _flag(id, "ia_bien" if helps else "ia_mal")
	nodes[answer]["text"] = tr("WANDER_AI_SAYS") % [ai_name, data["line"], _data(id)["dialogue"]["ia_bien" if helps else "ia_mal"]["text"]]
	var start: String = _flag(id, "enfado" if wanderers.remembers(id, Wanderers.ANGRY) else "alto")
	var options: Array = nodes[start]["options"]
	# La última es callarse, que es lo que pasa si se acaba el tiempo.
	options.insert(options.size() - 1, {
		"text": tr("WANDER_LET_AI") % ai_name, "next": answer, "requires": [],
		"sets": [_flag(id, Wanderers.FRIEND if helps else Wanderers.ANGRY)],
	})


## Manda lo que recuerda el grupo, no lo que quedó guardado en la zona.
func _sync_memory(id: String) -> void:
	for memory: String in Wanderers.MEMORIES:
		if wanderers.remembers(id, memory):
			level.investigation.flags[_flag(id, memory)] = true
		else:
			level.investigation.clear_flag(_flag(id, memory))


func _art(id: String) -> Array:
	return [
		"res://art/shared/%s.svg" % SpeciesCatalog.art(_data(id)["race"]),
		ART_SIZE, ART_SIZE, wanderers.size_of(id),
	]


func _remove(id: String) -> void:
	level.investigation.remove_visitor(id)
	_present.erase(id)


func _on_moved(id: String, from_zone: String, to_zone: String) -> void:
	if from_zone == _zone_id():
		_leave(id, level.zone_definition().entry_point(to_zone))
	elif to_zone == _zone_id():
		if _present.has(id):
			_remove(id)
		_enter(id, _quiet_spot() if from_zone.is_empty() else level.zone_definition().entry_point(from_zone))


func _leave(id: String, exit: Vector2) -> void:
	if not _present.has(id):
		return
	var state: Dictionary = _present[id]
	state["leaving"] = true
	(state["node"] as Interactable).mark_used()
	_go_to(state, exit)


func _on_clashed(winner: String, loser: String, zone_id: String) -> void:
	_sync_memory(winner)
	_sync_memory(loser)
	var text: String = tr("WANDER_CLASH") % [_data(winner)["name"], _data(loser)["name"]]
	if zone_id != _zone_id():
		level.ai.say_custom(text)
		return
	level.show_notice(text)
	if _present.has(loser):
		var from: Vector2 = (_present[loser]["node"] as Node2D).position
		_leave(loser, _farthest_exit(from))


func _farthest_exit(from: Vector2) -> Vector2:
	var best: Vector2 = from
	for corridor: Dictionary in level.zone_definition().corridors():
		var at: Vector2 = level.zone_definition().entry_point_of(corridor)
		if at.distance_to(from) > best.distance_to(from):
			best = at
	return best


func _go_to(state: Dictionary, goal: Vector2) -> void:
	state["goal"] = goal
	state["path"] = level.nav.find_path((state["node"] as Node2D).position, goal)
	state["index"] = 0


func _walk(id: String, delta: float) -> void:
	var state: Dictionary = _present[id]
	var node: Interactable = state["node"]
	var path: PackedVector2Array = state["path"]
	while state["index"] < path.size() and node.position.distance_to(path[state["index"]]) <= ARRIVED:
		state["index"] += 1
	if state["index"] < path.size():
		var speed: float = LEAVE_SPEED if state["leaving"] else WALK_SPEED
		node.position = node.position.move_toward(path[state["index"]], speed * delta)
	elif state["leaving"]:
		_remove(id)
	else:
		var spots: Array[Vector2] = level.open_spots()
		_go_to(state, spots[level.rng.randi_range(0, spots.size() - 1)])


## Agachado no te ven, y nadie te da el alto en plena pelea ni con otra conversación abierta.
func _check_meetings() -> void:
	var busy: bool = (
		not level.investigation.current_node.is_empty()
		or level.player.is_crouching or level.is_in_combat()
	)
	for id: String in _present:
		var state: Dictionary = _present[id]
		if state["leaving"]:
			continue
		var gap: float = (state["node"] as Node2D).global_position.distance_to(level.player.global_position)
		if gap <= SIGHT_RANGE and not state["seen"]:
			state["seen"] = true
			level.ai.say_custom(_data(id)["remark"])
		if busy or state["stopped"] or gap > STOP_RANGE or not _stops_you(id):
			continue
		state["stopped"] = true
		_offer_ai(id)
		level.investigation.open_dialogue(id)
		return


## Con los amigos hablas si quieres, y los que ya derrotaste no se te acercan.
func _stops_you(id: String) -> bool:
	return not wanderers.remembers(id, Wanderers.FRIEND) and not wanderers.remembers(id, Wanderers.BEATEN)


## Las respuestas se aplican al cerrar la conversación, que tiene el juego en pausa.
func _apply_answers(id: String) -> void:
	var case: InvestigationDirector = level.investigation
	for memory: String in Wanderers.MEMORIES:
		if case.has_flag(_flag(id, memory)) and not wanderers.remembers(id, memory):
			_remember(id, memory)
			if memory == Wanderers.ANGRY:
				_note(id, Wanderers.INSULT)
	if _take(id, GIFT):
		_note(id, Wanderers.GIFT)
	if _take(id, EXCUSE):
		_note(id, EXCUSE)
	if _take(id, TIP):
		level.zone_manager.hear_about_zone(_data(id)["tip_zone"])
	if _take(id, HUNT):
		wanderers.hunt(id)
		_note(id, Wanderers.SENT)
	if _take(id, FIGHT):
		_start_fight(id)


func _take(id: String, mark: String) -> bool:
	var found: bool = level.investigation.has_flag(_flag(id, mark))
	level.investigation.clear_flag(_flag(id, mark))
	return found


func _remember(id: String, memory: String) -> void:
	wanderers.remember(id, memory)
	_sync_memory(id)


## El dibujo del grupo se cambia por gente de verdad, con la que se puede pelear.
func _start_fight(id: String) -> void:
	var at: Vector2 = (_present[id]["node"] as Node2D).position
	_remove(id)
	wanderers.held[id] = true
	_remember(id, Wanderers.ANGRY)
	_fight_count += 1
	var fighters: Array[Guard] = []
	for index: int in range(wanderers.size_of(id)):
		var spot: Vector2 = at + Vector2((index - 1) * FIGHTER_SPREAD, 0.0)
		if not level.nav.is_walkable(spot):
			spot = at
		# Cada pelea estrena nombres: los caídos se guardan y no deben volver a contar.
		var fighter_id: String = "%s_%d_%d_%d" % [id, int(level.zone_manager.world_seconds), _fight_count, index]
		var fighter: Guard = level.add_citizen(fighter_id, _data(id)["race"], spot, level.floor_rect())
		fighter.fell.connect(func(_who: Guard) -> void: wanderers.lose_member(id))
		fighter.join_fight()
		fighters.append(fighter)
	_fights[id] = {"fighters": fighters, "calm": 0.0, "at": at}


func _follow_fight(id: String, delta: float) -> void:
	var fight: Dictionary = _fights[id]
	var standing: Array[Guard] = []
	for fighter: Variant in fight["fighters"]:
		if is_instance_valid(fighter) and not (fighter as Guard).is_down():
			standing.append(fighter as Guard)
	if standing.is_empty():
		_end_fight(id)
		_remember(id, Wanderers.BEATEN)
		wanderers.note(id, Wanderers.THRASHING)
		wanderers.scatter(id)
		_reward(id)
		return
	fight["at"] = standing[0].global_position
	var chasing: bool = standing.any(
		func(fighter: Guard) -> bool: return fighter.is_alert() or fighter.state == Guard.State.STUNNED
	)
	fight["calm"] = 0.0 if chasing else float(fight["calm"]) + delta
	if fight["calm"] < CALM_TIME:
		return
	for fighter: Guard in standing:
		level.remove_entity(level.id_of_guard(fighter))
	_end_fight(id)
	wanderers.note(id, Wanderers.RAN_AWAY)
	_enter(id, fight["at"])
	_present[id]["stopped"] = true


func _end_fight(id: String) -> void:
	_fights.erase(id)
	wanderers.held.erase(id)


func _reward(id: String) -> void:
	var piece: BodyPiece = level.reward_battle_piece(_data(id)["race"])
	var key: String = "WANDER_BEATEN" if piece == null else "WANDER_BEATEN_PIECE"
	level.show_notice(tr(key) % _data(id)["name"])
