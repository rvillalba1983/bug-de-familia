extends GdUnitTestSuite
## El periódico de la zona (ADR 0078) y el final a tu medida (ADR 0079).

var manager: ZoneManager
var zone: ZoneBase
var press: ZonePress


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
	press = zone.zone_press
	manager.set_process(false)
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _standing() -> float:
	return float(zone.live_world.sim.player_standing.get("grux", 0.0))


func test_it_prints_only_when_there_is_news() -> void:
	press._physics_process(ZonePress.CHECK_INTERVAL + 1.0)
	assert_int(manager.press.number).is_equal(0)
	manager.deeds.note(Deeds.KILLED, "lonja", "grux")
	manager.deeds.note(Deeds.PRANK, "lonja", "grux")
	press._physics_process(ZonePress.CHECK_INTERVAL + 1.0)
	assert_int(manager.press.number).is_equal(1)
	assert_bool(manager.press.has_news(manager.deeds)).is_false()


func test_bad_news_go_first_and_people_believe_them() -> void:
	manager.deeds.note(Deeds.PRANK, "lonja", "grux")
	manager.deeds.note(Deeds.KILLED, "lonja", "grux")
	press.publish()
	assert_str(manager.press.tone).is_equal(Press.BAD)
	assert_int(manager.press.pages.size()).is_equal(Press.PAGES)
	for page: Dictionary in manager.press.pages:
		assert_bool(str(page["title"] + page["text"]).contains("{")).is_false()
	assert_float(_standing()).is_less(0.0)


func test_good_news_help() -> void:
	manager.deeds.note("paz", "lonja")
	manager.deeds.note(Deeds.WAR_STOPPED, "lonja")
	press.publish()
	assert_str(manager.press.tone).is_equal(Press.GOOD)
	assert_float(_standing()).is_greater(0.0)


func test_you_can_complain_once_and_close() -> void:
	press.read()
	assert_bool(get_tree().paused).is_true()
	assert_int(press.screen.buttons.size()).is_equal(2)
	press.screen.buttons[1].pressed.emit()
	assert_int(press.screen.buttons.size()).is_equal(1)
	assert_str(manager.press.tone).is_not_equal(Press.ODD)
	press.screen.buttons[0].pressed.emit()
	assert_object(press.screen).is_null()
	assert_bool(get_tree().paused).is_false()


func test_the_edition_is_saved() -> void:
	manager.deeds.note("paz", "lonja")
	press.publish()
	var other: Press = Press.new()
	other.restore(JSON.parse_string(JSON.stringify(manager.press.to_dict())))
	assert_int(other.number).is_equal(1)
	assert_str(other.pages[0]["title"]).is_equal(manager.press.pages[0]["title"])


func test_every_deed_has_its_article() -> void:
	for kind: String in [
		Deeds.PRANK, Deeds.KILLED, Deeds.CONVERTED, Deeds.DARE, Deeds.DARE_LOST, Deeds.BOSS, Deeds.WAR_STOPPED,
		Deeds.PIECE_LOST, Deeds.BURIED, Deeds.DOUBLE_BEATEN, Deeds.MEMORY, Deeds.REUNION,
		Trial.FREED, Trial.FINED, Trial.GUILTY, "paz", "tregua", "guerra",
	]:
		assert_bool(manager.press.data["articles"].has(kind)).override_failure_message(kind).is_true()


func test_the_lonja_has_a_kiosk() -> void:
	assert_object(press.kiosk).is_not_null()


func _decide(amount: int, outcome: String) -> void:
	for zone_id: String in manager.registry.ids().slice(0, amount):
		manager.deeds.note_once(outcome, zone_id)


func test_the_ending_waits_until_there_is_a_story() -> void:
	press.read()
	assert_int(press.screen.buttons.size()).is_equal(2)
	press._close()
	_decide(6, "paz")
	press.read()
	assert_int(press.screen.buttons.size()).is_equal(3)


func test_the_epilogue_can_be_read_whole_and_the_game_goes_on() -> void:
	_decide(6, "guerra")
	press.read()
	press.screen.buttons[2].pressed.emit()
	assert_object(press.epilogue_screen).is_not_null()
	for _page: int in range(10):
		if press.epilogue_screen == null:
			break
		assert_bool((press.epilogue_screen.speech.text + press.epilogue_screen.title.text).contains("{")).is_false()
		press.epilogue_screen.buttons[0].pressed.emit()
	assert_object(press.epilogue_screen).is_null()
	assert_bool(get_tree().paused).is_false()
	assert_object(manager.current_zone).is_not_null()


func test_the_ending_depends_on_what_you_did() -> void:
	assert_str(press._epilogue().ending()["id"]).is_equal("nadie")
	_decide(5, "tregua")
	assert_str(press._epilogue().ending()["id"]).is_equal("tregua")
	for _time: int in range(20):
		manager.deeds.note(Deeds.KILLED, "lonja", "grux")
	assert_str(press._epilogue().ending()["id"]).is_equal("carnicero")


func test_offended_ais_speak_ill_and_lost_ones_do_not_answer() -> void:
	var team: AiTeam = zone.ai.team
	var epilogue: Epilogue = press._epilogue()
	var good: String = epilogue.opinion("mama")
	team.offenses["mama"] = 1
	assert_str(epilogue.opinion("mama")).is_not_equal(good)
	team.lost.append("troll")
	assert_str(epilogue.opinion("troll")).is_equal(epilogue.data["ais"]["lost"])


func test_all_zones_decided_is_announced_once() -> void:
	_decide(24, "paz")
	press._check_all_done()
	assert_bool(manager.deeds.once.has(ZonePress.ALL_DONE)).is_true()
	assert_int(Epilogue.decided_zones(manager.deeds).size()).is_equal(24)
