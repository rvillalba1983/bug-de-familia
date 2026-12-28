extends GdUnitTestSuite
## Guerras entre zonas en una zona montada por el gestor (ADR 0064).

var manager: ZoneManager
var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	Engine.time_scale = 1.0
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
	manager.set_process(false)
	get_tree().paused = false
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _enter(zone_id: String) -> void:
	assert_bool(manager.enter(zone_id)).is_true()
	_settle()


## Una guerra concreta, sin sorteo.
func _war(from: String, to: String, race: String) -> Dictionary:
	var war: Dictionary = {
		"from": from, "to": to, "race": race, "left": ZoneWars.MARCH_TIME, "support": "", "fighting": false,
	}
	manager.wars.wars.append(war)
	manager.wars.spent[from] = true
	manager.wars.declared.emit(war)
	return war


func _answer(text: String) -> void:
	zone.zone_front.envoy().activate()
	var case: InvestigationDirector = zone.investigation
	var options: Array = case.available_options(case.current_node)
	for index: int in range(options.size()):
		if (options[index]["text"] as String).contains(text):
			case.choose(index)
			break
	while not case.current_node.is_empty():
		case.choose(case.available_options(case.current_node).size() - 1)
	zone.zone_front._physics_process(0.01)


## Decide la batalla: el bando que no se nombra cae entero.
func _win_battle(winner: String) -> void:
	var director: BattleDirector = zone.battles
	if director.phase == BattleDirector.Phase.OFFER:
		director.choose(director.species.size() + 1)
	for id: String in director.sides[SpeciesCatalog.rival(winner)]:
		zone.live_world.battle_casualty = true
		(zone.live_world.citizens[id] as Guard).take_battle_hit(10000.0)
		zone.live_world.battle_casualty = false
	director._physics_process(0.01)


func _alive(race: String) -> int:
	return zone.live_world.sim.alive_of(race).size()


func test_a_case_that_ends_in_war_sends_people_against_a_neighbour() -> void:
	await _start("taller")
	zone.investigation.set_flag("guerra")
	zone.zone_front._physics_process(1.0)
	assert_array(manager.wars.wars).is_empty()
	zone.zone_front._physics_process(ZoneFront.DELAY)
	assert_int(manager.wars.wars.size()).is_equal(1)
	assert_object(zone.zone_front.envoy()).is_not_null()
	# No es del caso: tratar con él no descubre retos.
	_answer("No es asunto")
	assert_array(zone.investigation.known.keys()).is_empty()


func test_a_piece_calls_it_off() -> void:
	await _start("taller")
	_war("taller", "el_enchufe", "jubilado")
	zone.reward_battle_piece("jubilado")
	_answer("una pieza de repuesto")
	assert_array(manager.wars.wars).is_empty()
	assert_object(zone.zone_front.envoy()).is_null()


func test_taking_sides_is_remembered_in_the_other_zone() -> void:
	await _start("taller")
	var war: Dictionary = _war("taller", "el_enchufe", "jubilado")
	_answer("Voy a avisar")
	assert_str(war["support"]).is_equal(ZoneWars.DEFENDER)
	_enter("el_enchufe")
	assert_object(zone.zone_front.envoy()).is_not_null()
	manager.wars.advance(ZoneWars.MARCH_TIME, "el_enchufe")
	zone.zone_front._physics_process(0.01)
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.RUNNING)
	assert_str(zone.battles.joined).is_equal("mohocrata")


func test_defenders_hold_and_the_attackers_go_home() -> void:
	await _start("el_enchufe")
	_war("taller", "el_enchufe", "jubilado")
	var before: int = _alive("jubilado")
	manager.wars.advance(ZoneWars.MARCH_TIME, "el_enchufe")
	zone.zone_front._physics_process(0.01)
	assert_int(_alive("jubilado")).is_equal(before + ZoneWars.PARTY)
	_win_battle("mohocrata")
	assert_array(manager.wars.wars).is_empty()
	assert_int(_alive("jubilado")).is_equal(before)
	assert_dict(manager.wars.conquered).is_empty()
	assert_array(ConsistencyChecker.check(zone.live_world.sim)).is_empty()


## En la Lonja viven Jubilados y Grux: los Mohócratas llegan de fuera.
func test_a_race_that_did_not_live_there_takes_the_zone_and_stays() -> void:
	await _start("lonja")
	_war("asamblea", "lonja", "mohocrata")
	assert_object(zone.battles).is_null()
	manager.wars.advance(ZoneWars.MARCH_TIME, "lonja")
	zone.zone_front._physics_process(0.01)
	_win_battle("mohocrata")
	assert_str(manager.wars.conquered["lonja"]).is_equal("mohocrata")
	assert_int(_alive("mohocrata")).is_greater_equal(ZoneWars.RULERS["start"])
	assert_int(_alive("jubilado")).is_less_equal(ZoneWars.REMNANT["max"])
	assert_array(ConsistencyChecker.check(zone.live_world.sim)).is_empty()
	# Al volver, y al cargar la partida, siguen mandando ellos.
	_enter("asamblea")
	manager._advance_world(30.0)
	_enter("lonja")
	assert_int(_alive("mohocrata")).is_greater_equal(ZoneWars.RULERS["start"])
	manager.autosave()
	manager.current_zone.free()
	manager.current_zone = null
	await _start("lonja")
	assert_int(_alive("mohocrata")).is_greater_equal(ZoneWars.RULERS["start"])
	assert_int(_alive("jubilado")).is_less_equal(ZoneWars.REMNANT["max"])
	assert_str(manager.wars.conquered["lonja"]).is_equal("mohocrata")


func test_far_wars_change_zones_known_or_not() -> void:
	await _start("taller")
	var war: Dictionary = _war("taller", "el_enchufe", "jubilado")
	manager.wars.resolve(war, true)
	_enter("el_enchufe")
	assert_int(_alive("jubilado")).is_greater_equal(ZoneWars.RULERS["start"])
	assert_int(_alive("mohocrata")).is_equal(ZoneWars.REMNANT["start"])
	# Los vencidos se han refugiado con los suyos en alguna vecina.
	var grown: int = 0
	for id: String in manager.registry.graph.neighbours("el_enchufe"):
		grown += int(manager.records.has(id) and manager.records[id].people_rules.has("mohocrata"))
	assert_int(grown).is_equal(1)


func test_a_battle_left_halfway_is_resolved_and_leaves_no_strays() -> void:
	await _start("el_enchufe")
	_war("taller", "el_enchufe", "jubilado")
	manager.wars.advance(ZoneWars.MARCH_TIME, "el_enchufe")
	zone.zone_front._physics_process(0.01)
	_win_nothing()
	_enter("taller")
	manager.wars.advance(0.1, "taller")
	assert_array(manager.wars.wars).is_empty()
	_enter("el_enchufe")
	assert_array(zone.zone_front._invaders()).is_empty()


func _win_nothing() -> void:
	zone.battles.choose(zone.battles.species.size() + 1)


func test_loading_in_the_middle_of_the_battle_starts_it_again() -> void:
	await _start("el_enchufe")
	_war("taller", "el_enchufe", "jubilado")
	manager.wars.advance(ZoneWars.MARCH_TIME, "el_enchufe")
	zone.zone_front._physics_process(0.01)
	_win_nothing()
	manager.autosave()
	manager.current_zone.free()
	manager.current_zone = null
	await _start("el_enchufe")
	zone.zone_front._physics_process(0.01)
	assert_int(zone.zone_front._invaders().size()).is_equal(ZoneWars.PARTY)
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.OFFER)


func test_the_first_city_can_be_taken_too() -> void:
	await _start("despliegue_cero")
	_war("asamblea", "despliegue_cero", "mohocrata")
	manager.wars.advance(ZoneWars.MARCH_TIME, "despliegue_cero")
	zone.zone_front._physics_process(0.01)
	_win_battle("mohocrata")
	assert_int(_alive("jubilado")).is_less_equal(ZoneWars.REMNANT["max"])
	assert_array(ConsistencyChecker.check(zone.live_world.sim)).is_empty()
