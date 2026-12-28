extends GdUnitTestSuite
## Situaciones que fuerzan la vista (ADR 0086): duran poco, devuelven la cámara y no hacen perder.

var manager: ZoneManager
var zone: ZoneBase
var gags: ViewGags


func before_test() -> void:
	TestSupport.reset_session()
	InputBindings.install()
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
	manager.set_process(false)
	zone = manager.current_zone
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	gags = zone.gags
	gags.set_process(false)
	gags._wait(0.0)
	ViewGags.auto_play = true


func after_test() -> void:
	ViewGags.auto_play = false
	OrbitCamera.shot = null
	GameSettings.reset()
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false
	get_tree().auto_accept_quit = true


func _own_third(on: bool) -> void:
	GameSettings.third_person = on
	zone.views.refresh()


## Sin la pausa que se abre antes de pelear.
func _fight() -> void:
	var foe: Guard = zone.guards()[0]
	foe.set_passive(false)
	foe.join_fight()
	zone.fight._physics_process(0.1)
	assert_bool(zone.is_in_combat()).is_true()


func _rested() -> void:
	gags._state["rest"] = 0.0
	(gags._state["again"] as Dictionary).clear()


func test_every_gag_starts_and_gives_the_view_back() -> void:
	for id: String in gags._data["gags"]:
		_rested()
		_own_third(gags._data["gags"][id]["view"] == "2d")
		var own: bool = GameSettings.third_person
		var target: Node2D = zone.player
		if id in ["jefe", "doble", "mutacion"]:
			target = zone.guards()[0]
		assert_bool(gags.play(StringName(id), target)).override_failure_message(id).is_true()
		assert_bool(WorldView.third != null).override_failure_message(id).is_equal(not own)
		assert_bool(OrbitCamera.shot != null).override_failure_message(id).is_equal(not own)
		for step: int in range(200):
			if zone.views.view != null and WorldView.third != null:
				zone.views.view._process(0.1)
			gags._go_on(0.1)
			if gags.current.is_empty():
				break
		assert_str(gags.current).override_failure_message(id).is_empty()
		assert_bool(WorldView.third != null).override_failure_message(id).is_equal(own)
		assert_object(OrbitCamera.shot).is_null()
		assert_bool(GameSettings.third_person).is_equal(own)
		assert_bool(get_tree().paused).override_failure_message(id).is_false()


func test_rests_for_minutes_between_gags() -> void:
	assert_bool(gags.play(&"doble", zone.guards()[0])).is_true()
	gags._finish(false)
	gags._wait(ViewGags.REST - 1.0)
	assert_bool(gags.play(&"sombra", zone.player)).is_false()
	gags._wait(1.1)
	assert_bool(gags.play(&"doble", zone.guards()[0])).is_false()
	assert_bool(gags.play(&"sombra", zone.player)).is_true()


func test_v_takes_the_view_back_without_changing_the_chosen_one() -> void:
	assert_bool(gags.play(&"jefe", zone.guards()[0])).is_true()
	assert_bool(get_tree().paused).is_true()
	zone.views.toggle()
	assert_str(gags.current).is_empty()
	assert_object(WorldView.third).is_null()
	assert_bool(GameSettings.third_person).is_false()
	assert_bool(get_tree().paused).is_false()


func test_can_be_switched_off() -> void:
	GameSettings.camera_gags = false
	assert_bool(gags.play(&"doble", zone.guards()[0])).is_false()


func test_a_fight_cuts_the_quiet_ones_and_stops_time_for_the_rest() -> void:
	assert_bool(gags.play(&"sombra", zone.player)).is_true()
	_fight()
	gags._go_on(0.1)
	assert_str(gags.current).is_empty()
	get_tree().paused = false
	_rested()
	assert_bool(gags.play(&"cotilla", zone.player)).is_false()
	zone.ai.team.ignored = 1
	assert_bool(gags.play(&"cotilla", zone.player)).is_true()
	assert_bool(get_tree().paused).is_true()


func test_losing_a_piece_in_a_fight_makes_the_paper() -> void:
	_fight()
	get_tree().paused = false
	zone.player.body.damage(ModularBody.Slot.ARM_MAIN_LEFT, BodyPiece.MAX_DURABILITY)
	assert_bool(gags.current == &"foto").is_true()
	gags._go_on(ViewGags.PHOTO_AT + 0.1)
	assert_object(gags._photo).is_not_null()


func test_without_a_head_you_see_from_above_until_you_wear_one() -> void:
	_own_third(true)
	var body: ModularBody = zone.player.body
	body.add_spare(ModularBody.Slot.HEAD, BodyPiece.new(BodyPiece.Kind.HEAD))
	body.add_spare(ModularBody.Slot.HEAD, BodyPiece.new(BodyPiece.Kind.HEAD))
	body.damage(ModularBody.Slot.HEAD, BodyPiece.MAX_DURABILITY)
	assert_bool(gags.current == &"cabeza").is_true()
	assert_object(WorldView.third).is_null()
	get_tree().paused = false
	gags._go_on(6.0)
	assert_bool(gags.current == &"cabeza").is_true()
	body.ensure_head()
	gags._go_on(0.1)
	assert_str(gags.current).is_empty()
	assert_object(WorldView.third).is_not_null()


func test_the_wait_is_saved_with_the_game() -> void:
	gags.play(&"doble", zone.guards()[0])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(manager.oddities))
	assert_float(float(saved[ViewGags.STATE]["rest"])).is_equal(ViewGags.REST)
	assert_bool((saved[ViewGags.STATE]["again"] as Dictionary).has("doble")).is_true()
