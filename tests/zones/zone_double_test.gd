extends GdUnitTestSuite
## Tu doble (ADR 0070): qué recoge, cómo te persigue y qué devuelve.

var manager: ZoneManager
var zone: ZoneBase
var view: ZoneDouble
var pursuer: Pursuer


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800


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
	_settle()


func _settle() -> void:
	zone = manager.current_zone
	view = zone.zone_double
	pursuer = manager.pursuer
	manager.set_process(false)
	view.set_physics_process(false)
	get_tree().paused = false
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _feed(count: int) -> void:
	for slot: int in range(count):
		var piece: BodyPiece = BodyPiece.new(ModularBody.kind_of(slot as ModularBody.Slot))
		piece.label = "Pieza %d" % slot
		pursuer.take_yours(piece)
	pursuer.left = 0.0


func test_thrown_pieces_are_his() -> void:
	_start("lonja")
	var arm: BodyPiece = BodyPiece.new(BodyPiece.Kind.ARM)
	arm.label = "Brazo despreciado"
	zone.player.body.add_spare(ModularBody.Slot.ARM_MAIN_LEFT, arm)
	zone.panel.body = zone.player.body
	zone.panel.open(BodyPanel.Mode.NORMAL)
	zone.panel.discard_spare(ModularBody.Slot.ARM_MAIN_LEFT, zone.player.body.spares(ModularBody.Slot.ARM_MAIN_LEFT).size() - 1)
	zone.panel.close()
	assert_int(pursuer.parts.size()).is_equal(1)
	assert_str((pursuer.parts.values()[0] as BodyPiece).label).is_equal("Brazo despreciado")


func test_he_takes_the_dead_you_leave_behind() -> void:
	_start("lonja")
	var enemy: Guard = zone.guards()[0]
	enemy.global_position = zone.player.global_position + Vector2(40.0, 0.0)
	enemy.die_quietly()
	view._look_for_leftovers()
	assert_int(pursuer.parts.size()).is_equal(0)
	enemy.global_position += Vector2(2000.0, 0.0)
	view._look_for_leftovers()
	assert_int(pursuer.parts.size()).is_equal(1)
	view._scrap_left = 0.0
	view._look_for_leftovers()
	assert_int(pursuer.parts.size()).is_equal(1)


func test_he_leaves_alone_the_dead_you_converted() -> void:
	_start("lonja")
	var enemy: Guard = zone.guards()[0]
	enemy.global_position = zone.player.global_position
	enemy.die_quietly()
	view._look_for_leftovers()
	zone.converted_ids.append(zone.id_of_guard(enemy))
	enemy.global_position += Vector2(2000.0, 0.0)
	view._look_for_leftovers()
	assert_int(pursuer.parts.size()).is_equal(0)


func test_he_takes_the_pieces_you_walk_past() -> void:
	_start("lonja")
	var at: Vector2 = zone.player.global_position + Vector2(100.0, 0.0)
	zone._add_item("pierna_prueba", Interactable.Kind.PICKUP_LEG, at)
	var item: Interactable = zone.items["pierna_prueba"]
	zone.add_rare_item("rara_r03", at, RarePieces.slots_of("r03"))
	view._look_for_leftovers()
	zone.player.global_position += Vector2(-900.0, 0.0)
	view._look_for_leftovers()
	assert_bool(item.used).is_true()
	assert_bool(zone.items["rara_r03"].used).is_false()
	assert_int(pursuer.parts.size()).is_equal(1)


func test_he_grows_and_gets_angrier() -> void:
	var one: Pursuer = Pursuer.new()
	for slot: int in ModularBody.Slot.values():
		one.take_yours(BodyPiece.new(ModularBody.kind_of(slot as ModularBody.Slot)))
	assert_int(one.stage()).is_equal(Pursuer.Stage.WHOLE)
	assert_bool(one.is_ready()).is_false()
	one.advance(Pursuer.FIRST_WAIT)
	assert_bool(one.is_ready()).is_true()
	assert_bool(one.take_scrap(BodyPiece.new(BodyPiece.Kind.ARM))).is_false()
	one.take_yours(BodyPiece.new(BodyPiece.Kind.ARM))
	assert_int(one.stash.size()).is_equal(1)


func test_an_incomplete_double_only_watches() -> void:
	_start("lonja")
	_feed(3)
	view.appear(zone.start_point() + Vector2(300.0, 0.0))
	assert_bool(view.node.passive).is_true()
	assert_bool(zone.guards().has(view.node)).is_true()


func test_a_grown_double_comes_for_you_and_gives_the_pieces_back() -> void:
	_start("lonja")
	_feed(6)
	view.appear(view._far_spot())
	assert_bool(view.node.passive).is_false()
	view._follow(0.1)
	assert_int(view.node.state).is_equal(Guard.State.INVESTIGATE)
	var body: ModularBody = zone.player.body
	var before: int = body.spare_count() + body.equipped_count()
	view.node.take_damage(1000.0)
	assert_int(body.spare_count() + body.equipped_count()).is_equal(before + 6)
	assert_int(pursuer.stage()).is_equal(Pursuer.Stage.SCRAPS)
	assert_int(pursuer.beaten).is_equal(1)
	assert_array(zone.fallen_ids).not_contains([ZoneDouble.ID])


func test_a_rare_piece_is_never_lost() -> void:
	_start("lonja")
	var body: ModularBody = zone.player.body
	for _i: int in range(ModularBody.MAX_SPARES):
		body.add_spare(ModularBody.Slot.HEAD, BodyPiece.new(BodyPiece.Kind.HEAD))
	pursuer.take_yours(RarePieces.build_piece("r05", zone.catalog))
	_feed(4)
	view.appear(view._far_spot())
	view.node.take_damage(1000.0)
	assert_str((pursuer.parts[ModularBody.Slot.HEAD] as BodyPiece).rare).is_equal("r05")


func test_he_follows_you_to_the_next_zone() -> void:
	_start("lonja")
	_feed(4)
	view.appear(view._far_spot())
	var next: String = zone.zone_definition().corridors()[0]["to"]
	assert_bool(manager.enter(next)).is_true()
	await get_tree().process_frame
	_settle()
	assert_float(pursuer.left).is_equal(Pursuer.FOLLOW_WAIT)
	assert_bool(view.is_present()).is_false()


func test_he_is_saved() -> void:
	var one: Pursuer = Pursuer.new()
	one.take_yours(BodyPiece.new(BodyPiece.Kind.LEG))
	one.beaten = 2
	one.left = 12.0
	var copy: Pursuer = Pursuer.new()
	copy.restore(JSON.parse_string(JSON.stringify(one.to_dict())))
	assert_dict(copy.to_dict()).is_equal(one.to_dict())
	copy.restore({})
	assert_int(copy.parts.size()).is_equal(1)
