extends GdUnitTestSuite
## Bromas a los vecinos (ADR 0073).

var manager: ZoneManager
var zone: ZoneBase
var pranks: ZonePranks


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800
	_start("lonja")


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _start(zone_id: String) -> void:
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	assert_bool(manager.start(zone_id)).is_true()
	zone = manager.current_zone
	pranks = zone.zone_pranks
	manager.set_process(false)
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED


func _first(species: String = "") -> NpcState:
	for id: String in zone.live_world.citizens:
		var npc: NpcState = zone.live_world.sim.npcs[id]
		if species.is_empty() or npc.species == species:
			return npc
	return null


## Deja correr la broma entera a mano.
func _run(seconds: float) -> void:
	for step: int in range(int(seconds / 0.5)):
		pranks._physics_process(0.5)


func _tell(npc: NpcState, lie: Dictionary) -> void:
	zone.live_world.dialogue.open(npc)
	pranks.tell_lie(npc, lie)
	zone.live_world.dialogue.close()


func _lie(effect: String) -> Dictionary:
	return pranks._data["lies"].filter(func(lie: Dictionary) -> bool: return lie["effect"] == effect)[0]


func test_zone_has_two_signs_and_a_clothesline_on_walkable_ground() -> void:
	assert_int(pranks.signs.size()).is_equal(ZonePranks.SIGNS)
	assert_object(pranks.clothesline).is_not_null()
	assert_array(zone.zone_definition().active_species()).contains([pranks.clothes_race])
	for item: Interactable in pranks.signs + [pranks.clothesline]:
		assert_bool(zone.nav.is_walkable(item.position)).is_true()


func test_props_stay_in_the_same_place_in_one_game() -> void:
	var before: Vector2 = pranks.signs[0].position
	var race: String = pranks.clothes_race
	_start("lonja")
	assert_vector(pranks.signs[0].position).is_equal(before)
	assert_str(pranks.clothes_race).is_equal(race)


func test_changing_a_sign_fools_the_neighbours_nearby() -> void:
	zone.player.global_position = pranks.signs[0].position
	pranks.signs[0].activate()
	assert_dict(pranks.current).is_not_empty()
	assert_int(pranks.victims.size()).is_between(1, ZonePranks.MAX_VICTIMS)
	_run(ZonePranks.DURATION + 1.0)
	assert_dict(pranks.current).is_empty()
	assert_int(manager.deeds.count(Deeds.PRANK)).is_equal(1)


func test_only_one_prank_at_a_time() -> void:
	pranks.change_sign(pranks.signs[0])
	var running: Dictionary = pranks.current
	pranks.change_sign(pranks.signs[1])
	assert_bool(is_same(pranks.current, running)).is_true()


func test_a_lie_spreads_and_stops_at_the_limit() -> void:
	var npc: NpcState = _first()
	for id: String in zone.live_world.citizens:
		(zone.live_world.citizens[id] as Guard).global_position = npc.pos
	zone.live_world._sync_positions()
	_tell(npc, _lie(ZonePranks.CROWD))
	assert_array(pranks.victims).contains_exactly([npc.id])
	_run(ZonePranks.DURATION - 2.0)
	assert_int(pranks.victims.size()).is_equal(ZonePranks.MAX_VICTIMS)


func test_a_feud_is_only_for_two() -> void:
	var npc: NpcState = _first()
	for id: String in zone.live_world.citizens:
		(zone.live_world.citizens[id] as Guard).global_position = npc.pos
	_tell(npc, _lie(ZonePranks.FEUD))
	_run(10.0)
	assert_int(pranks.victims.size()).is_equal(2)


func test_every_effect_gives_reachable_orders() -> void:
	var npc: NpcState = _first()
	for effect: String in [ZonePranks.CROWD, ZonePranks.QUEUE, ZonePranks.FLEE, ZonePranks.FREEZE, ZonePranks.FEUD]:
		_tell(npc, _lie(effect))
		pranks._give_orders()
		var guard: Guard = zone.live_world.citizens[npc.id]
		var expected: Guard.State = Guard.State.STUNNED if effect == ZonePranks.FREEZE else Guard.State.INVESTIGATE
		assert_int(guard.state).override_failure_message(effect).is_equal(expected)
		guard.state = Guard.State.PATROL
		pranks._finish()


func test_the_same_neighbour_only_believes_you_once() -> void:
	var npc: NpcState = _first()
	assert_int(pranks.options_for(npc).size()).is_equal(1)
	_tell(npc, _lie(ZonePranks.CROWD))
	_run(ZonePranks.DURATION + 1.0)
	assert_array(pranks.options_for(npc)).is_empty()


func test_lying_is_offered_in_the_conversation() -> void:
	var dialogue: LiveDialogue = zone.live_world.dialogue
	dialogue.open(_first())
	var labels: Array = dialogue.options().map(func(entry: Array) -> String: return entry[0])
	var index: int = labels.find(tr("PRANK_LIE"))
	assert_int(index).is_greater_equal(0)
	dialogue.choose(index)
	assert_int(dialogue.options().size()).is_equal(pranks._data["lies"].size() + 1)
	dialogue.choose(0)
	assert_dict(pranks.current).is_not_empty()
	dialogue.close()


func test_clothes_disguise_you_and_open_new_options() -> void:
	pranks.wear_clothes(pranks.clothesline)
	assert_bool(pranks.is_disguised()).is_true()
	assert_float(zone.player.stealth_factor_for(pranks.clothes_race)).is_less(0.5)
	assert_int(pranks.options_for(_first(pranks.clothes_race)).size()).is_equal(2)
	zone.player.break_disguise()
	pranks.wear_clothes(pranks.clothesline)
	assert_bool(pranks.is_disguised()).is_false()


func test_blaming_another_race_hurts_them_and_not_you() -> void:
	var others: Array = zone.zone_definition().active_species().filter(
		func(race: String) -> bool: return race != pranks.clothes_race
	)
	var npc: NpcState = _first(others[0])
	pranks.wear_clothes(pranks.clothesline)
	var standing: float = 0.0
	zone.live_world.dialogue.open(npc)
	var before: int = manager.deeds.count(Deeds.PRANK)
	for attempt: int in range(20):
		if manager.deeds.count(Deeds.PRANK) > before:
			break
		zone.player.start_disguise(pranks.clothes_race, 60.0, 0.25)
		standing = float(zone.live_world.sim.player_standing.get(npc.species, 0.0))
		pranks._blame(npc)
	assert_int(manager.deeds.count(Deeds.PRANK)).is_equal(before + 1)
	assert_float(float(zone.live_world.sim.player_standing.get(npc.species, 0.0))).is_equal(standing)
	assert_str(str(pranks.current["effect"])).is_equal(ZonePranks.FEUD)
	assert_int(pranks.victims.size()).is_equal(2)


func test_deeds_are_saved_with_the_game() -> void:
	manager.deeds.note(Deeds.PRANK, "lonja", "grux", "3")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(manager.deeds.to_dict()))
	var again: Deeds = Deeds.new()
	again.restore(saved)
	assert_int(again.count(Deeds.PRANK)).is_equal(1)
	assert_int(again.count_race(Deeds.PRANK, "grux")).is_equal(1)
	assert_str(again.log[0]["detail"]).is_equal("3")


func test_every_zone_has_room_for_the_pranks() -> void:
	for id: String in ["paso", "cumbre", "instalacion", "atajo", "despliegue_cero"]:
		_start(id)
		assert_int(pranks.signs.size()).override_failure_message(id).is_equal(ZonePranks.SIGNS)
		assert_object(pranks.clothesline).override_failure_message(id).is_not_null()


## Solo se reducen carteles, lápida y altar; el director quiere lo demás como está.
func test_only_signs_grave_and_altar_are_shrunk() -> void:
	var shrunk: Array = [PrankProp.Kind.SIGN, PrankProp.Kind.WANTED, PrankProp.Kind.GRAVE, PrankProp.Kind.ALTAR]
	for kind: int in PrankProp.Kind.values():
		var item: Interactable = pranks.add_prop("talla_%d" % kind, Vector2.ZERO, kind as PrankProp.Kind)
		var size: float = (item.get_node("Dibujo") as PrankProp).scale.x
		if kind in shrunk:
			assert_float(size).is_between(CharacterScale.value * 0.7, CharacterScale.value * 1.3)
		else:
			assert_float(size).is_equal(1.0)
