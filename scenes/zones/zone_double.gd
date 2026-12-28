class_name ZoneDouble
extends Node
## Tu doble en la zona actual (ADR 0070): recoge lo que dejas atrás, aparece, te sigue y pelea.

const DATA_PATH: String = "res://data/world/body_double.json"
const ID: String = "doble"

## Valores provisionales, a ajustar al probar.
const CHECK_INTERVAL: float = 0.3
## Hay que haber pasado a esta distancia de una pieza o de un muerto para que cuente.
const NEAR: float = 190.0
## Y haberse alejado esto para que se dé por abandonado.
const FAR: float = 480.0
const SCRAP_WAIT: float = 30.0
const SCRAP_SCORE: float = 0.3
const SPAWN_CLEARANCE: float = 700.0
const KEEP_AWAY: float = 260.0
const HUNT_INTERVAL: float = 2.5
const SPEAK_WAIT: float = 14.0
const SPEAK_TIME: float = 4.0
const SPEAK_RANGE: float = 520.0
## Si no hay pelea en este tiempo, se marcha y vuelve más tarde.
const VISIT_TIME: float = 90.0
const HEALTH: Dictionary = {
	Pursuer.Stage.WATCHER: 70.0, Pursuer.Stage.HUNTER: 110.0, Pursuer.Stage.WHOLE: 160.0,
}
const LINES: Dictionary = {
	Pursuer.Stage.WATCHER: "watch", Pursuer.Stage.HUNTER: "hunt", Pursuer.Stage.WHOLE: "whole",
}
const HEALTH_PER_GRUDGE: float = 20.0
const MAX_GRUDGE: int = 4
const DAMAGE: Dictionary = {
	Pursuer.Stage.WATCHER: 0.5, Pursuer.Stage.HUNTER: 0.8, Pursuer.Stage.WHOLE: 1.0,
}

var level: ZoneBase
var pursuer: Pursuer
var node: BodyDouble

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _lines: Dictionary = {}
## Piezas del suelo y muertos por los que has pasado: id -> nodo.
var _passed: Dictionary = {}
## Raza de los muertos por los que has pasado: su cadáver puede desaparecer antes.
var _races: Dictionary = {}
var _bubble: SpeechBubble
var _check_left: float = 0.0
var _scrap_left: float = 0.0
var _speak_left: float = 0.0
var _hunt_left: float = 0.0
var _visit_left: float = 0.0


func _ready() -> void:
	_lines = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	level.panel.thrown_away.connect(_on_thrown_away)


func _exit_tree() -> void:
	# Si te vas con él detrás, te alcanza en la zona siguiente.
	if is_present():
		pursuer.left = Pursuer.FOLLOW_WAIT


func is_present() -> bool:
	return is_instance_valid(node) and not node.is_down()


func _physics_process(delta: float) -> void:
	_scrap_left = maxf(_scrap_left - delta, 0.0)
	_speak_left = maxf(_speak_left - delta, 0.0)
	_check_left -= delta
	if _check_left <= 0.0:
		_check_left = CHECK_INTERVAL
		_look_for_leftovers()
		if not is_instance_valid(node) and pursuer.is_ready() and _is_calm():
			appear(_far_spot())
	if is_present():
		_follow(delta)


func _is_calm() -> bool:
	return not level.is_in_combat() and level.investigation.current_node.is_empty()


func _on_thrown_away(piece: BodyPiece) -> void:
	pursuer.take_yours(piece)
	_remark()


## Apunta aquello junto a lo que pasas y se lo queda cuando te alejas.
func _look_for_leftovers() -> void:
	var feet: Vector2 = level.player.global_position
	for id: String in level.items:
		var item: Interactable = level.items[id]
		# Las raras no se tocan: siguen en su sitio hasta que tengas hueco.
		if item.is_pickup() and item.kind != Interactable.Kind.PICKUP_RARE and not item.used:
			if item.global_position.distance_to(feet) <= NEAR:
				_passed[id] = item
	for enemy: Guard in level.guards():
		if enemy.is_down() and enemy != node and enemy.global_position.distance_to(feet) <= NEAR:
			var id: String = level.id_of_guard(enemy)
			if SpeciesCatalog.has(enemy.detector.faction) and not _races.has(id):
				_passed[id] = enemy
				_races[id] = enemy.detector.faction
	for id: String in _passed.keys():
		var left_behind: Variant = _passed[id]
		if is_instance_valid(left_behind) and (left_behind as Node2D).global_position.distance_to(feet) < FAR:
			continue
		_passed.erase(id)
		if _races.has(id):
			_take_from_dead(id)
		elif is_instance_valid(left_behind) and not (left_behind as Interactable).used:
			_take_pickup(left_behind as Interactable)


func _take_pickup(item: Interactable) -> void:
	item.mark_used()
	pursuer.take_yours(BodyPiece.new(ModularBody.kind_of(item.pickup_slots()[0])))
	_remark()


## De los muertos coge lo que le falta, y no más de una pieza cada cierto tiempo.
func _take_from_dead(id: String) -> void:
	var gaps: Array[ModularBody.Slot] = pursuer.missing()
	if _scrap_left > 0.0 or gaps.is_empty() or level.converted_ids.has(id):
		return
	_scrap_left = SCRAP_WAIT
	var objectives: Array = level.catalog.objectives.keys()
	pursuer.take_scrap(PieceForge.forge(
		level.catalog, SpeciesCatalog.material(_races[id]),
		str(objectives[_rng.randi_range(0, objectives.size() - 1)]),
		ModularBody.kind_of(gaps[_rng.randi_range(0, gaps.size() - 1)]), SCRAP_SCORE, _rng
	))
	_remark()


func _remark() -> void:
	if pursuer.parts.size() == Pursuer.WATCHER_PARTS and not is_instance_valid(node):
		level.ai.say_custom(_lines["formed"])
	elif pursuer.stage() == Pursuer.Stage.SCRAPS:
		level.ai.say_custom(_pick("gather") % pursuer.parts.size())


func _far_spot() -> Vector2:
	var feet: Vector2 = level.player.global_position
	var best: Vector2 = level.start_point()
	var spots: Array[Vector2] = level.open_spots()
	# El más cercano de los que no se ven, para que llegue pronto pero no salga de la nada.
	var best_gap: float = INF
	for spot: Vector2 in spots:
		var gap: float = spot.distance_to(feet)
		if gap >= SPAWN_CLEARANCE and gap < best_gap:
			best = spot
			best_gap = gap
	return best


func appear(at: Vector2) -> void:
	var stage: Pursuer.Stage = pursuer.stage()
	node = BodyDouble.new()
	var grudge: float = HEALTH_PER_GRUDGE * mini(pursuer.beaten, MAX_GRUDGE)
	node.make(pursuer.build_body(), HEALTH[stage] + grudge, DAMAGE[stage])
	level.add_double(ID, node, at)
	node.set_passive(stage == Pursuer.Stage.WATCHER)
	node.fell.connect(_on_fell)
	_bubble = SpeechBubble.new()
	_bubble.position = Vector2(0.0, -120.0)
	_bubble.visible = false
	node.add_child(_bubble)
	_visit_left = VISIT_TIME
	_hunt_left = 0.0
	_speak_left = 0.0


func _follow(delta: float) -> void:
	var gap: float = node.global_position.distance_to(level.player.global_position)
	if gap <= SPEAK_RANGE and _speak_left <= 0.0:
		_speak_left = SPEAK_WAIT
		_bubble.say(_line(), BodyDouble.TAIL, SPEAK_TIME)
	if node.is_alert() or node.state == Guard.State.STUNNED:
		_visit_left = VISIT_TIME
		return
	_visit_left -= delta
	if _visit_left <= 0.0:
		_leave()
		return
	_hunt_left -= delta
	if _hunt_left <= 0.0:
		_hunt_left = HUNT_INTERVAL
		_approach(gap)


## El mirón guarda las distancias; los demás van a por ti, estés donde estés.
func _approach(gap: float) -> void:
	var feet: Vector2 = level.player.global_position
	if not node.passive:
		node.investigate(feet)
	elif gap > KEEP_AWAY * 1.3:
		node.investigate(feet + feet.direction_to(node.global_position) * KEEP_AWAY)


func _leave() -> void:
	pursuer.left = Pursuer.RETRY_WAIT
	level.remove_entity(ID)
	node = null


func _line() -> String:
	if pursuer.beaten > 0 and _rng.randf() < 0.5:
		var text: String = _pick("again")
		return text % pursuer.beaten if text.contains("%d") else text
	return _pick(LINES[pursuer.stage()])


func _pick(key: String) -> String:
	var options: Array = _lines[key]
	return options[_rng.randi_range(0, options.size() - 1)]


## Recuperas lo que te quepa, primero lo mejor. Lo raro no se pierde: se lo queda él.
func _on_fell(_who: Guard) -> void:
	_bubble.clear()
	level.zone_manager.deeds.note(Deeds.DOUBLE_BEATEN, level.zone_definition().id)
	var returned: int = 0
	for piece: BodyPiece in pursuer.fall_apart():
		if _give_back(piece):
			returned += 1
		elif not piece.rare.is_empty():
			pursuer.take_yours(piece)
	if returned == 0:
		level.show_notice(tr("DOUBLE_BEATEN"))
	else:
		level.show_notice(tr("DOUBLE_BEATEN_PIECES") % returned)


func _give_back(piece: BodyPiece) -> bool:
	for slot: int in ModularBody.Slot.values():
		if ModularBody.kind_of(slot as ModularBody.Slot) == piece.kind and level.player.body.has_room(slot as ModularBody.Slot):
			return level.player.body.receive(slot as ModularBody.Slot, piece)
	return false
