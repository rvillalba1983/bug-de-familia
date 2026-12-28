extends GdUnitTestSuite
## Entierro de una pieza y reunión de progenitores (ADR 0075).

var manager: ZoneManager
var zone: ZoneBase
var funeral: ZoneFuneral
var reunion: ZoneReunion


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
	funeral = zone.zone_funeral
	reunion = zone.zone_reunion
	manager.set_process(false)
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	var somebody: Guard = zone.live_world.free_citizen(zone.live_world.citizens.keys()[0])
	zone.player.global_position = somebody.global_position


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _lose_arm() -> void:
	zone.player.body.wear_piece(ModularBody.Slot.ARM_EXTRA_LEFT, 100000.0)


## Avanza el entierro hasta que acaba, sin ladrón.
func _hold_funeral() -> void:
	for _step: int in range(200):
		if not funeral.is_running():
			return
		if not funeral.thief.is_empty():
			zone.live_world.free_citizen(funeral.thief).global_position = zone.player.global_position
		funeral._physics_process(0.5)


func test_a_broken_piece_leaves_remains() -> void:
	_lose_arm()
	assert_object(funeral.remains).is_not_null()
	assert_int(manager.deeds.count(Deeds.PIECE_LOST)).is_equal(1)


func test_neighbours_come_and_you_keep_a_relic() -> void:
	_lose_arm()
	funeral.start()
	assert_int(funeral.guests.size()).is_between(1, ZoneFuneral.GUESTS)
	assert_bool(zone.live_world.is_borrowed(funeral.guests[0])).is_true()
	_hold_funeral()
	assert_int(manager.deeds.count(Deeds.BURIED)).is_equal(1)
	assert_bool(zone.live_world.is_borrowed(zone.live_world.citizens.keys()[0])).is_false()
	var relics: Array = []
	for slot: int in ModularBody.Slot.values():
		relics.append_array(zone.player.body.spares(slot as ModularBody.Slot).filter(
			func(piece: BodyPiece) -> bool: return piece.label.begins_with("De luto")
		))
	assert_int(relics.size()).is_equal(1)
	assert_int(relics[0].kind).is_equal(BodyPiece.Kind.ARM)


func test_a_thief_that_escapes_feeds_your_double() -> void:
	_lose_arm()
	funeral.start()
	funeral.steal(funeral.guests[-1])
	zone.live_world.free_citizen(funeral.thief).global_position = zone.player.global_position + Vector2(800.0, 0.0)
	var before: int = manager.pursuer.parts.size()
	funeral._physics_process(ZoneFuneral.THIEF_TIME + 0.1)
	assert_bool(funeral.is_running()).is_false()
	assert_int(manager.pursuer.parts.size()).is_equal(before + 1)
	assert_int(manager.deeds.count(Deeds.BURIED)).is_equal(0)


func test_leaving_suspends_it_and_the_remains_wait() -> void:
	_lose_arm()
	funeral.start()
	zone.player.global_position += Vector2(ZoneFuneral.ABANDON_RANGE * 2.0, 0.0)
	funeral._physics_process(0.1)
	assert_bool(funeral.is_running()).is_false()
	assert_bool(is_instance_valid(funeral.remains)).is_true()


func test_unburied_remains_fade_away() -> void:
	_lose_arm()
	funeral._physics_process(ZoneFuneral.REMAINS_TIME + 1.0)
	assert_object(funeral.remains).is_null()


func test_grades_follow_what_you_have_done() -> void:
	var deeds: Deeds = Deeds.new()
	var clean: FamilyGrades = FamilyGrades.new(deeds)
	for _time: int in range(5):
		deeds.note(Deeds.KILLED, "lonja", "grux")
		deeds.note("paz", "lonja")
	var after: FamilyGrades = FamilyGrades.new(deeds)
	assert_int(after.grades["ramon"]).is_less(clean.grades["ramon"])
	assert_int(after.grades["boletina"]).is_greater(clean.grades["boletina"])
	assert_int(after.grades.size()).is_equal(15)


func test_every_ending_can_be_reached() -> void:
	var best: Deeds = Deeds.new()
	var worst: Deeds = Deeds.new()
	var judges: Dictionary = DataFile.load_dictionary(FamilyGrades.DATA_PATH)["judges"]
	for id: String in judges:
		for _time: int in range(6):
			(best if int(judges[id]["sign"]) > 0 else worst).note(judges[id]["watch"], "lonja")
	assert_str(FamilyGrades.new(best).ending()).is_equal(FamilyGrades.PROUD)
	assert_str(FamilyGrades.new(worst).ending()).is_equal(FamilyGrades.SHAME)
	assert_str(FamilyGrades.new(Deeds.new()).ending()).is_equal(FamilyGrades.ADVICE)


func test_the_family_calls_when_there_is_enough_to_judge() -> void:
	assert_bool(reunion.is_due()).is_false()
	for _time: int in range(ZoneReunion.FIRST_AT):
		manager.deeds.note(Deeds.PRANK, "lonja")
	assert_bool(reunion.is_due()).is_true()
	ZoneReunion.auto_call = true
	reunion._physics_process(ZoneReunion.FIRST_WAIT + 1.0)
	ZoneReunion.auto_call = false
	assert_object(reunion.screen).is_not_null()
	assert_bool(get_tree().paused).is_true()
	for _step: int in range(20):
		if reunion.screen == null:
			break
		reunion.screen.buttons[0].pressed.emit()
	assert_object(reunion.screen).is_null()
	assert_bool(get_tree().paused).is_false()
	assert_bool(reunion.is_due()).is_false()


func test_a_proud_family_gives_a_piece() -> void:
	reunion.open()
	var body: ModularBody = zone.player.body
	var count: Callable = func() -> int:
		return ModularBody.Slot.values().reduce(func(sum: int, slot: int) -> int:
			return sum + body.spares(slot as ModularBody.Slot).size() + (0 if body.equipped(slot as ModularBody.Slot) == null else 1), 0)
	var before: int = count.call()
	reunion._on_finished(FamilyGrades.PROUD)
	assert_int(count.call()).is_equal(before + 1)
