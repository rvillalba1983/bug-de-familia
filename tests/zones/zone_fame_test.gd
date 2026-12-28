extends GdUnitTestSuite
## Fama, motes, carteles y juicio (ADR 0074).

const RACE: String = "grux"

var manager: ZoneManager
var zone: ZoneBase
var fame: ZoneFame


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800
	_open("lonja")


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _open(zone_id: String) -> void:
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	assert_bool(manager.start(zone_id)).is_true()
	zone = manager.current_zone
	fame = zone.zone_fame
	manager.set_process(false)
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED


func _trial(seed_value: int = 1) -> Trial:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return Trial.new(RACE, 7, zone.ai.team.active, rng)


func _press(index: int) -> void:
	fame.screen.buttons[index].pressed.emit()


func test_killing_a_neighbour_is_a_deed_and_a_crime() -> void:
	var id: String = zone.live_world.citizens.keys()[0]
	var race: String = zone.live_world.sim.npcs[id].species
	zone.live_world.on_citizen_gone(id)
	assert_int(manager.deeds.count_race(Deeds.KILLED, race)).is_equal(1)
	assert_float(manager.deeds.wanted(race)).is_equal(1.0)


func test_battle_deaths_are_not_your_fault() -> void:
	zone.live_world.battle_casualty = true
	zone.live_world.on_citizen_gone(zone.live_world.citizens.keys()[0])
	assert_int(manager.deeds.count(Deeds.KILLED)).is_equal(0)


func test_the_best_earned_title_wins_and_can_change() -> void:
	assert_dict(fame.title()).is_empty()
	for index: int in 3:
		manager.deeds.note(Deeds.PRANK, "lonja")
	assert_str(fame.title()["id"]).is_equal("tocapelotas")
	assert_str(manager.deeds.title).is_equal("tocapelotas")
	for index: int in 10:
		manager.deeds.note(Deeds.KILLED, "lonja")
	assert_str(fame.title()["id"]).is_equal("desguazador")


func test_a_zone_ending_counts_only_once() -> void:
	zone.investigation.set_flag("paz")
	zone.investigation.set_flag("otra_cosa")
	assert_int(manager.deeds.count("paz")).is_equal(1)


func test_posters_hang_when_wanted_and_tearing_one_helps() -> void:
	assert_array(fame.posters).is_empty()
	manager.deeds.accuse(RACE, 4.0)
	fame._hang_posters()
	assert_int(fame.posters.size()).is_equal(ZoneFame.POSTERS)
	fame.posters[0].activate()
	assert_int(fame.posters.size()).is_equal(ZoneFame.POSTERS - 1)
	assert_float(manager.deeds.wanted(RACE)).is_equal(3.0)


func test_nobody_is_judged_in_the_middle_of_a_fight() -> void:
	_open("el_enchufe")
	assert_bool(fame.is_calm()).is_true()
	zone.ensure_battles().phase = BattleDirector.Phase.RUNNING
	assert_bool(fame.is_calm()).is_false()


func test_a_bailiff_comes_and_brings_the_summons() -> void:
	manager.deeds.accuse(RACE, ZoneFame.TRIAL_AT)
	assert_str(fame.wanted_by()).is_equal(RACE)
	assert_bool(fame.call_bailiff(RACE)).is_true()
	zone.player.global_position = (zone.live_world.citizens[fame.bailiff] as Guard).global_position
	fame._physics_process(0.1)
	assert_object(fame.screen).is_not_null()
	assert_bool(get_tree().paused).is_true()


func test_running_away_makes_it_worse() -> void:
	manager.deeds.accuse(RACE, ZoneFame.TRIAL_AT)
	fame.open_trial(RACE)
	_press(1)
	assert_object(fame.screen).is_null()
	assert_float(manager.deeds.wanted(RACE)).is_equal(ZoneFame.TRIAL_AT + ZoneFame.RUN_PENALTY)
	var hunters: Array = zone.live_world.citizens.values().filter(func(enemy: Guard) -> bool: return not enemy.passive)
	assert_int(hunters.size()).is_equal(ZoneFame.HUNTERS)
	assert_bool(get_tree().paused).is_false()


func test_a_whole_trial_can_be_played_to_the_verdict() -> void:
	manager.deeds.accuse(RACE, ZoneFame.TRIAL_AT)
	fame.open_trial(RACE)
	_press(0)
	for step: int in 20:
		if fame.screen == null:
			break
		_press(0)
	assert_object(fame.screen).is_null()
	assert_float(manager.deeds.wanted(RACE)).is_equal(0.0)
	var verdicts: int = 0
	for verdict: String in [Trial.FREED, Trial.FINED, Trial.GUILTY]:
		verdicts += manager.deeds.count(verdict)
	assert_int(verdicts).is_equal(1)


func test_trusting_the_loyal_ones_and_naming_the_traitor_frees_you() -> void:
	var trial: Trial = _trial()
	assert_array(trial.lawyers).contains([trial.traitor])
	var loyal: Array = trial.lawyers.filter(func(id: String) -> bool: return id != trial.traitor)
	for index: int in Trial.ROUNDS:
		trial.defend(loyal[index % loyal.size()])
	assert_bool(trial.must_accuse()).is_true()
	assert_bool(trial.accuse(trial.traitor)).is_true()
	assert_str(trial.verdict).is_equal(Trial.FREED)


func test_trusting_the_traitor_condemns_you() -> void:
	var trial: Trial = _trial()
	for index: int in Trial.ROUNDS:
		trial.defend(trial.traitor)
	var loyal: Array = trial.lawyers.filter(func(id: String) -> bool: return id != trial.traitor)
	assert_bool(trial.accuse(loyal[0])).is_false()
	assert_str(trial.verdict).is_equal(Trial.GUILTY)


func test_the_traitor_gives_itself_away_when_whispering() -> void:
	var trial: Trial = _trial(4)
	for id: String in trial.lawyers:
		var list: String = "shady" if id == trial.traitor else "loyal"
		assert_array(trial.data[list]).contains([trial.whisper(id)])


func test_forced_labour_wears_pieces_without_breaking_them() -> void:
	var body: ModularBody = zone.player.body
	body.equipped(ModularBody.Slot.HEAD).durability = 20.0
	fame._wear_everything()
	assert_float(body.equipped(ModularBody.Slot.HEAD).durability).is_equal(ZoneFame.MIN_DURABILITY)
	assert_float(body.equipped(ModularBody.Slot.LEG_LEFT).durability).is_equal(BodyPiece.MAX_DURABILITY - ZoneFame.FORCED_WEAR)
	assert_int(body.equipped_count()).is_equal(ModularBody.Slot.size())


func test_neighbours_sing_the_whole_song() -> void:
	for index: int in 3:
		manager.deeds.note(Deeds.PRANK, "lonja")
	fame._singer = zone.live_world.citizens.keys()[0]
	var verses: int = 0
	for step: int in 12:
		fame._sing(1.0)
		verses = maxi(verses, fame._verse)
	assert_int(verses).is_equal(fame.title()["song"].size())
	assert_str(fame._singer).is_empty()


func test_crimes_and_title_survive_saving() -> void:
	manager.deeds.accuse(RACE, 5.0)
	manager.deeds.title = "mechero"
	manager.deeds.note_once("paz", "lonja")
	var again: Deeds = Deeds.new()
	again.restore(JSON.parse_string(JSON.stringify(manager.deeds.to_dict())))
	again.note_once("paz", "lonja")
	assert_float(again.wanted(RACE)).is_equal(5.0)
	assert_str(again.title).is_equal("mechero")
	assert_int(again.count("paz")).is_equal(1)
