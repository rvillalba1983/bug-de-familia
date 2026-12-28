class_name ZoneFuneral
extends Node
## Entierro de una pieza rota (ADR 0075): vienen vecinos, sueltan un discurso y a veces alguno
## se lleva los restos.

const DATA_PATH: String = "res://data/world/funeral.json"
const KIND_NAMES: Dictionary = {BodyPiece.Kind.HEAD: "head", BodyPiece.Kind.ARM: "arm", BodyPiece.Kind.LEG: "leg"}

## Valores provisionales, a ajustar al probar.
const REMAINS_TIME: float = 240.0
const CALL_RANGE: float = 1400.0
const GUESTS: int = 6
const SPEECHES: int = 3
const FIRST_SPEECH: float = 5.0
const SPEECH_TIME: float = 5.0
const RING: float = 85.0
const ORDER_INTERVAL: float = 1.5
const THIEF_CHANCE: float = 0.5
const THIEF_TIME: float = 14.0
const THIEF_RUN: float = 900.0
const CATCH_RANGE: float = 75.0
const ABANDON_RANGE: float = 1100.0
const RELIC_DAMAGE: float = 0.8
const RELIC_SCORE: float = 0.75
const GUEST_JOY: float = 6.0

var level: ZoneBase
var deeds: Deeds
## Lo que queda de la última pieza rota, a la espera de entierro.
var remains: Interactable
var guests: Array[String] = []
## Quien ha salido corriendo con los restos.
var thief: String = ""

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _kind: BodyPiece.Kind = BodyPiece.Kind.ARM
var _remains_left: float = 0.0
var _running: bool = false
var _spoken: int = 0
var _speeches: Array = []
var _speech_left: float = 0.0
var _order_left: float = 0.0
var _thief_left: float = 0.0


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	level.player.body.piece_destroyed.connect(_on_piece_destroyed)


func is_running() -> bool:
	return _running


func _on_piece_destroyed(slot: ModularBody.Slot) -> void:
	deeds.note(Deeds.PIECE_LOST, level.zone_definition().id)
	if _running or level.zone_pranks == null:
		return
	_clear_remains()
	_kind = ModularBody.kind_of(slot)
	_remains_left = REMAINS_TIME
	remains = level.zone_pranks.add_prop("restos", level.player.global_position, PrankProp.Kind.REMAINS)
	level.zone_pranks.prop_of(remains).show_piece(_kind, level.player.body.last_broken_variant)
	remains.custom_label = str(_data["label"]) % _name()
	remains.activated.connect(start)
	level.show_notice(str(_data["offer"]) % _name())


func start(_item: Interactable = null) -> void:
	if _running or level.is_in_combat():
		level.show_notice(tr("FUNERAL_NOT_NOW"))
		return
	_running = true
	_spoken = 0
	thief = ""
	_speech_left = FIRST_SPEECH
	_order_left = 0.0
	_speeches = (_data["speeches"][KIND_NAMES[_kind]] as Array).duplicate()
	guests = level.live_world.citizens_near(remains.global_position, CALL_RANGE).slice(0, GUESTS)
	level.show_notice(str(_data["start"]))


func _physics_process(delta: float) -> void:
	if not _running:
		if is_instance_valid(remains):
			_remains_left -= delta
			if _remains_left <= 0.0:
				_clear_remains()
		return
	if level.is_in_combat() or level.player.global_position.distance_to(remains.global_position) > ABANDON_RANGE:
		_cancel()
		return
	if not thief.is_empty():
		_chase(delta)
		return
	_order_left -= delta
	if _order_left <= 0.0:
		_order_left = ORDER_INTERVAL
		_gather()
	_speech_left -= delta
	if _speech_left <= 0.0:
		_speech_left = SPEECH_TIME
		_speak()


func _gather() -> void:
	for index: int in range(guests.size()):
		var guard: Guard = level.live_world.free_citizen(guests[index])
		var angle: float = PI * (0.1 + 0.8 * float(index) / maxf(float(guests.size() - 1), 1.0))
		var goal: Vector2 = remains.global_position - Vector2.from_angle(angle) * RING
		if guard != null and guard.global_position.distance_to(goal) > Player.RADIUS * 2.0:
			guard.settle_at([goal] as Array[Vector2])
			guard.investigate(goal)


func _speak() -> void:
	guests.assign(guests.filter(func(id: String) -> bool: return level.live_world.free_citizen(id) != null))
	if _spoken >= SPEECHES or guests.is_empty():
		_bury(true)
		return
	var line: String = _speeches.pop_at(_rng.randi_range(0, _speeches.size() - 1))
	level.live_world.say_from(_npc(guests[_spoken % guests.size()]), line)
	if guests.size() > 1:
		level.live_world.say_from(_npc(guests[(_spoken + 1) % guests.size()]), _pick("sobs"))
	_spoken += 1
	if _spoken == SPEECHES and guests.size() > 1 and _rng.randf() < THIEF_CHANCE:
		steal(guests[-1])


func steal(id: String) -> void:
	thief = id
	_thief_left = THIEF_TIME
	remains.visible = false
	var guard: Guard = level.live_world.free_citizen(id)
	var away: Vector2 = level.player.global_position.direction_to(guard.global_position)
	var floor_area: Rect2 = level.floor_rect()
	var goal: Vector2 = (guard.global_position + away * THIEF_RUN).clamp(floor_area.position, floor_area.end)
	guard.settle_at([goal] as Array[Vector2])
	guard.investigate(goal)
	level.live_world.say_from(_npc(id), _pick("thief_lines"))
	level.show_notice(str(_data["thief_grab"]))


func _chase(delta: float) -> void:
	_thief_left -= delta
	var guard: Guard = level.live_world.free_citizen(thief)
	if guard == null or guard.global_position.distance_to(level.player.global_position) <= CATCH_RANGE:
		thief = ""
		remains.visible = true
		level.show_notice(str(_data["caught"]))
		return
	if _thief_left <= 0.0:
		_bury(false)


## Con los restos hay lápida y recuerdo. Sin ellos, los aprovecha tu doble.
func _bury(with_remains: bool) -> void:
	var piece: BodyPiece = _forge_relic()
	if with_remains:
		var where: Vector2 = remains.global_position
		var grave: Interactable = level.zone_pranks.add_prop("tumba_%d" % deeds.count(Deeds.BURIED), where, PrankProp.Kind.GRAVE)
		grave.custom_label = str(_data["grave_label"])
		var epitaph: String = _pick("epitaphs") % _name().to_upper()
		grave.activated.connect(func(_item: Interactable) -> void: level.show_notice(epitaph))
		level.show_notice(str(_data["done" if _keep(piece) else "done_full"]))
		for id: String in guests:
			_npc(id).feel("alegria", GUEST_JOY)
		deeds.note(Deeds.BURIED, level.zone_definition().id, "", KIND_NAMES[_kind])
	else:
		level.zone_manager.pursuer.take_scrap(piece)
		level.show_notice(str(_data["stolen"]))
	_end()
	_clear_remains()


func _forge_relic() -> BodyPiece:
	var materials: Array = level.catalog.materials.keys()
	var objectives: Array = level.catalog.objectives.keys()
	var piece: BodyPiece = PieceForge.forge(
		level.catalog, str(materials[_rng.randi_range(0, materials.size() - 1)]),
		str(objectives[_rng.randi_range(0, objectives.size() - 1)]), _kind, RELIC_SCORE, _rng
	)
	piece.label = "%s: %s" % [_data["relic"], piece.label]
	piece.description = "%s %s" % [_data["relic_desc"], piece.description]
	piece.effects["damage_taken"] = float(piece.effects.get("damage_taken", 1.0)) * RELIC_DAMAGE
	return piece


func _keep(piece: BodyPiece) -> bool:
	for slot: int in ModularBody.Slot.values():
		if ModularBody.kind_of(slot as ModularBody.Slot) == piece.kind and level.player.body.add_spare(slot as ModularBody.Slot, piece):
			return true
	return false


## Se interrumpe, pero los restos siguen ahí para intentarlo luego.
func _cancel() -> void:
	remains.visible = true
	_end()
	level.show_notice(tr("FUNERAL_BROKEN"))


func _end() -> void:
	_running = false
	thief = ""
	guests.clear()


func _clear_remains() -> void:
	if is_instance_valid(remains):
		remains.queue_free()
	remains = null


func _name() -> String:
	return str(_data["names"][KIND_NAMES[_kind]])


func _npc(id: String) -> NpcState:
	return level.live_world.sim.npcs[id]


func _pick(key: String) -> String:
	var lines: Array = _data[key]
	return str(lines[_rng.randi_range(0, lines.size() - 1)])
