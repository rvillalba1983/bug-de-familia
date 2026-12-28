extends GdUnitTestSuite
## Retos que proponen las IAs sobre la marcha (ADR 0068).

var zone: ZoneBase
var dares: AiDares


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/lonja.json"))
	zone.world_mode = true
	add_child(zone)
	get_tree().paused = false
	dares = zone.dares
	# Los avances se dan a mano: el reloj del reto no corre solo.
	dares.set_physics_process(false)
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _start(id: String) -> void:
	assert_bool(dares.offer(id)).is_true()
	dares.accept()


func _step(moved: float, delta: float = 0.1) -> void:
	zone.player.global_position += Vector2(moved, 0.0)
	dares._physics_process(delta)


func test_every_ai_and_dare_is_offered_in_its_own_words() -> void:
	for id: String in dares._dares:
		assert_bool(dares.offer(id)).is_true()
		var said: Dictionary = zone.ai.pending().back()
		assert_str(said["id"]).is_equal(dares.speaker)
		assert_str(said["text"]).contains(str(dares.dare()["text"]))
		dares.decline()
		assert_int(dares.phase).is_equal(AiDares.Phase.WAITING)


func test_an_ignored_offer_expires_without_counting_as_lost() -> void:
	dares.offer("cotilla")
	dares._physics_process(AiDares.OFFER_TIME + 1.0)
	assert_int(dares.phase).is_equal(AiDares.Phase.WAITING)
	assert_int(zone.ai.team.dares_lost).is_equal(0)


func test_nothing_is_offered_in_a_fight_or_when_the_zone_mutes_the_ais() -> void:
	zone.fight.phase = FightDirector.Phase.FIGHTING
	assert_bool(dares.offer("cotilla")).is_false()
	zone.fight.phase = FightDirector.Phase.CALM
	zone.ai.team.zone_silence = true
	assert_bool(dares.offer("cotilla")).is_false()


func test_walking_unseen_wins_and_being_seen_loses() -> void:
	_start("fantasma")
	_step(dares.goal() + 1.0)
	assert_int(zone.ai.team.dares_won).is_equal(1)
	_start("fantasma")
	zone.guards()[0].state = Guard.State.ALERT
	_step(10.0)
	assert_int(zone.ai.team.dares_lost).is_equal(1)


func test_only_crouched_steps_count() -> void:
	_start("puntillas")
	_step(300.0)
	assert_float(dares.progress).is_equal(0.0)
	zone.player.set_crouching(true)
	_step(300.0)
	assert_float(dares.progress).is_equal_approx(300.0, 0.5)


func test_running_away_is_measured_from_where_it_started() -> void:
	_start("carrera")
	_step(500.0)
	_step(-500.0)
	assert_float(dares.progress).is_equal_approx(0.0, 0.5)
	_step(dares.goal() + 1.0)
	assert_int(zone.ai.team.dares_won).is_equal(1)


func test_staying_still_allows_a_moment_to_stop() -> void:
	_start("estatua")
	_step(20.0, 1.0)
	assert_int(dares.phase).is_equal(AiDares.Phase.RUNNING)
	_step(0.0, AiDares.STILL_GRACE)
	_step(20.0, 0.1)
	assert_int(zone.ai.team.dares_lost).is_equal(1)


func test_talking_counts_each_neighbour_once() -> void:
	_start("cotilla")
	for id: String in ["a", "a", "b"]:
		zone.live_world.dialogue.opened.emit(id)
	assert_float(dares.progress).is_equal(2.0)
	zone.live_world.dialogue.opened.emit("c")
	assert_int(zone.ai.team.dares_won).is_equal(1)


func test_converting_and_answering_in_a_row() -> void:
	_start("fundidor")
	zone.conversion.converted.emit("x")
	zone.conversion.converted.emit("y")
	assert_int(zone.ai.team.dares_won).is_equal(1)
	_start("listillo")
	for correct: bool in [true, true, false, true, true]:
		dares._on_answered(correct)
	assert_float(dares.progress).is_equal(2.0)


func test_fights_without_losing_pieces_or_without_hitting() -> void:
	_start("intocable")
	zone.fight.fight_ended.emit()
	assert_int(dares.phase).is_equal(AiDares.Phase.RUNNING)
	zone.combat.struck.emit()
	zone.fight.fight_ended.emit()
	assert_int(zone.ai.team.dares_won).is_equal(1)
	_start("intocable")
	zone.player.body.piece_destroyed.emit(ModularBody.Slot.ARM_MAIN_LEFT)
	assert_int(zone.ai.team.dares_lost).is_equal(1)
	_start("manos_quietas")
	zone.combat.struck.emit()
	assert_int(zone.ai.team.dares_lost).is_equal(2)
	_start("manos_quietas")
	zone.fight.fight_ended.emit()
	assert_int(zone.ai.team.dares_won).is_equal(2)


func test_running_out_of_time_loses() -> void:
	_start("cotilla")
	dares._physics_process(float(dares.dare()["time"]) + 1.0)
	assert_int(zone.ai.team.dares_lost).is_equal(1)


func test_prizes_give_a_piece_or_repair_the_worst() -> void:
	var body: ModularBody = zone.player.body
	var before: int = body.spare_count() + body.equipped_count()
	_start("cotilla")
	dares.finish(true)
	assert_int(body.spare_count() + body.equipped_count()).is_equal(before + 1)
	body.equipped(ModularBody.Slot.LEG_LEFT).durability = 10.0
	_start("puntillas")
	dares.finish(true)
	assert_float(body.equipped(ModularBody.Slot.LEG_LEFT).durability).is_equal(10.0 + AiDares.REPAIR)


func test_the_score_is_saved_and_old_games_load() -> void:
	zone.ai.team.count_dare(true)
	var saved: Dictionary = zone.ai.team.to_dict()
	var team: AiTeam = AiTeam.new()
	team.restore(saved, zone.rng)
	assert_int(team.dares_won).is_equal(1)
	saved.erase("dares_won")
	saved.erase("dares_lost")
	team.restore(saved, zone.rng)
	assert_int(team.dares_won).is_equal(0)


func test_the_keys_accept_and_give_up() -> void:
	dares.offer("cotilla")
	var key: InputEventAction = InputEventAction.new()
	key.action = &"dare_accept"
	key.pressed = true
	dares._unhandled_input(key)
	assert_int(dares.phase).is_equal(AiDares.Phase.RUNNING)
	key.action = &"dare_decline"
	dares._unhandled_input(key)
	assert_int(zone.ai.team.dares_lost).is_equal(1)
