extends GdUnitTestSuite
## Memoria de las piezas (ADR 0076).

const RACE: String = "grux"

var manager: ZoneManager
var zone: ZoneBase
var memories: ZoneMemories
var ids: Array


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	assert_bool(manager.start("lonja")).is_true()
	zone = manager.current_zone
	memories = zone.zone_memories
	manager.set_process(false)
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	ids = zone.live_world.citizens.keys()


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _arm() -> BodyPiece:
	var piece: BodyPiece = BodyPiece.new(BodyPiece.Kind.ARM)
	memories.give(piece, ids[0], RACE)
	return piece


## Un recuerdo a medida, ya aceptado.
func _lead(kind: String, honest: bool) -> Dictionary:
	memories.manager.memory_leads.clear()
	memories.screen = StageWindow.new()
	zone.add_child(memories.screen)
	zone.pause.begin_modal()
	memories._follow({
		"kind": kind, "who": "Tasa", "race": RACE, "zone": "lonja", "honest": honest,
		"target": "" if kind == ZoneMemories.SECRET else ids[1],
	})
	return manager.memory_leads[0]


func _pieces() -> int:
	var body: ModularBody = zone.player.body
	var amount: int = 0
	for slot: int in ModularBody.Slot.values():
		amount += body.spares(slot as ModularBody.Slot).size() + (0 if body.equipped(slot as ModularBody.Slot) == null else 1)
	return amount


func test_the_memory_belongs_to_the_dead_one_and_is_saved() -> void:
	var piece: BodyPiece = _arm()
	assert_str(piece.memory["who"]).is_equal(zone.live_world.sim.npcs[ids[0]].name)
	assert_bool(str(piece.memory["text"]).contains("{")).is_false()
	assert_dict(BodyPiece.from_dict(piece.to_dict()).memory).is_equal(piece.memory)


func test_putting_it_on_shows_the_memory_once() -> void:
	var piece: BodyPiece = _arm()
	zone.player.body._equipped[ModularBody.Slot.ARM_MAIN_LEFT] = piece
	memories._physics_process(1.0)
	assert_object(memories.screen).is_not_null()
	assert_bool(get_tree().paused).is_true()
	memories.screen.buttons[-1].pressed.emit()
	assert_object(memories.screen).is_null()
	assert_bool(get_tree().paused).is_false()
	memories._physics_process(1.0)
	assert_object(memories.screen).is_null()
	assert_str(piece.description).contains(piece.memory["text"])
	assert_int(manager.deeds.count(Deeds.MEMORY)).is_equal(1)


func test_an_honest_secret_has_a_prize_and_a_lie_does_not() -> void:
	for honest: bool in [true, false]:
		var lead: Dictionary = _lead(ZoneMemories.SECRET, honest)
		var before: int = _pieces()
		var stash: Interactable = zone.zone_pranks._props[-1]
		stash.activated.emit(stash)
		assert_int(_pieces() - before).is_equal(1 if honest else 0)
		assert_bool(manager.memory_leads.has(lead)).is_false()


func test_the_debtor_can_be_asked_and_pays_only_once() -> void:
	_lead(ZoneMemories.DEBT, true)
	var npc: NpcState = zone.live_world.sim.npcs[ids[1]]
	assert_int(memories.options_for(zone.live_world.sim.npcs[ids[2]]).size()).is_equal(0)
	assert_int(memories.options_for(npc).size()).is_equal(1)
	zone.live_world.dialogue.open(npc)
	var before: int = _pieces()
	(memories.options_for(npc)[0][1] as Callable).call()
	assert_int(_pieces()).is_equal(before + 1)
	assert_int(memories.options_for(npc).size()).is_equal(0)


func test_accusing_an_innocent_costs_reputation() -> void:
	_lead(ZoneMemories.KILLER, false)
	var npc: NpcState = zone.live_world.sim.npcs[ids[1]]
	zone.live_world.dialogue.open(npc)
	var before: float = float(zone.live_world.sim.player_standing.get(npc.species, 0.0))
	(memories.options_for(npc)[0][1] as Callable).call()
	assert_float(float(zone.live_world.sim.player_standing.get(npc.species, 0.0))).is_less(before)


func test_a_lead_dies_with_its_target() -> void:
	_lead(ZoneMemories.KILLER, true)
	zone.live_world.on_citizen_gone(ids[1])
	assert_int(manager.memory_leads.size()).is_equal(0)


func test_a_forged_piece_from_a_neighbour_remembers() -> void:
	var guard: Guard = zone.live_world.citizens[ids[0]]
	var source: Convertible = null
	for child: Node in guard.get_children():
		if child is Convertible:
			source = child
	assert_object(source).is_not_null()
	var piece: BodyPiece = BodyPiece.new(BodyPiece.Kind.LEG)
	zone.conversion.forged.emit(piece, source)
	assert_bool(piece.memory.is_empty()).is_false()
