class_name ZoneCult
extends Node
## Culto a tu brazo (ADR 0081): unos vecinos adoran una pieza que tiraste. Puedes ser su dios,
## desmentirlo o pedir que te la devuelvan.

const DATA_PATH: String = "res://data/world/cult.json"
const STATE: String = "cult"
const FOUNDED: String = "cults"
const KIND_NAMES: Dictionary = {BodyPiece.Kind.HEAD: "head", BodyPiece.Kind.ARM: "arm", BodyPiece.Kind.LEG: "leg"}

## Valores provisionales, a ajustar al probar.
const FOUND_CHANCE: float = 0.4
const MAX_CULTS: int = 3
const BIRTH_WAIT: float = 45.0
const FOLLOWERS: int = 5
const RING: float = 95.0
const ORDER_INTERVAL: float = 2.0
const CHANT_MIN: float = 6.0
const CHANT_MAX: float = 12.0
const STUBBORN_CHANCE: float = 0.6
const OFFER_WAIT: float = 420.0
const GOD_STANDING: float = 5.0
const RESIGN_STANDING: float = -2.0
const FORCE_STANDING: float = -6.0
const BETRAY_STANDING: float = -5.0

## Hasta aquí la cámara se apunta al rezo.
const PRAYER_RANGE: float = 380.0

## Las pruebas lo apagan para que tirar una pieza no dependa del azar.
static var auto_found: bool = true

var level: ZoneBase
var manager: Node
var altar: Interactable
var followers: Array[String] = []
var screen: StageWindow

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _order_left: float = 0.0
var _chant_left: float = CHANT_MIN


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	if _is_here():
		_raise_altar()


## La pieza recién tirada puede acabar adorada en vez de en manos de tu doble.
func claims(piece: BodyPiece) -> bool:
	if not auto_found or not _state().is_empty() or int(manager.oddities.get(FOUNDED, 0)) >= MAX_CULTS:
		return false
	return _rng.randf() < FOUND_CHANCE and found(piece)


func found(piece: BodyPiece) -> bool:
	var near: Array[String] = level.live_world.citizens_near(level.player.global_position)
	if near.is_empty():
		return false
	var at: Vector2 = level.player.global_position
	if not level.live_world.is_open(at):
		return false
	manager.oddities[FOUNDED] = int(manager.oddities.get(FOUNDED, 0)) + 1
	manager.oddities[STATE] = {
		"zone": _zone_id(), "race": level.live_world.sim.npcs[near[0]].species, "piece": piece.to_dict(),
		"x": at.x, "y": at.y, "wait": BIRTH_WAIT, "god": false, "denied": false, "offer": 0.0,
	}
	return true


func _physics_process(delta: float) -> void:
	if not _is_here():
		return
	if altar == null:
		_state()["wait"] = float(_state()["wait"]) - delta
		if float(_state()["wait"]) <= 0.0 and not level.is_in_combat():
			_raise_altar()
			level.show_notice(str(_data["born"]))
		return
	_state()["offer"] = maxf(float(_state()["offer"]) - delta, 0.0)
	_order_left -= delta
	if _order_left <= 0.0:
		_order_left = ORDER_INTERVAL
		_gather()
	_chant_left -= delta
	if _chant_left <= 0.0 and not followers.is_empty():
		_chant_left = _rng.randf_range(CHANT_MIN, CHANT_MAX)
		_say(followers[_rng.randi_range(0, followers.size() - 1)], "god_chants" if _state()["god"] else "chants")
		if altar.global_position.distance_to(level.player.global_position) <= PRAYER_RANGE:
			level.gags.play(&"culto", altar)


func _raise_altar() -> void:
	_state()["wait"] = 0.0
	altar = level.zone_pranks.add_prop("altar", Vector2(float(_state()["x"]), float(_state()["y"])), PrankProp.Kind.ALTAR)
	_dress_altar()
	altar.custom_label = str(_data["label"])
	altar.activated.connect(open)


## En el altar se ve la pieza adorada, con su aspecto.
func _dress_altar() -> void:
	var piece: BodyPiece = BodyPiece.from_dict(_state()["piece"])
	level.zone_pranks.prop_of(altar).show_piece(piece.kind, piece.visual_variant)


## Se reponen los que se han ido o han muerto, siempre de la misma raza.
func _gather() -> void:
	followers.assign(followers.filter(func(id: String) -> bool: return level.live_world.free_citizen(id) != null))
	if followers.size() < FOLLOWERS:
		for id: String in level.live_world.citizens_near(altar.global_position, INF, _state()["race"]):
			if followers.size() < FOLLOWERS and not level.live_world.is_borrowed(id):
				followers.append(id)
	for index: int in range(followers.size()):
		var guard: Guard = level.live_world.free_citizen(followers[index])
		var goal: Vector2 = altar.global_position + Vector2.from_angle(PI * (0.05 + 0.9 * index / float(FOLLOWERS - 1))) * RING
		if guard.global_position.distance_to(goal) > Player.RADIUS * 2.0:
			guard.settle_at([goal] as Array[Vector2])
			guard.investigate(goal)


func open(_item: Interactable = null) -> void:
	if screen != null or level.is_in_combat():
		return
	screen = StageWindow.new()
	level.add_child(screen)
	level.pause.begin_modal()
	screen.build_window()
	screen.set_portrait(SpeciesCatalog.art(_state()["race"]))
	screen.title.text = str(_data["title"])
	_show_main()


func _show_main() -> void:
	var texts: Dictionary = _data["options"]
	if _state()["god"]:
		screen.speech.text = str(_data["god"])
		screen.show_options([[texts["offer"], _offer], [texts["resign"], _dissolve], [texts["ask"], _ask], [texts["leave"], _close]])
		return
	var kind: BodyPiece.Kind = int(_state()["piece"]["kind"]) as BodyPiece.Kind
	screen.speech.text = str(_data["faith"]).format({
		"articulo": "el" if kind == BodyPiece.Kind.ARM else "la", "pieza": _data["names"][KIND_NAMES[kind]],
	})
	screen.show_options([[texts["be_god"], _be_god], [texts["deny"], _deny], [texts["ask"], _ask], [texts["leave"], _close]])


func _be_god() -> void:
	_state()["god"] = true
	level.live_world.sim.change_standing(_state()["race"], GOD_STANDING)
	manager.deeds.note(Deeds.CULT, _zone_id(), _state()["race"], "dios")
	_finish("became_god")


## A la primera pueden no creerte. A la segunda, se acabó.
func _deny() -> void:
	if not _state()["denied"] and _rng.randf() < STUBBORN_CHANCE:
		_state()["denied"] = true
		_finish("denied")
	else:
		_dissolve()


func _dissolve() -> void:
	level.live_world.sim.change_standing(_state()["race"], RESIGN_STANDING)
	level.zone_double.receive_scrap(BodyPiece.from_dict(_state()["piece"]))
	_end()
	_finish("dissolved")


func _offer() -> void:
	if float(_state()["offer"]) > 0.0:
		screen.speech.text = str(_data["offering_wait"])
	elif level.reward_battle_piece(_state()["race"]) == null:
		_finish("no_room")
	else:
		_state()["offer"] = OFFER_WAIT
		_finish("offering")


func _ask() -> void:
	var texts: Dictionary = _data["options"]
	screen.speech.text = str(_data["ask_text"])
	screen.show_options([[texts["swap"], _swap], [texts["force"], _force], [texts["leave"], _close]])


## Tu pieza vuelve y se quedan con la que te sobra, que ahora es la sagrada.
func _swap() -> void:
	var body: ModularBody = level.player.body
	var from: int = -1
	var paid: BodyPiece
	for slot: int in ModularBody.Slot.values():
		for spare: BodyPiece in body.spares(slot as ModularBody.Slot):
			if spare.rare.is_empty() and (paid == null or _worth(spare) < _worth(paid)):
				paid = spare
				from = slot
	if paid == null:
		_finish("no_spare")
		return
	body.discard_spare(from as ModularBody.Slot, body.spares(from as ModularBody.Slot).find(paid))
	if body.keep(BodyPiece.from_dict(_state()["piece"])):
		_state()["piece"] = paid.to_dict()
		_dress_altar()
		_finish("swapped")
	else:
		body.add_spare(from as ModularBody.Slot, paid)
		_finish("no_room")


## Se entrega la peor que sobre, y nunca una rara.
func _worth(piece: BodyPiece) -> float:
	return piece.level * BodyPiece.MAX_DURABILITY + piece.durability


func _force() -> void:
	if not level.player.body.keep(BodyPiece.from_dict(_state()["piece"])):
		_finish("no_room")
		return
	level.live_world.sim.change_standing(_state()["race"], FORCE_STANDING)
	manager.deeds.accuse(_state()["race"], 1.0)
	manager.deeds.note(Deeds.CULT, _zone_id(), _state()["race"], "robo")
	for id: String in followers:
		_say(id, "heresy")
	_end()
	_finish("forced")


## Un dios que mata a sus fieles deja de serlo.
func on_kill(npc: NpcState) -> void:
	if _is_here() and _state()["god"] and npc.species == _state()["race"]:
		level.live_world.sim.change_standing(npc.species, BETRAY_STANDING)
		level.zone_double.receive_scrap(BodyPiece.from_dict(_state()["piece"]))
		_end()
		level.show_notice(str(_data["betrayed"]))


func _end() -> void:
	manager.oddities.erase(STATE)
	followers.clear()
	if is_instance_valid(altar):
		altar.queue_free()
	altar = null


func _finish(key: String) -> void:
	_close()
	level.show_notice(str(_data[key]))


func _close() -> void:
	screen.queue_free()
	screen = null
	level.pause.end_modal()


func _say(id: String, key: String) -> void:
	var lines: Array = _data[key]
	level.live_world.say_from(level.live_world.sim.npcs[id], lines[_rng.randi_range(0, lines.size() - 1)])


func _state() -> Dictionary:
	return manager.oddities.get(STATE, {})


func _is_here() -> bool:
	return _state().get("zone", "") == _zone_id()


func _zone_id() -> String:
	return level.zone_definition().id
