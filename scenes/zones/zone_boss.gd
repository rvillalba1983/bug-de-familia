class_name ZoneBoss
extends Node2D
## El jefe de la zona (ADR 0071): te recibe hablando y se le puede convencer o vencer.
##
## Cada uno pelea con un truco propio (`trick` en `data/world/bosses.json`) que tiene su
## contra: alejarlo de los suyos, esperar a que se despliegue, no quedarse quieto...
## Los avisos en el suelo los dibuja este nodo.

const DATA_PATH: String = "res://data/world/bosses.json"
const ID: String = "jefe"
## Marcas del caso de la zona, que se guardan con ella.
const FIGHT: String = "jefe_pelea"
const CONVINCED: String = "jefe_convencido"
const BEATEN: String = "jefe_vencido"
const PIECE_TAKEN: String = "jefe_pieza"

## Valores provisionales, a ajustar al probar.
const HEALTH: float = 340.0
const DAMAGE_FACTOR: float = 1.25
## Lado del dibujo en pantalla: unas tres veces un vecino, contando sus objetos.
const ART_SIZE: float = 124.0
## Dibujo propio de cada jefe (ADR 0089), con las mismas cinco vistas que su raza.
const ART: String = "jefe_%s"
const STUN_FACTOR: float = 0.4
const REMARK_RANGE: float = 620.0
## Segundos sin perseguirte para que vuelva a su sitio con la vida entera.
const CALM_TIME: float = 8.0
const FIRST_TRICK: float = 2.0
const CHARGE_SPEED: float = 950.0
const CHARGE_HIT: float = 52.0
const PIECE_OFFSET: Vector2 = Vector2(0.0, 46.0)
const COLOR_WARNING: Color = Color(1.0, 0.2, 0.15, 0.55)
const FOLDED: Vector2 = Vector2(0.12, 1.0)

var level: ZoneBase
var data: Dictionary = {}
var fighter: Guard

var _home: Vector2 = Vector2.ZERO
var _seen: bool = false
var _calm: float = 0.0
var _trick_left: float = FIRST_TRICK
var _bubble: SpeechBubble
## Truco en curso: cuánto le queda y dónde.
var _busy_left: float = 0.0
var _mark: Vector2 = Vector2.ZERO
var _charging: bool = false
var _was_healing: bool = false


static func load_all() -> Dictionary:
	return DataFile.load_dictionary(DATA_PATH)


func build() -> void:
	_home = _throne()
	if _has(CONVINCED) or not _has(BEATEN):
		_sit()
	if (_has(CONVINCED) or _has(BEATEN)) and not _has(PIECE_TAKEN):
		_leave_piece()


func _has(flag: String) -> bool:
	return level.investigation.has_flag(flag)


## El punto abierto más lejano de la entrada principal: hay que ir a buscarlo.
func _throne() -> Vector2:
	var best: Vector2 = level.start_point()
	for spot: Vector2 in level.open_spots():
		if spot.distance_to(level.start_point()) > best.distance_to(level.start_point()):
			best = spot
	return best


func _sit() -> void:
	level.investigation.clear_flag(FIGHT)
	var art: String = ZoneBase.ART_FOLDER + ART % data["race"] + ".svg"
	var node: Interactable = level.investigation.add_visitor({
		"id": ID, "name": data["name"], "race": data["race"], "patient": true,
		"pos": [_home.x, _home.y], "dialogue": "jefe_hola",
		"later": [{"requires": [CONVINCED], "dialogue": "jefe_amigo"}],
		"art": [art, ART_SIZE, ART_SIZE, 1],
	}, _dialogue())
	node.drawn_when_used = true
	(level.investigation.bubbles[ID] as Node2D).position.y = -ART_SIZE


## Tres preguntas absurdas. Un fallo y se acaba la conversación por las malas.
func _dialogue() -> Dictionary:
	var rounds: Array = data["rounds"]
	var nodes: Dictionary = {
		"jefe_hola": _node(data["intro"], [
			_option("Hablemos como personas, o como lo que seamos", "jefe_0"),
			_option("Menos palabras y más tortas", "", FIGHT),
			_option("Me he equivocado de sitio", ""),
		]),
		"jefe_mal": _node(data["wrong"], [_option("Uy", "", FIGHT)]),
		"jefe_trato": _node(data["deal"], [_option("Un placer, jefe", "")]),
		"jefe_amigo": _node(data["friend"], [_option("Hasta otra", "")]),
	}
	for index: int in range(rounds.size()):
		var next: String = "jefe_%d" % (index + 1)
		var good: Dictionary = _option(rounds[index]["right"], next)
		if index == rounds.size() - 1:
			good = _option(rounds[index]["right"], "jefe_trato", CONVINCED)
		var options: Array = (rounds[index]["wrong"] as Array).map(
			func(text: String) -> Dictionary: return _option(text, "jefe_mal")
		)
		# La buena no está siempre en el mismo sitio, ni cambia al volver a preguntar.
		options.insert(posmod(hash(rounds[index]["text"]), options.size() + 1), good)
		nodes["jefe_%d" % index] = _node(rounds[index]["text"], options)
	return nodes


func _node(text: String, options: Array) -> Dictionary:
	return {"speaker": ID, "text": text, "options": options}


func _option(text: String, next: String, mark: String = "") -> Dictionary:
	return {"text": text, "next": next, "requires": [], "sets": [] if mark.is_empty() else [mark]}


func _physics_process(delta: float) -> void:
	if fighter == null:
		_watch_talk()
	elif is_instance_valid(fighter) and not fighter.is_down():
		_follow_fight(delta)


## Las respuestas se aplican al cerrar la conversación, que tiene el juego en pausa.
func _watch_talk() -> void:
	if _has(FIGHT):
		start_fight()
	elif _has(CONVINCED) and not _has(PIECE_TAKEN) and not level.items.has(_piece_item()):
		_leave_piece()
	elif not _seen and level.investigation.npc_nodes.has(ID):
		if level.player.global_position.distance_to(_home) <= REMARK_RANGE:
			_seen = true
			if not _has(CONVINCED):
				level.ai.say_custom(data["remark"])


func start_fight() -> void:
	level.investigation.clear_flag(FIGHT)
	level.investigation.remove_visitor(ID)
	fighter = level.add_boss(ID, data["race"], _home, ART % data["race"])
	fighter.visual.individual_scale = ART_SIZE / (GuardVisual.ART_HEIGHT * CharacterScale.value)
	fighter.full_health = HEALTH
	fighter.health = HEALTH
	fighter.stun_factor = STUN_FACTOR
	fighter.attack.weapon = fighter.attack.weapon.duplicate()
	fighter.attack.weapon["damage"] = float(fighter.attack.weapon["damage"]) * DAMAGE_FACTOR
	fighter.fell.connect(_on_fell)
	_bubble = SpeechBubble.new()
	_bubble.position = Vector2(0.0, -ART_SIZE)
	_bubble.visible = false
	fighter.add_child(_bubble)
	_calm = 0.0
	_trick_left = FIRST_TRICK
	fighter.join_fight()
	level.gags.play(&"jefe", fighter)


func _follow_fight(delta: float) -> void:
	if _busy_left > 0.0 or _charging:
		_go_on(delta)
		return
	if not fighter.is_alert():
		_calm = 0.0 if fighter.state == Guard.State.STUNNED else _calm + delta
		if _calm >= CALM_TIME:
			_give_up()
		return
	_calm = 0.0
	if data["trick"]["k"] == "vote":
		_vote(delta)
		return
	_trick_left -= delta
	if _trick_left <= 0.0:
		_start_trick()


## Te has escapado: vuelve a su sitio y habrá que empezar de nuevo.
func _give_up() -> void:
	level.remove_entity(ID)
	fighter = null
	_sit()


func _start_trick() -> void:
	var trick: Dictionary = data["trick"]
	_trick_left = float(trick["every"])
	var feet: Vector2 = level.player.global_position
	var gap: float = fighter.global_position.distance_to(feet)
	match str(trick["k"]):
		"crew":
			for friend: Guard in _friends(float(trick["range"])).slice(0, int(trick["count"])):
				friend.join_fight()
		"fold":
			fighter.damage_factor = 0.0
			_busy_left = float(trick["time"])
			_scale_art(FOLDED)
		"seize":
			if gap > float(trick["near"]):
				_trick_left = 1.0
				return
			level.actions.block_all(float(trick["time"]))
		"echo":
			_mark = feet
			_busy_left = float(trick["delay"])
		"charge":
			_mark = fighter.global_position + fighter.global_position.direction_to(feet) * float(trick["reach"])
			_mark = Detector.ray_end(
				fighter.global_position, _mark, get_world_2d(), PhysicsLayers.WALLS | PhysicsLayers.LOW_COVER
			)
			_busy_left = float(trick["windup"])
			fighter.set_physics_process(false)
	_bubble.say(data["cry"], Color.BLACK, 2.2)
	queue_redraw()


func _friends(radius: float) -> Array:
	if level.live_world == null:
		return []
	return level.citizens_near(data["race"], fighter.global_position, radius).filter(
		func(friend: Guard) -> bool: return not friend.is_alert()
	)


func _go_on(delta: float) -> void:
	if _charging:
		_charge(delta)
		return
	_busy_left -= delta
	if _busy_left > 0.0:
		return
	match str(data["trick"]["k"]):
		"fold":
			_unfold()
		"echo":
			_answer_back()
		"charge":
			_charging = true
	queue_redraw()


## Se despliega a tu lado, y entonces se le puede pegar.
func _unfold() -> void:
	fighter.damage_factor = 1.0
	_scale_art(Vector2.ONE)
	var feet: Vector2 = level.player.global_position
	var spot: Vector2 = feet - level.player.facing * float(data["trick"]["near"])
	if level.nav.is_walkable(spot):
		fighter.global_position = spot


func _answer_back() -> void:
	var trick: Dictionary = data["trick"]
	if level.player.global_position.distance_to(_mark) <= float(trick["radius"]):
		level.player.receive_hit(float(trick["damage"]), level.rng, null)


func _charge(delta: float) -> void:
	var trick: Dictionary = data["trick"]
	fighter.global_position = fighter.global_position.move_toward(_mark, CHARGE_SPEED * delta)
	var hit: bool = fighter.global_position.distance_to(level.player.global_position) <= CHARGE_HIT
	if hit:
		level.player.receive_hit(float(trick["damage"]), level.rng, fighter)
	if hit or fighter.global_position.is_equal_approx(_mark):
		_stop_charge()
		# Si falla, se queda mareado: es el momento de pegarle.
		if not hit:
			fighter.stun(float(trick["rest"]) / STUN_FACTOR)


func _stop_charge() -> void:
	_charging = false
	fighter.set_physics_process(true)
	queue_redraw()


## Con sus votantes cerca se cura; lejos de ellos, no.
func _vote(delta: float) -> void:
	var trick: Dictionary = data["trick"]
	var healing: bool = (
		fighter.health < HEALTH and _friends(float(trick["range"])).size() >= int(trick["voters"])
	)
	if healing:
		fighter.health = minf(fighter.health + float(trick["heal"]) * delta, HEALTH)
		if not _was_healing:
			_bubble.say(data["cry"], Color.BLACK, 3.0)
	_was_healing = healing


func _scale_art(value: Vector2) -> void:
	fighter.visual.bend = value
	fighter.queue_redraw()


func _on_fell(_who: Guard) -> void:
	if _charging or not fighter.is_physics_processing():
		_stop_charge()
	_busy_left = 0.0
	_bubble.clear()
	_scale_art(Vector2.ONE)
	_home = fighter.global_position
	level.investigation.set_flag(BEATEN)
	level.show_notice(data["beaten"])
	_leave_piece()
	queue_redraw()


func _piece_id() -> String:
	return RarePieces.boss_piece(data["race"])


func _piece_item() -> String:
	return RarePieces.ITEM_PREFIX + _piece_id()


## Se queda en el suelo hasta que te quepa, también si vuelves otro día.
func _leave_piece() -> void:
	var id: String = _piece_item()
	level.add_rare_item(id, _home + PIECE_OFFSET, RarePieces.slots_of(_piece_id()))
	(level.items[id] as Interactable).activated.connect(
		func(_item: Interactable) -> void: level.investigation.set_flag(PIECE_TAKEN)
	)


func _draw() -> void:
	if fighter == null or not is_instance_valid(fighter):
		return
	match str(data["trick"]["k"]):
		"echo":
			if _busy_left > 0.0:
				var radius: float = float(data["trick"]["radius"])
				draw_circle(_mark, radius, Color(COLOR_WARNING, 0.22))
				draw_arc(_mark, radius, 0.0, TAU, 40, COLOR_WARNING, 4.0)
		"charge":
			if _busy_left > 0.0:
				draw_line(fighter.global_position, _mark, COLOR_WARNING, CHARGE_HIT)
