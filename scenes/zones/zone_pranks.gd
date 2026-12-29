class_name ZonePranks
extends Node
## Bromas a los vecinos (ADR 0073): carteles que se cambian, mentiras que corren de boca en
## boca y un tendedero con ropa de otra raza.

const DATA_PATH: String = "res://data/world/pranks.json"
const CROWD: String = "crowd"
const QUEUE: String = "queue"
const FLEE: String = "flee"
const FREEZE: String = "freeze"
const FEUD: String = "feud"

## Valores provisionales, a ajustar al probar.
const SIGNS: int = 2
const SPOT_TRIES: int = 60
const SPOT_GAP: float = 420.0
const DURATION: float = 45.0
const ORDER_INTERVAL: float = 2.5
const SPREAD_INTERVAL: float = 1.5
## Hasta dónde se lee un cartel y a qué distancia se contagia una mentira.
const SIGN_RANGE: float = 700.0
const HEAR_RANGE: float = 260.0
const MAX_VICTIMS: int = 12
const FLEE_DISTANCE: float = 700.0
const QUEUE_STEP: float = 62.0
const RING: float = 90.0
const LINE_CHANCE: float = 0.3
const SIGN_REST: float = 45.0
const CLOTHES_REST: float = 120.0
const DISGUISE_TIME: float = 60.0
const DISGUISE_RANGE: float = 0.25
const CAUGHT_CHANCE: float = 0.2
const FOUND_OUT_CHANCE: float = 0.35
const FOUND_OUT_STANDING: float = -2.0
const CAUGHT_STANDING: float = -3.0
const FAMILY_STANDING: float = 2.0
const BLAME_RELATION: float = -8.0

var level: ZoneBase
var deeds: Deeds
var signs: Array[Interactable] = []
var clothesline: Interactable
## Qué raza se tiende en el tendedero.
var clothes_race: String = ""
## Broma en marcha: {effect, lines, at, left, races}. Vacía si no hay.
var current: Dictionary = {}
var victims: Array[String] = []

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _sign_order: Array = []
var _bubbles: Dictionary = {}
var _rest: Dictionary = {}
var _order_left: float = 0.0
var _spread_left: float = 0.0
## Vecinos a los que ya se les ha mentido en esta visita.
var _lied: Dictionary = {}
var _props: Array[Interactable] = []


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_sign_order = range(_data["signs"].size())
	# Los sitios no cambian entre visitas de la misma partida.
	_rng.seed = hash("bromas_%s_%d" % [_zone_id(), level.rng.seed])
	var spots: Array[Vector2] = find_spots(SIGNS + 1, _rng)
	for index: int in range(mini(SIGNS, spots.size())):
		var sign_item: Interactable = add_prop("cartel_%d" % index, spots[index], PrankProp.Kind.SIGN)
		sign_item.custom_label = tr("PRANK_SIGN")
		sign_item.activated.connect(change_sign)
		var bubble: SpeechBubble = SpeechBubble.new()
		bubble.position = Vector2(0.0, -130.0)
		bubble.visible = false
		sign_item.add_child(bubble)
		_bubbles[sign_item.item_id] = bubble
		signs.append(sign_item)
	if spots.size() > SIGNS:
		var races: Array[String] = level.zone_definition().active_species()
		clothes_race = races[_rng.randi_range(0, races.size() - 1)]
		clothesline = add_prop("tendedero", spots[SIGNS], PrankProp.Kind.CLOTHES)
		clothesline.custom_label = tr("PRANK_CLOTHES")
		clothesline.activated.connect(wear_clothes)
	_rng.randomize()


func _physics_process(delta: float) -> void:
	for id: String in _rest.keys():
		_rest[id] = float(_rest[id]) - delta
		if float(_rest[id]) <= 0.0:
			_rest.erase(id)
			if clothesline != null and id == clothesline.item_id:
				prop_of(clothesline).faded = false
	if current.is_empty():
		return
	current["left"] = float(current["left"]) - delta
	_spread_left -= delta
	if _spread_left <= 0.0:
		_spread_left = SPREAD_INTERVAL
		_spread()
	_order_left -= delta
	if _order_left <= 0.0:
		_order_left = ORDER_INTERVAL
		_give_orders()
	if float(current["left"]) <= 0.0:
		_finish()


func change_sign(item: Interactable) -> void:
	if not current.is_empty() or _rest.has(item.item_id):
		level.show_notice(tr("PRANK_WAIT"))
		return
	var index: int = _sign_order.pop_at(_rng.randi_range(0, _sign_order.size() - 1))
	if _sign_order.is_empty():
		_sign_order = range(_data["signs"].size())
	var prank: Dictionary = _data["signs"][index]
	_rest[item.item_id] = DURATION + SIGN_REST
	(_bubbles[item.item_id] as SpeechBubble).say(prank["text"], Color.BLACK, DURATION)
	_start(prank, item.global_position)
	for id: String in level.live_world.citizens_near(item.global_position, SIGN_RANGE):
		if victims.size() < MAX_VICTIMS:
			victims.append(id)
	_give_orders()


func wear_clothes(item: Interactable) -> void:
	if _rest.has(item.item_id):
		level.show_notice(str(_data["disguise"]["taken"]))
		return
	_rest[item.item_id] = CLOTHES_REST
	prop_of(item).faded = true
	level.player.start_disguise(clothes_race, DISGUISE_TIME, DISGUISE_RANGE)
	level.show_notice(str(_data["disguise"]["worn"]) % SpeciesCatalog.plural(clothes_race))


## Lo que se le puede hacer a este vecino. `LiveWorld` lo añade a la conversación.
func options_for(npc: NpcState) -> Array:
	var entries: Array = []
	if current.is_empty() and not _lied.has(npc.id):
		entries.append([tr("PRANK_LIE"), _choose_lie.bind(npc)])
	if not is_disguised():
		return entries
	if npc.species == clothes_race:
		entries.append([str(_data["disguise"]["family_label"]), _claim_family.bind(npc)])
	else:
		var label: String = str(_data["disguise"]["blame_label"]) % SpeciesCatalog.plural(clothes_race)
		entries.append([label, _blame.bind(npc)])
	return entries


func is_disguised() -> bool:
	return level.player.disguise_time > 0.0 and level.player.disguise_faction == clothes_race


func _choose_lie(npc: NpcState) -> void:
	var entries: Array = []
	for lie: Dictionary in _data["lies"]:
		entries.append([str(lie["label"]), tell_lie.bind(npc, lie)])
	level.live_world.dialogue.ask(entries)


func tell_lie(npc: NpcState, lie: Dictionary) -> void:
	_lied[npc.id] = true
	level.live_world.dialogue.reply(str(lie["reply"]))
	_start(lie, npc.pos + Vector2(RING * 2.0, 0.0))
	victims.append(npc.id)


func _claim_family(npc: NpcState) -> void:
	if _is_caught(npc):
		return
	npc.feel("alegria", 25.0)
	level.live_world.sim.change_standing(npc.species, FAMILY_STANDING)
	_note(npc.species, "primo")
	level.live_world.dialogue.reply(_pick(_data["disguise"]["family"]))
	level.player.disguise_time = minf(level.player.disguise_time, 5.0)


## Hablas mal en nombre de otros: la culpa se la llevan ellos.
func _blame(npc: NpcState) -> void:
	if _is_caught(npc):
		return
	npc.feel("ira", 40.0)
	level.live_world.sim.relations.change(npc.species, clothes_race, BLAME_RELATION)
	_note(npc.species, "disfraz")
	level.live_world.dialogue.reply(_pick(_data["disguise"]["blame"]) % SpeciesCatalog.plural(clothes_race))
	level.player.disguise_time = minf(level.player.disguise_time, 5.0)
	var rivals: Array = level.live_world.citizens_near(npc.pos, INF).filter(
		func(id: String) -> bool: return _npc(id).species == clothes_race
	)
	if current.is_empty() and not rivals.is_empty():
		_start(_data["lies"].filter(func(lie: Dictionary) -> bool: return lie["effect"] == FEUD)[0], npc.pos)
		victims.append(npc.id)
		victims.append(rivals[0])


func _is_caught(npc: NpcState) -> bool:
	if _rng.randf() >= CAUGHT_CHANCE:
		return false
	level.player.break_disguise()
	level.live_world.sim.change_standing(npc.species, CAUGHT_STANDING)
	level.live_world.dialogue.reply(_pick(_data["disguise"]["caught"]))
	return true


func _start(prank: Dictionary, at: Vector2) -> void:
	victims.clear()
	current = {"effect": prank["effect"], "lines": prank["lines"], "at": at, "left": DURATION, "sign": prank.has("text")}
	_order_left = 0.0
	_spread_left = SPREAD_INTERVAL


## Una mentira pasa a quien esté cerca de alguien que ya se la ha creído. Un pique es de dos.
func _spread() -> void:
	var limit: int = 2 if current["effect"] == FEUD else MAX_VICTIMS
	if bool(current["sign"]) or victims.is_empty() or victims.size() >= limit:
		return
	var teller: NpcState = _npc(victims[_rng.randi_range(0, victims.size() - 1)])
	for id: String in level.live_world.citizens_near(teller.pos, HEAR_RANGE):
		if not victims.has(id):
			victims.append(id)
			return


func _give_orders() -> void:
	for index: int in range(victims.size()):
		var guard: Guard = _citizen(victims[index])
		if guard == null:
			continue
		var npc: NpcState = _npc(victims[index])
		if _rng.randf() < LINE_CHANCE or current["effect"] == FEUD:
			level.live_world.say_from(npc, _pick(current["lines"]))
		if current["effect"] == FREEZE:
			guard.stun(ORDER_INTERVAL + 0.2)
			continue
		var goal: Vector2 = _goal(index, guard.global_position)
		if goal.distance_to(guard.global_position) > Player.RADIUS * 2.0:
			guard.settle_at([goal] as Array[Vector2])
			guard.investigate(goal)


func _goal(index: int, from: Vector2) -> Vector2:
	var at: Vector2 = current["at"]
	var goal: Vector2 = at
	match current["effect"]:
		QUEUE:
			goal = at + Vector2(-QUEUE_STEP * float(index + 1), 30.0)
		FLEE:
			var away: Vector2 = at.direction_to(from) if from != at else Vector2.RIGHT
			goal = at + away * FLEE_DISTANCE
		FEUD:
			var other: Guard = _citizen(victims[1 - index]) if victims.size() > 1 and index < 2 else null
			goal = at if other == null else other.global_position + other.global_position.direction_to(from) * QUEUE_STEP
		_:
			goal = at + Vector2.from_angle(TAU * float(index) / float(MAX_VICTIMS)) * RING
	return goal.clamp(level.floor_rect().position, level.floor_rect().end)


## Al acabar se cuenta la broma; a veces alguien ata cabos y se enfada contigo.
func _finish() -> void:
	var fooled: Array[String] = victims.filter(func(id: String) -> bool: return _citizen(id) != null)
	current = {}
	victims.clear()
	if fooled.is_empty():
		return
	var last: NpcState = _npc(fooled[_rng.randi_range(0, fooled.size() - 1)])
	_note(last.species, str(fooled.size()))
	if _rng.randf() < FOUND_OUT_CHANCE:
		level.live_world.sim.change_standing(last.species, FOUND_OUT_STANDING)
		level.live_world.say_from(last, _pick(_data["found_out"]))
	else:
		level.ai.say_custom(_pick(_data["cheers"]))


func _note(race: String, detail: String) -> void:
	deeds.note(Deeds.PRANK, _zone_id(), race, detail)


func _citizen(id: String) -> Guard:
	return level.live_world.free_citizen(id)


func _npc(id: String) -> NpcState:
	return level.live_world.sim.npcs[id]


func _pick(lines: Array) -> String:
	return str(lines[_rng.randi_range(0, lines.size() - 1)])


func _zone_id() -> String:
	return level.zone_definition().id


func add_prop(id: String, at: Vector2, kind: PrankProp.Kind) -> Interactable:
	var item: Interactable = Interactable.new()
	item.setup("broma_" + id, Interactable.Kind.EVIDENCE, at)
	item.reusable = true
	item.body_hidden = true
	var prop: PrankProp = PrankProp.new()
	prop.name = "Dibujo"
	prop.kind = kind
	prop.scale = Vector2.ONE * float(PrankProp.SIZES.get(kind, 1.0))
	item.add_child(prop)
	level.actors.add_child(item)
	_props.append(item)
	return item


func prop_of(item: Interactable) -> PrankProp:
	return item.get_node("Dibujo") as PrankProp


## Sitios de los barrios donde se puede pasar, separados entre sí y de lo que ya hay.
func find_spots(amount: int, rng: RandomNumberGenerator) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var races: Array[String] = level.zone_definition().active_species()
	for _try: int in range(SPOT_TRIES):
		if found.size() >= amount or races.is_empty():
			break
		var area: Rect2 = level.live_world.roam_of(races[found.size() % races.size()])
		var at: Vector2 = Vector2(
			rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y)
		)
		if _is_free(at) and _props.all(func(prop: Interactable) -> bool: return not is_instance_valid(prop) or prop.position.distance_to(at) > RING * 2.0) \
				and not found.any(func(other: Vector2) -> bool: return other.distance_to(at) < SPOT_GAP):
			found.append(at)
	return found


func _is_free(at: Vector2) -> bool:
	for step: Vector2 in [Vector2.ZERO, Vector2(-80.0, 0.0), Vector2(80.0, 0.0), Vector2(0.0, 60.0), Vector2(0.0, -60.0)]:
		if not level.live_world.is_open(at + step):
			return false
	## Ni pegado a lo que se usa ni en medio de un camino a otra zona.
	return not level.decor_clear_points().any(func(used: Vector2) -> bool: return used.distance_to(at) < RING * 2.0)
