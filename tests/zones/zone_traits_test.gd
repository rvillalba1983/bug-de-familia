extends GdUnitTestSuite
## Rasgos y sentidos de cada raza, robos y cobros de los Grux (ADR 0101).

var manager: ZoneManager
var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _enter(id: String) -> void:
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	manager.start(id)
	manager.set_process(false)
	zone = manager.current_zone
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	zone.zone_traits.set_physics_process(false)
	zone.zone_grux.set_physics_process(false)
	zone.zone_traits.check(0.0)


func _of(species: String) -> Guard:
	for enemy: Guard in zone.guards():
		if enemy.detector.faction == species and enemy.passive:
			return enemy
	return null


func _spare(label: String) -> BodyPiece:
	var piece: BodyPiece = BodyPiece.new(BodyPiece.Kind.ARM)
	piece.label = label
	zone.player.body.add_spare(ModularBody.Slot.ARM_EXTRA_LEFT, piece)
	return piece


func _clear_spares() -> void:
	for slot: int in ModularBody.Slot.values():
		zone.player.body.spares(slot as ModularBody.Slot).clear()


func test_every_race_senses_the_world_in_its_own_way() -> void:
	var traits: Dictionary = DataFile.load_dictionary(ZoneTraits.DATA_PATH)
	var seen: Array = []
	for species: String in DataFile.load_dictionary("res://data/world/species.json"):
		assert_bool(traits.has(species)).override_failure_message(species).is_true()
		assert_bool(seen.has(traits[species]["senses"])).is_false()
		seen.append(traits[species]["senses"])
	_enter("canon")
	assert_float(_of("eco").hearing).is_greater(_of("grux").hearing)
	assert_float(_of("eco").detector.view_range).is_less(_of("grux").detector.view_range)
	assert_float(_of("grux").detector.smell_range).is_greater(0.0)


func test_echoes_fade_in_silence_and_come_back_with_noise() -> void:
	_enter("canon")
	var echo: Guard = _of("eco")
	zone.zone_traits.check(ZoneTraits.QUIET_AFTER + 1.0)
	assert_bool(zone.zone_traits.is_faded(echo)).is_true()
	assert_float(echo.trait_hurt).is_less(1.0)
	zone.noise_bus.emit_noise(echo.global_position, 100.0)
	zone.zone_traits.check(0.1)
	assert_bool(zone.zone_traits.is_faded(echo)).is_false()
	assert_float(echo.trait_speed).is_equal(1.0)


func test_a_soaked_folded_one_cannot_strike_until_it_dries() -> void:
	_enter("cumbre")
	var folded: Guard = _of("plegado")
	zone.zone_changes.pools.append(Rect2(folded.global_position - Vector2(50, 50), Vector2(100, 100)))
	zone.zone_traits.check(0.25)
	assert_bool(folded.can_strike).is_false()
	zone.zone_changes.pools.clear()
	zone.zone_traits.check(ZoneTraits.SOAK_TIME + 0.1)
	assert_bool(folded.can_strike).is_true()


func test_the_pack_only_turns_right() -> void:
	_enter("sendero")
	var hound: Guard = _of("manada")
	assert_bool(hound.only_right).is_true()
	hound.detector.facing_angle = 0.0
	var turned: float = 0.0
	while not hound._turn_right(-PI * 0.5, 0.05):
		turned += Guard.TURN_SPEED * 0.05
		assert_float(turned).is_less(TAU)
	# Un cuarto de vuelta a la izquierda le cuesta tres cuartos a la derecha.
	assert_float(turned).is_greater(PI * 1.3)
	assert_bool(hound._turn_right(hound.detector.facing_angle + 1.0, 0.05)).is_true()


func test_the_mushrooms_vote_before_attacking() -> void:
	_enter("asamblea")
	var guard: Guard = zone.guard_by_id("celadora_1")
	guard.join_fight()
	zone.zone_traits.start_vote(guard, true)
	assert_float(guard.hold_time).is_greater(0.0)
	for _vote: int in range(ZoneTraits.VOTES + 1):
		zone.zone_traits._tick_votes(ZoneTraits.VOTE_TIME)
	assert_bool(zone.zone_traits.is_voting(guard)).is_false()
	assert_bool(guard.is_alert()).is_true()
	zone.zone_traits.start_vote(guard, false)
	for _vote: int in range(ZoneTraits.VOTES + 1):
		zone.zone_traits._tick_votes(ZoneTraits.VOTE_TIME)
	assert_bool(guard.is_alert()).is_false()
	guard.join_fight()
	zone.zone_traits.start_vote(guard, true)
	guard.take_damage(5.0)
	assert_bool(zone.zone_traits.is_voting(guard)).is_false()


func test_a_grux_swallows_a_spare_and_a_hit_brings_it_back() -> void:
	_enter("canon")
	_clear_spares()
	var thief: Guard = _of("grux")
	assert_bool(zone.zone_grux.steal(thief)).is_false()
	_spare("Brazo bueno")
	zone.zone_grux._physics_process(0.0)
	assert_bool(zone.zone_grux.steal(thief)).is_true()
	assert_int(zone.player.body.spare_count()).is_equal(0)
	assert_bool(zone.live_world.is_borrowed(zone.id_of_guard(thief))).is_true()
	thief.take_damage(5.0)
	assert_int(zone.player.body.spare_count()).is_equal(1)
	assert_dict(manager.oddities).not_contains_keys([ZoneGrux.STATE])


func test_a_disgusting_piece_keeps_thieves_away_and_rare_ones_are_safe() -> void:
	_enter("canon")
	_clear_spares()
	var piece: BodyPiece = _spare("Rara")
	piece.rare = "r01"
	assert_bool(zone.zone_grux.steal(_of("grux"))).is_false()
	piece.rare = ""
	zone.player.body.equipped(ModularBody.Slot.HEAD).effects[ZoneGrux.TASTE] = 1.0
	assert_bool(zone.zone_grux.steal(_of("grux"))).is_false()


func test_the_mortgage_is_paid_with_a_spare_or_with_a_bite() -> void:
	_enter("canon")
	_clear_spares()
	var debt: BodyPiece = zone.player.body.equipped(ModularBody.Slot.ARM_MAIN_LEFT)
	debt.durability = 100.0
	debt.effects[ZoneGrux.MORTGAGE] = 1.0
	assert_bool(zone.zone_grux.call_collector()).is_true()
	zone.zone_grux.collect(_of("grux"))
	assert_float(debt.durability).is_equal(100.0 - ZoneGrux.BITE)
	assert_int(zone.zone_grux.mortgaged_slot()).is_greater_equal(0)
	_spare("Para pagar")
	zone.zone_grux.collect(_of("grux"))
	assert_int(zone.player.body.spare_count()).is_equal(0)
	assert_int(zone.zone_grux.mortgaged_slot()).is_equal(-1)


func test_every_zone_beyond_the_first_has_someone_who_shoots() -> void:
	for id: String in ZoneRegistry.load_default().ids():
		var weapons: Array = ZoneRegistry.load_default().zone(id).list_optional("actors").filter(
			func(actor: Dictionary) -> bool: return actor.has("weapon"))
		assert_array(weapons).override_failure_message(id).is_not_empty()
		for actor: Dictionary in weapons:
			assert_str(WeaponCatalog.enemy(actor["weapon"])["kind"]).is_equal("ranged")
