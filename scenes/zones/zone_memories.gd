class_name ZoneMemories
extends Node
## Memoria de las piezas (ADR 0076): al ponerte la de alguien, ves un recuerdo suyo. Algunos dejan
## una pista que seguir, y no todos dicen la verdad.

const DATA_PATH: String = "res://data/world/memories.json"
const SECRET: String = "secreto"
const DEBT: String = "deuda"
const KILLER: String = "asesino"
const YOU: String = "tu"
const LEAD_KINDS: Array[String] = [SECRET, DEBT, KILLER]

## Valores provisionales, a ajustar al probar.
const TRUTH_CHANCE: float = 0.65
const FIGHT_CHANCE: float = 0.4
const MAX_LEADS: int = 5
const CHECK_INTERVAL: float = 0.5
const DEBT_STANDING: float = -2.0
const KILLER_STANDING: float = -4.0
const REPAIR: float = 35.0
const GHOST: Color = Color(0.55, 0.95, 1.0, 0.75)

var level: ZoneBase
## El gestor de zonas, sin tipo concreto para poder probar la zona suelta.
var manager: Node
var screen: StageWindow

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _check_left: float = CHECK_INTERVAL
## Vecinos que han muerto a tus manos en esta visita.
var _your_dead: Dictionary = {}


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	level.conversion.forged.connect(_on_forged)
	for lead: Dictionary in _leads_here():
		if lead["kind"] == SECRET:
			_place_stash(lead)


func on_kill(npc_id: String) -> void:
	_your_dead[npc_id] = true
	for lead: Dictionary in manager.memory_leads.duplicate():
		if lead.get("target", "") == npc_id:
			manager.memory_leads.erase(lead)


func _on_forged(piece: BodyPiece, source: Convertible) -> void:
	var guard: Guard = source.get_parent() as Guard
	if guard != null and SpeciesCatalog.has(guard.detector.faction):
		give(piece, source.entity_id, guard.detector.faction)


## Le pone a la pieza un recuerdo de quien fue.
func give(piece: BodyPiece, owner_id: String, race: String) -> void:
	var npcs: Dictionary = level.live_world.sim.npcs
	var who: String = npcs[owner_id].name if npcs.has(owner_id) else "uno de los %s" % SpeciesCatalog.plural(race)
	var kind: String = YOU if _your_dead.has(owner_id) and _rng.randf() < 0.5 else LEAD_KINDS[_rng.randi_range(0, 2)]
	var target: NpcState = null
	if kind == DEBT or kind == KILLER:
		target = _someone_else(owner_id)
		if target == null:
			kind = SECRET
	var text: String = _pick(_data["kinds"][kind]).format({"objetivo": "" if target == null else target.name})
	piece.memory = {
		"who": who, "race": race, "kind": kind, "text": text, "zone": _zone_id(), "seen": false,
		"honest": _rng.randf() < TRUTH_CHANCE, "target": "" if target == null else target.id,
	}


func _someone_else(owner_id: String) -> NpcState:
	var ids: Array[String] = level.live_world.citizens_near(level.player.global_position)
	ids.erase(owner_id)
	return null if ids.is_empty() else level.live_world.sim.npcs[ids[_rng.randi_range(0, ids.size() - 1)]]


func _physics_process(delta: float) -> void:
	_check_left -= delta
	if _check_left > 0.0:
		return
	_check_left = CHECK_INTERVAL
	if screen != null or not level.zone_fame.is_calm():
		return
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = level.player.body.equipped(slot as ModularBody.Slot)
		if piece != null and not piece.memory.is_empty() and not bool(piece.memory["seen"]):
			show_memory(piece)
			return


func show_memory(piece: BodyPiece) -> void:
	var memory: Dictionary = piece.memory
	memory["seen"] = true
	piece.description = "%s Recuerdo: %s" % [piece.description, memory["text"]]
	manager.deeds.note(Deeds.MEMORY, _zone_id(), memory["race"], memory["kind"])
	screen = StageWindow.new()
	level.add_child(screen)
	level.pause.begin_modal()
	screen.build_window()
	screen.set_portrait(SpeciesCatalog.art(memory["race"]), GHOST)
	screen.title.text = str(_data["title"]).format({"quien": str(memory["who"]).to_upper()})
	screen.speech.text = "%s\n\n%s" % [_pick(_data["intro"]), memory["text"]]
	# La pista vale para la zona donde murió: en otra ya no hay a quién preguntar.
	if memory["kind"] == YOU or memory["zone"] != _zone_id() or manager.memory_leads.size() >= MAX_LEADS:
		screen.show_options([[_data["close"], _close]])
	else:
		screen.show_options([[_data["follow"], _follow.bind(memory)], [_data["forget"], _close]])


func _close() -> void:
	screen.queue_free()
	screen = null
	level.pause.end_modal()


func _follow(memory: Dictionary) -> void:
	_close()
	var lead: Dictionary = {
		"kind": memory["kind"], "who": memory["who"], "race": memory["race"], "zone": memory["zone"],
		"honest": memory["honest"], "target": memory["target"],
	}
	if lead["kind"] == SECRET:
		var spots: Array[Vector2] = level.zone_pranks.find_spots(1, _rng)
		if spots.is_empty():
			return
		lead["x"] = spots[0].x
		lead["y"] = spots[0].y
		_place_stash(lead)
		var angle: float = level.player.global_position.direction_to(spots[0]).angle()
		level.show_notice(str(_data["stash"]["hint"]) % _data["directions"][posmod(roundi(angle / (PI / 4.0)), 8)])
	manager.memory_leads.append(lead)


func _leads_here() -> Array:
	return manager.memory_leads.filter(func(lead: Dictionary) -> bool: return lead["zone"] == _zone_id())


func _place_stash(lead: Dictionary) -> void:
	var at: Vector2 = Vector2(float(lead["x"]), float(lead["y"]))
	var stash: Interactable = level.zone_pranks.add_prop("alijo_%d_%d" % [int(at.x), int(at.y)], at, PrankProp.Kind.STASH)
	stash.custom_label = str(_data["stash"]["label"])
	stash.activated.connect(dig.bind(lead))


func dig(stash: Interactable, lead: Dictionary) -> void:
	manager.memory_leads.erase(lead)
	stash.queue_free()
	if bool(lead["honest"]):
		_reward(lead["race"])
		level.show_notice(str(_data["stash"]["good"]))
	else:
		level.show_notice(_pick(_data["stash"]["lie"]))


## Lo que se le puede sacar a este vecino por un recuerdo ajeno.
func options_for(npc: NpcState) -> Array:
	var entries: Array = []
	for lead: Dictionary in _leads_here():
		if lead["target"] == npc.id:
			var texts: Dictionary = _data["debt" if lead["kind"] == DEBT else "killer"]
			entries.append([str(texts["label"]).format({"quien": lead["who"]}), confront.bind(npc, lead)])
	return entries


func confront(npc: NpcState, lead: Dictionary) -> void:
	manager.memory_leads.erase(lead)
	var is_debt: bool = lead["kind"] == DEBT
	var texts: Dictionary = _data["debt" if is_debt else "killer"]
	if not bool(lead["honest"]):
		npc.feel("ira", 30.0)
		level.live_world.sim.change_standing(npc.species, DEBT_STANDING if is_debt else KILLER_STANDING)
		level.live_world.dialogue.reply(str(texts["lie"]))
	elif not is_debt and _rng.randf() < FIGHT_CHANCE:
		level.live_world.dialogue.reply(str(texts["fight"]))
		var guard: Guard = level.live_world.free_citizen(npc.id)
		if guard != null:
			guard.set_passive(false)
	else:
		_reward(npc.species)
		level.live_world.dialogue.reply(str(texts["good"]))


func _reward(race: String) -> void:
	if level.reward_battle_piece(race) == null:
		level.player.body.repair_worst(REPAIR)


func _pick(lines: Array) -> String:
	return str(lines[_rng.randi_range(0, lines.size() - 1)])


func _zone_id() -> String:
	return level.zone_definition().id
