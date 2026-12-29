extends GdUnitTestSuite
## Pelea física con una IA (ADR 0103).

var manager: ZoneManager
var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	manager.start("taller")
	manager.set_process(false)
	zone = manager.current_zone
	zone.ai.team.active = ["rencorosa", "mama", "nihil"]


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _provoke(id: String) -> void:
	zone.ai.team.active = [id]
	zone.ai.team.offenses[id] = int(zone.ai.team.ais[id]["tolerance"]) - 1
	zone.ai.on_all_wrong()


func test_beating_the_ai_loses_it_forever() -> void:
	_provoke("rencorosa")
	assert_str(zone.zone_brawl.angry()).is_equal("rencorosa")
	assert_array(zone.ai.team.lost).is_empty()
	zone.zone_brawl.start()
	assert_bool(zone.nav.is_walkable(zone.zone_brawl.fighter.global_position)).is_true()
	zone.zone_brawl.fighter.take_damage(9999.0)
	assert_array(zone.ai.team.lost).contains(["rencorosa"])
	assert_str(zone.zone_brawl.angry()).is_empty()


func test_holding_on_makes_it_forgive_you() -> void:
	_provoke("sargento_bit")
	zone.zone_brawl.start()
	zone.zone_brawl._physics_process(ZoneBrawl.TANTRUM + 1.0)
	assert_array(zone.ai.team.lost).is_empty()
	assert_bool(zone.ai.team.can_speak("sargento_bit")).is_true()
	assert_bool(zone.ai.team.is_last_straw("sargento_bit")).is_true()
	await get_tree().process_frame
	assert_object(zone.guard_by_id(ZoneBrawl.ID)).is_null()


func test_the_quiet_ones_just_leave() -> void:
	_provoke("abuela")
	assert_str(zone.zone_brawl.angry()).is_empty()
	assert_array(zone.ai.team.lost).contains(["abuela"])


func test_every_fighter_exists_and_can_be_drawn() -> void:
	for id: String in DataFile.load_dictionary(ZoneBrawl.DATA_PATH)["fighters"]:
		assert_bool(zone.ai.team.ais.has(id)).override_failure_message(id).is_true()
		assert_dict(AiFace.face_of(id)).is_not_empty()
