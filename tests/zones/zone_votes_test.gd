extends GdUnitTestSuite
## Votaciones de las IAs (ADR 0077).

var manager: ZoneManager
var zone: ZoneBase
var votes: ZoneVotes
var team: AiTeam

const PEACE: Dictionary = {"text": "Paz.", "next": "", "requires": [], "forbids": [], "sets": ["paz"]}
const WAR: Dictionary = {"text": "Guerra.", "next": "", "requires": [], "forbids": [], "sets": ["guerra"]}
const BYE: Dictionary = {"text": "Adiós.", "next": "", "requires": [], "forbids": [], "sets": []}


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
	votes = zone.zone_votes
	team = zone.ai.team
	team.active = ["mama", "abuela", "troll"]
	manager.set_process(false)
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _decide(option: Dictionary) -> void:
	votes.annotate([PEACE, WAR, BYE])
	votes._on_chosen(option)


func test_each_ai_votes_and_the_answers_say_who() -> void:
	var notes: Array = votes.annotate([PEACE, WAR, BYE])
	assert_str(notes[0]).contains("Abuela RAM").contains("Mamá")
	assert_str(notes[1]).contains("Troll")
	assert_str(notes[2]).is_empty()
	assert_str(votes.winner()).is_equal("paz")


func test_small_talk_is_not_voted() -> void:
	assert_array(votes.annotate([BYE])).is_empty()
	assert_dict(votes.ballot).is_empty()


func test_a_tie_has_no_winner() -> void:
	team.active = ["mama", "troll"]
	votes.annotate([PEACE, WAR])
	assert_str(votes.winner()).is_empty()


func test_ignoring_them_ends_in_a_strike_and_it_passes() -> void:
	for _time: int in range(ZoneVotes.IGNORED_LIMIT):
		_decide(WAR)
	assert_bool(team.silenced).is_true()
	assert_bool(team.can_speak("mama")).is_false()
	votes.annotate([PEACE, WAR])
	assert_dict(votes.ballot).is_empty()
	team.tick(ZoneVotes.STRIKE_TIME + 1.0)
	assert_bool(team.can_speak("mama")).is_true()


func test_heeding_them_earns_a_favour_that_survives_saving() -> void:
	for _time: int in range(ZoneVotes.HEEDED_LIMIT):
		_decide(PEACE)
	assert_int(team.favours).is_equal(1)
	var other: AiTeam = AiTeam.new()
	other.restore(team.to_dict(), RandomNumberGenerator.new())
	assert_int(other.favours).is_equal(1)


func test_the_favour_stuns_who_attacks_you() -> void:
	team.favours = 1
	var enemy: Guard = zone.guards()[0]
	enemy.set_passive(false)
	enemy.global_position = zone.player.global_position + Vector2(100.0, 0.0)
	enemy.state = Guard.State.ALERT
	votes._scream()
	assert_int(enemy.state).is_equal(Guard.State.STUNNED)
	assert_int(team.favours).is_equal(0)


func test_the_real_case_dialogue_calls_the_vote() -> void:
	zone.investigation.flags["oido_remedios"] = true
	zone.investigation._show_node("remedios_start")
	assert_int(votes.ballot.size()).is_equal(3)
	var options: Array = zone.investigation.available_options("remedios_start")
	for index: int in range(options.size()):
		if options[index]["sets"] == ["guerra"]:
			zone.investigation.choose(index)
			break
	assert_dict(votes.ballot).is_empty()
	# Dos pedían esperar: decidir no las ofende.
	assert_int(team.ignored).is_equal(0)
