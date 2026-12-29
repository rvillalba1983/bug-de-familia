class_name ZoneGrux
extends Node
## Los Grux roban y cobran (ADR 0101): se tragan tus repuestos y pasan a por las piezas hipotecadas.
## Si le pegas al ladrón, o si llueve ácido cerca (huele a azufre), vomita lo robado.

const STATE: String = "grux_belly"
const DEBT: String = "grux_debt"
const TASTE: String = "bad_taste"
const MORTGAGE: String = "mortgaged"

## Valores provisionales, a ajustar al probar.
const HIT_CHANCE: float = 0.3
const PICK_CHECK: float = 30.0
const PICK_CHANCE: float = 0.3
const PICK_RANGE: float = 190.0
const PICK_REST: float = 300.0
const RUN_TIME: float = 45.0
const RUN_DISTANCE: float = 900.0
const ORDER_INTERVAL: float = 1.5
const SULPHUR_RANGE: float = 420.0
const DEBT_TIME: float = 300.0
const COLLECT_RANGE: float = 1600.0
const COLLECT_REACH: float = 120.0
const COLLECT_TIME: float = 60.0
const BITE: float = 45.0

## Las pruebas lo apagan para que nadie robe por azar.
static var auto_steal: bool = true

var level: ZoneBase
var manager: Node
## Quien viene a cobrar, o vacío.
var collector: String = ""

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _watched: Dictionary = {}
var _run_left: float = 0.0
var _order_left: float = 0.0
var _pick_left: float = PICK_CHECK
var _collect_left: float = 0.0


func build() -> void:
	_data = ZoneTraits.data_of("grux")
	_rng.randomize()
	# Lo que un ladrón se llevó en una visita anterior ya no se recupera.
	if not _belly().is_empty() and thief() == null:
		_escape()


func _physics_process(delta: float) -> void:
	for enemy: Guard in level.guards():
		if enemy.detector.faction == "grux" and not _watched.has(enemy):
			_watched[enemy] = true
			enemy.struck.connect(_on_struck.bind(enemy))
			enemy.attacked.connect(_on_attacked.bind(enemy))
			enemy.tree_exiting.connect(func() -> void: _watched.erase(enemy))
	_order_left -= delta
	if not _belly().is_empty():
		_follow_thief(delta)
		return
	_pick_left -= delta
	if _pick_left <= 0.0:
		_pick_left = PICK_CHECK
		if auto_steal and _rng.randf() < PICK_CHANCE:
			_pickpocket()
	_tick_debt(delta)


## Ese vecino está robando o cobrando: no recibe otras órdenes.
func is_busy_with(id: String) -> bool:
	return id == collector or (not id.is_empty() and str(_belly().get("id", "")) == id)


func thief() -> Guard:
	return level.guard_by_id(str(_belly().get("id", "")))


## Se traga uno de tus repuestos. Las piezas raras se le atragantan.
func steal(enemy: Guard) -> bool:
	if not _belly().is_empty():
		return false
	var body: ModularBody = level.player.body
	if body.total(TASTE) > 0.0:
		_say(enemy, "disgust")
		return false
	var choices: Array = []
	for slot: int in ModularBody.Slot.values():
		for piece: BodyPiece in body.spares(slot as ModularBody.Slot):
			if piece.rare.is_empty():
				choices.append([slot, piece])
	if choices.is_empty():
		return false
	var choice: Array = choices[_rng.randi_range(0, choices.size() - 1)]
	var piece: BodyPiece = choice[1]
	body.spares(choice[0] as ModularBody.Slot).erase(piece)
	body.changed.emit()
	manager.oddities[STATE] = {
		"id": level.id_of_guard(enemy), "zone": level.zone_definition().id, "piece": piece.to_dict(),
	}
	_run_left = RUN_TIME
	_order_left = 0.0
	_say(enemy, "steal")
	level.show_notice(_data["notices"]["stolen"] % _name(piece))
	return true


## Lo devuelve con babas. Si no te cabe, se queda dentro.
func vomit() -> bool:
	var piece: BodyPiece = BodyPiece.from_dict(_belly().get("piece"))
	if piece == null or not level.player.body.keep(piece):
		return false
	var enemy: Guard = thief()
	manager.oddities.erase(STATE)
	_pick_left = PICK_REST
	if enemy != null:
		_say(enemy, "vomit")
	level.show_notice(_data["notices"]["back"] % _name(piece))
	return true


func _on_struck(enemy: Guard) -> void:
	if auto_steal and _rng.randf() < HIT_CHANCE:
		steal(enemy)


func _on_attacked(enemy: Guard) -> void:
	var id: String = level.id_of_guard(enemy)
	if id == collector:
		collector = ""
	if str(_belly().get("id", "")) == id:
		vomit()


## Un vecino Grux que pasaba por tu lado mete la mano y echa a correr.
func _pickpocket() -> void:
	if not level.zone_fame.is_calm():
		return
	for enemy: Guard in level.citizens_near("grux", level.player.global_position, PICK_RANGE):
		if level.live_world.free_citizen(level.id_of_guard(enemy)) != null and steal(enemy):
			return


func _follow_thief(delta: float) -> void:
	var enemy: Guard = thief()
	if enemy == null:
		_escape()
		return
	var feet: Vector2 = level.player.global_position
	if _smells_sulphur() and enemy.global_position.distance_to(feet) <= SULPHUR_RANGE and vomit():
		return
	if enemy.is_alert() or enemy.is_down():
		return
	_run_left -= delta
	if _run_left <= 0.0:
		_escape()
		return
	if _order_left <= 0.0:
		_order_left = ORDER_INTERVAL
		var away: Vector2 = enemy.global_position + feet.direction_to(enemy.global_position) * RUN_DISTANCE
		var area: Rect2 = level.floor_rect().grow(-120.0)
		enemy.investigate(away.clamp(area.position, area.end))


func _escape() -> void:
	var piece: BodyPiece = BodyPiece.from_dict(_belly().get("piece"))
	manager.oddities.erase(STATE)
	_pick_left = PICK_REST
	if piece != null:
		level.show_notice(_data["notices"]["lost"] % _name(piece))


func _smells_sulphur() -> bool:
	return level.zone_hazards != null and level.zone_hazards.rain != null and level.zone_hazards.rain.raining


## Llevar puesta una pieza hipotecada acaba trayendo a un cobrador, si en la zona viven Grux.
func _tick_debt(delta: float) -> void:
	var slot: int = mortgaged_slot()
	if slot < 0:
		collector = ""
		return
	if collector.is_empty():
		manager.oddities[DEBT] = float(manager.oddities.get(DEBT, 0.0)) + delta
		if manager.oddities[DEBT] >= DEBT_TIME and level.zone_fame.is_calm():
			call_collector()
		return
	var enemy: Guard = level.live_world.free_citizen(collector)
	_collect_left -= delta
	if enemy == null or _collect_left <= 0.0:
		collector = ""
		manager.oddities[DEBT] = DEBT_TIME * 0.5
		return
	if not level.zone_fame.is_calm():
		return
	if enemy.global_position.distance_to(level.player.global_position) <= COLLECT_REACH:
		collect(enemy)
	elif _order_left <= 0.0:
		_order_left = ORDER_INTERVAL
		enemy.investigate(level.player.global_position)


func mortgaged_slot() -> int:
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = level.player.body.equipped(slot as ModularBody.Slot)
		if piece != null and piece.effects.has(MORTGAGE):
			return slot
	return -1


func call_collector() -> bool:
	for enemy: Guard in level.citizens_near("grux", level.player.global_position, COLLECT_RANGE):
		var id: String = level.id_of_guard(enemy)
		if level.live_world.free_citizen(id) == null or level.live_world.is_borrowed(id):
			continue
		collector = id
		_collect_left = COLLECT_TIME
		_say(enemy, "collect")
		level.show_notice(_data["notices"]["coming"])
		return true
	return false


## Se cobra con tu peor repuesto. Si no tienes, muerde la pieza y la deuda sigue.
func collect(enemy: Guard) -> void:
	collector = ""
	manager.oddities[DEBT] = 0.0
	var body: ModularBody = level.player.body
	var slot: ModularBody.Slot = mortgaged_slot() as ModularBody.Slot
	var debt: BodyPiece = body.equipped(slot)
	var worst: BodyPiece = null
	var from: int = -1
	for other: int in ModularBody.Slot.values():
		for piece: BodyPiece in body.spares(other as ModularBody.Slot):
			if piece.rare.is_empty() and (worst == null or piece.durability < worst.durability):
				worst = piece
				from = other
	if worst == null:
		_say(enemy, "seize")
		level.show_notice(_data["notices"]["seized"] % _name(debt))
		# El mordisco nunca rompe la pieza: sería una muerte por sorpresa.
		debt.durability = maxf(debt.durability - BITE, minf(debt.durability, 10.0))
	else:
		body.spares(from as ModularBody.Slot).erase(worst)
		debt.effects.erase(MORTGAGE)
		_say(enemy, "paid")
		level.show_notice(_data["notices"]["paid"] % _name(worst))
	body.changed.emit()


func _belly() -> Dictionary:
	return manager.oddities.get(STATE, {})


func _name(piece: BodyPiece) -> String:
	return piece.label if not piece.label.is_empty() else "pieza sin nombre"


func _say(enemy: Guard, key: String) -> void:
	var lines: Array = _data[key]
	level.zone_traits.say(enemy, lines[_rng.randi_range(0, lines.size() - 1)])
