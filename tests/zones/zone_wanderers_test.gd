extends GdUnitTestSuite
## Grupos errantes dentro de una zona montada por el gestor (ADR 0062).

const CREW: String = "grupo_excursion"
const RIVAL: String = "grupo_comision"

var manager: ZoneManager
var zone: ZoneBase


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


## Los vigilantes y el reloj de los grupos no interfieren en lo que se prueba.
func _settle() -> void:
	zone = manager.current_zone
	manager.set_process(false)
	get_tree().paused = false
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _view() -> ZoneWanderers:
	return zone.zone_wanderers


func _group_next_to_player(id: String) -> Interactable:
	var node: Interactable = _view().node_of(id)
	node.global_position = zone.player.global_position + Vector2(60.0, 0.0)
	return node


func _choose(text: String) -> void:
	var case: InvestigationDirector = zone.investigation
	var options: Array = case.available_options(case.current_node)
	for index: int in range(options.size()):
		if options[index]["text"] == text:
			case.choose(index)
			return
	fail("No está la respuesta «%s»" % text)


func _close() -> void:
	var case: InvestigationDirector = zone.investigation
	while not case.current_node.is_empty():
		case.choose(case.available_options(case.current_node).size() - 1)


func _talk(id: String) -> void:
	_group_next_to_player(id)
	_view()._physics_process(0.01)
	assert_str(zone.investigation.current_node).is_equal(id + "_alto")


func test_a_group_stops_you_and_becomes_a_friend_everywhere() -> void:
	await _start("taller")
	_talk(CREW)
	assert_float(zone.investigation.answer_time_left).is_greater(0.0)
	_choose("Soy el guía. A su derecha, un muro. Precioso, ¿verdad?")
	_close()
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.remembers(CREW, Wanderers.FRIEND)).is_true()
	# Hablar con gente de paso no descubre los retos de la zona.
	assert_array(zone.investigation.known.keys()).is_empty()
	# En otra zona te reconocen y ya no te dan el alto.
	manager.wanderers._state[CREW]["zone"] = "paso"
	manager.enter("paso")
	_settle()
	_group_next_to_player(CREW)
	_view()._physics_process(0.01)
	assert_str(zone.investigation.current_node).is_empty()
	zone.on_item_activated(_view().node_of(CREW))
	assert_str(zone.investigation.current_node).is_equal(CREW + "_amigo")
	_close()


func test_crouching_avoids_them() -> void:
	await _start("taller")
	zone.player.is_crouching = true
	_group_next_to_player(CREW)
	_view()._check_meetings()
	assert_str(zone.investigation.current_node).is_empty()


func test_silence_offends_them_and_next_time_it_is_a_fight() -> void:
	await _start("taller")
	_talk(CREW)
	_close()
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.remembers(CREW, Wanderers.ANGRY)).is_true()
	zone.investigation.open_dialogue(CREW)
	assert_str(zone.investigation.current_node).is_equal(CREW + "_enfado")
	_close()
	_view()._physics_process(0.01)
	assert_int(_view().fighters_of(CREW).size()).is_equal(3)
	assert_object(_view().node_of(CREW)).is_null()


func test_beating_them_gives_a_piece_and_they_leave_the_roads() -> void:
	await _start("taller")
	_talk(CREW)
	_choose("Se acabó la visita guiada")
	_view()._physics_process(0.01)
	var before: int = _spares()
	for fighter: Guard in _view().fighters_of(CREW):
		assert_bool(fighter.is_alert()).is_true()
		fighter.take_damage(1000.0)
	_view()._physics_process(0.01)
	assert_int(_spares()).is_equal(before + 1)
	assert_bool(manager.wanderers.remembers(CREW, Wanderers.BEATEN)).is_true()
	assert_str(manager.wanderers.zone_of(CREW)).is_empty()
	assert_bool(manager.wanderers.held.is_empty()).is_true()


func test_running_away_from_a_fight_regroups_the_survivors() -> void:
	await _start("taller")
	_talk(CREW)
	_choose("Se acabó la visita guiada")
	_view()._physics_process(0.01)
	(_view().fighters_of(CREW)[0] as Guard).take_damage(1000.0)
	for fighter: Guard in _view().fighters_of(CREW).slice(1):
		fighter.process_mode = Node.PROCESS_MODE_DISABLED
		fighter.state = Guard.State.PATROL
	_view()._physics_process(ZoneWanderers.CALM_TIME + 0.1)
	assert_object(_view().node_of(CREW)).is_not_null()
	assert_int(manager.wanderers.size_of(CREW)).is_equal(2)
	assert_int(int(_view().node_of(CREW).art_entry[3])).is_equal(2)


func test_leaving_in_the_middle_of_a_fight_frees_the_group() -> void:
	await _start("taller")
	_talk(CREW)
	_choose("Se acabó la visita guiada")
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.held.has(CREW)).is_true()
	manager.enter("paso")
	assert_bool(manager.wanderers.held.has(CREW)).is_false()


func test_a_spare_piece_buys_their_trust_and_a_tip() -> void:
	await _start("taller")
	zone.reward_battle_piece("jubilado")
	var before: int = _spares()
	_talk(CREW)
	_choose("Os doy una pieza de repuesto y tan amigos")
	_close()
	_view()._physics_process(0.01)
	assert_int(_spares()).is_equal(before - 1)
	assert_bool(manager.is_known("lonja")).is_true()


func test_they_can_be_sent_after_their_rivals() -> void:
	await _start("taller")
	_talk(CREW)
	_choose("Los de la Comisión Errante dicen que sois viejos")
	_close()
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.is_hunting(CREW)).is_true()


func _text() -> String:
	var case: InvestigationDirector = zone.investigation
	return case.case_data["dialogue"][case.current_node]["text"]


## ADR 0112: cuentan todo lo que les hiciste, no solo lo último.
func test_they_bring_up_everything_you_did() -> void:
	await _start("taller")
	zone.reward_battle_piece("jubilado")
	_talk(CREW)
	assert_str(_text()).not_contains("repuesto {veces}")
	_choose("Os doy una pieza de repuesto y tan amigos")
	_close()
	_view()._physics_process(0.01)
	zone.investigation.open_dialogue(CREW)
	assert_str(_text()).contains("Nos diste un repuesto una vez")
	_choose("Los de la Comisión Errante dicen que sois viejos")
	_close()
	_view()._physics_process(0.01)
	zone.investigation.open_dialogue(CREW)
	assert_str(_text()).contains("a por la Comisión una vez").contains("Nos diste un repuesto una vez")
	_choose("Los de la Comisión Errante dicen que sois viejos")
	_close()
	_view()._physics_process(0.01)
	# A la tercera no pican.
	manager.wanderers._state[CREW]["hunting"] = false
	zone.investigation.open_dialogue(CREW)
	assert_str(_text()).contains("a por la Comisión 2 veces")
	_choose("Los de la Comisión Errante dicen que sois viejos")
	assert_str(zone.investigation.current_node).is_equal(CREW + "_escarmentados")
	_close()
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.is_hunting(CREW)).is_false()


func test_an_old_gift_buys_one_pardon() -> void:
	await _start("taller")
	manager.wanderers.note(CREW, Wanderers.GIFT)
	_view()._remember(CREW, Wanderers.ANGRY)
	_view()._refresh_dialogue(CREW)
	zone.investigation.open_dialogue(CREW)
	_choose("Acordaos de la pieza que os di")
	_close()
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.remembers(CREW, Wanderers.FRIEND)).is_true()
	_view()._remember(CREW, Wanderers.ANGRY)
	zone.investigation.open_dialogue(CREW)
	var texts: Array = zone.investigation.available_options(zone.investigation.current_node).map(func(one: Dictionary) -> String: return one["text"])
	assert_array(texts).not_contains(["Acordaos de la pieza que os di"])


func test_two_thrashings_are_not_forgiven_with_words() -> void:
	await _start("taller")
	for _time: int in range(2):
		manager.wanderers.note(CREW, Wanderers.THRASHING)
	_view()._remember(CREW, Wanderers.BEATEN)
	_view()._refresh_dialogue(CREW)
	zone.investigation.open_dialogue(CREW)
	_choose("Lo de la otra vez, sin rencores")
	assert_str(zone.investigation.current_node).is_equal(CREW + "_no_cuela")
	_close()
	_view()._physics_process(0.01)
	assert_bool(manager.wanderers.remembers(CREW, Wanderers.FRIEND)).is_false()


## Las IAs ayudan o sabotean según su carácter.
func test_an_ai_can_answer_for_you() -> void:
	for pair: Array in [["mama", Wanderers.FRIEND], ["troll", Wanderers.ANGRY]]:
		await _start("taller")
		_view().add_ai_option(CREW, pair[0])
		zone.investigation.open_dialogue(CREW)
		var options: Array = zone.investigation.available_options(zone.investigation.current_node)
		assert_str(options[-1]["text"]).is_equal("(No decir nada)")
		_choose("Que conteste %s por mí" % zone.ai.team.ais[pair[0]]["name"])
		_close()
		_view()._physics_process(0.01)
		assert_bool(manager.wanderers.remembers(CREW, pair[1])).override_failure_message(pair[0]).is_true()
		manager.current_zone.free()
		manager.current_zone = null


func test_they_leave_walking_and_arrive_by_the_corridor() -> void:
	await _start("taller")
	manager.wanderers.moved.emit(CREW, "taller", "paso")
	var node: Interactable = _view().node_of(CREW)
	assert_bool(node.used).is_true()
	for step: int in range(4000):
		_view()._physics_process(0.05)
		if _view().node_of(CREW) == null:
			break
	assert_object(_view().node_of(CREW)).is_null()
	assert_bool(zone.investigation.visitors.has(CREW)).is_false()
	manager.wanderers.moved.emit(RIVAL, "paso", "taller")
	assert_vector(_view().node_of(RIVAL).position).is_equal(zone.zone_definition().entry_point("paso"))


func test_every_zone_can_host_every_group() -> void:
	for id: String in ["despliegue_cero", "cumbre", "gran_mercado"]:
		await _start(id)
		zone.player.is_crouching = true
		for group: String in manager.wanderers.ids():
			if _view().node_of(group) == null:
				_view()._enter(group, _view()._quiet_spot())
		assert_array(zone.investigation.validate()).is_empty()
		for step: int in range(200):
			_view()._physics_process(0.1)
		for group: String in manager.wanderers.ids():
			assert_object(_view().node_of(group)).is_not_null()
		manager.current_zone.free()
		manager.current_zone = null


func test_groups_are_saved_with_the_game() -> void:
	await _start("taller")
	manager.wanderers.remember(CREW, Wanderers.BEATEN)
	manager.wanderers.note(CREW, Wanderers.THRASHING)
	manager.wanderers.advance(900.0)
	manager.autosave()
	var where: String = manager.wanderers.zone_of(CREW)
	manager.current_zone.free()
	manager.current_zone = null
	await _start("taller")
	assert_str(manager.wanderers.zone_of(CREW)).is_equal(where)
	assert_bool(manager.wanderers.remembers(CREW, Wanderers.BEATEN)).is_true()
	assert_int(manager.wanderers.times(CREW, Wanderers.THRASHING)).is_equal(1)


func _spares() -> int:
	var total: int = 0
	for slot: int in ModularBody.Slot.values():
		total += zone.player.body.spares(slot as ModularBody.Slot).size()
	return total
