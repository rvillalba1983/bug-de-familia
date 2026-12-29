extends GdUnitTestSuite
## Reglas que tienen que valer en las 24 zonas y no solo en la primera ciudad (ADR 0095).

const NOON: int = 1798372800
const HOUR: int = 3600

var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = NOON - NOON % 86400 + 12 * HOUR


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false
	Engine.time_scale = 1.0


func _mount(id: String) -> void:
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame


func _frames(count: int) -> void:
	for frame: int in range(count):
		await get_tree().physics_frame


## Dos vecinos quietos pegados al jugador, ya persiguiéndole, y la pelea en marcha.
func _brawl() -> Array[Guard]:
	var people: Array = zone.live_world.citizens.values()
	for person: Guard in people:
		person.set_physics_process(false)
		person.global_position = Vector2(100.0, 100.0)
	var pair: Array[Guard] = [people[0], people[1]]
	var feet: Vector2 = zone.start_point()
	zone.player.global_position = feet
	pair[0].global_position = feet + Vector2(50.0, 0.0)
	pair[1].global_position = feet + Vector2(0.0, 50.0)
	for person: Guard in pair:
		person.state = Guard.State.ALERT
	zone.fight._on_alert_started(pair[0])
	zone.panel.close()
	return pair


func test_the_fight_goes_on_with_the_next_one() -> void:
	await _mount("paso")
	var pair: Array[Guard] = _brawl()
	assert_int(zone.fight.phase).is_equal(FightDirector.Phase.FIGHTING)
	pair[0].take_damage(999.0)
	await _frames(90)
	assert_float(pair[1].health).is_less(Guard.MAX_HEALTH)


func test_moving_by_hand_does_not_leave_you_defenceless() -> void:
	await _mount("paso")
	_brawl()
	Input.action_press(&"move_left")
	await _frames(3)
	Input.action_release(&"move_left")
	var before: Vector2 = zone.player.global_position
	await _frames(90)
	assert_object(zone.combat.target).is_not_null()
	assert_vector(zone.player.global_position).is_equal_approx(before, Vector2(4.0, 4.0))


func test_nobody_innocent_is_chased_after_a_fight() -> void:
	await _mount("paso")
	var pair: Array[Guard] = _brawl()
	# Alguien de la otra raza que pasaba por allí: los de la suya sí se unirían.
	pair[1].state = Guard.State.PATROL
	pair[1].global_position = Vector2(100.0, 100.0)
	pair[1] = zone.guards_of("mohocrata" if pair[0].detector.faction == "jubilado" else "jubilado")[0]
	pair[1].global_position = zone.player.global_position + Vector2(0.0, 50.0)
	pair[0].take_damage(999.0)
	await _frames(30)
	assert_object(zone.combat.target).is_null()
	assert_float(pair[1].health).is_equal(Guard.MAX_HEALTH)


func test_neighbours_wake_up_as_peaceful_as_they_went_to_bed() -> void:
	await _mount("paso")
	var robots: Array[Guard] = zone.guards_of("jubilado")
	var peaceful: Array = robots.filter(func(who: Guard) -> bool: return who.passive)
	WorldCalendar.forced_local_unix += 11 * HOUR
	await _frames(12)
	assert_bool(robots.all(func(who: Guard) -> bool: return who.no_attack and who.passive)).is_true()
	assert_bool(zone.player.body.is_night).is_true()
	WorldCalendar.forced_local_unix += 10 * HOUR
	await _frames(12)
	assert_bool(robots.any(func(who: Guard) -> bool: return who.no_attack)).is_false()
	assert_array(robots.filter(func(who: Guard) -> bool: return who.passive)).is_equal(peaceful)


func test_converting_a_stunned_neighbour_takes_him_from_his_people() -> void:
	await _mount("paso")
	var id: String = zone.live_world.citizens.keys()[0]
	(zone.live_world.citizens[id] as Guard).stun(10.0)
	zone.conversion.converted.emit(id)
	assert_bool((zone.live_world.sim.npcs[id] as NpcState).alive).is_false()


func test_a_breaking_piece_hurts_in_any_zone() -> void:
	await _mount("paso")
	var near: Guard = zone.live_world.citizens.values()[0]
	near.global_position = zone.player.global_position + Vector2(60.0, 0.0)
	zone.player.body.piece_burst.emit({"burst_stun": 3.0})
	assert_int(near.state).is_equal(Guard.State.STUNNED)


func test_hacking_opens_the_nearest_case_door() -> void:
	await _mount("paso")
	var doors: Array[Rect2] = zone.closed_doors()
	var before: int = doors.size()
	zone.player.global_position = doors[0].get_center() + Vector2(0.0, 60.0)
	zone.actions.door_hacked.emit()
	assert_bool(zone.investigation.has_flag("sala_abierta")).is_true()
	assert_int(zone.closed_doors().size()).is_equal(before - 1)


func test_ais_give_route_and_treason_hints_in_every_zone() -> void:
	var registry: Dictionary = DataFile.load_dictionary("res://data/world/zones.json")
	for id: String in ["paso", "cumbre", "encrucijada"]:
		assert_bool(registry["zones"].has(id)).is_true()
		await _mount(id)
		var route: Dictionary = zone.ai.route_hint.call()
		assert_str(route["meta"]).is_not_empty()
		assert_str(str(zone.ai.treason_hint.call())).is_not_empty()
		zone.free()


func test_footprints_and_luck_survive_a_reload() -> void:
	await _mount("paso")
	zone.investigation.flags["huella"] = {"x": 1.0, "y": 2.0, "text": "hola"}
	zone.rng.randf()
	var data: Dictionary = JSON.parse_string(JSON.stringify(zone.snapshot()))
	zone.rng.randf()
	LevelSaveState.restore(zone, data)
	assert_str(str(zone.rng.state)).is_equal(data["rng_state"])
	zone.free()
	Sandbox.pending_save = data
	await _mount("paso")
	assert_str(zone.investigation.flags["huella"]["text"]).is_equal("hola")


func test_places_are_named_after_each_zone() -> void:
	var here: ZoneDefinition = ZoneDefinition.load_from("res://data/zones/desguace.json")
	var sim: WorldSim = WorldSim.new()
	sim.places = here.places()
	assert_str(sim.place_name(here.home_area("manada").get_center())).is_equal("el barrio de la Manada")
	assert_str(sim.place_name(here.home_area("jubilado").get_center())).is_equal("el barrio de los Jubilados")
	assert_str(sim.place_name(here.floor_rect().get_center())).is_not_equal("el bosque")
	var city: ZoneDefinition = ZoneDefinition.load_from("res://data/zones/despliegue_cero.json")
	assert_str(city.places()[1]["name"]).is_equal("el barrio norte")


## Diez objetos de la Colmena estaban dentro de un edificio y nadie podía cogerlos.
func test_nothing_to_use_is_shut_in_or_on_top_of_the_start() -> void:
	for id: String in ["colmena", "archivo", "cementerio", "atajo", "valle", "taller"]:
		await _mount(id)
		while not zone.closed_doors().is_empty():
			zone.zone_challenges.open_nearest_door(zone.start_point())
		for node: Node in zone.actors.get_children():
			var item: Interactable = node as Interactable
			if item == null:
				continue
			var path: PackedVector2Array = zone.nav.find_path(zone.start_point(), item.global_position)
			assert_int(path.size()).override_failure_message("%s: %s" % [id, item.item_id]).is_greater(1)
			var last: Vector2 = path[path.size() - 1]
			assert_float(last.distance_to(item.global_position)).override_failure_message(
				"%s: no se llega a %s" % [id, item.item_id]
			).is_less(Interactable.RANGE)
		zone.free()


func test_a_neighbour_goes_round_the_wall_in_its_way() -> void:
	await _mount("cementerio")
	var walker: Guard = zone.live_world.citizens.values()[0]
	# Un edificio de 1100 a 1500 en medio de su paseo.
	walker.global_position = Vector2(1040.0, 1300.0)
	walker.settle_at([Vector2(1560.0, 1300.0)] as Array[Vector2])
	walker.state = Guard.State.PATROL
	zone.player.global_position = Vector2(1040.0, 1000.0)
	zone.live_world.set_physics_process(false)
	zone.live_world.set_process(false)
	Engine.time_scale = 4.0
	for frame: int in range(700):
		await get_tree().physics_frame
		if walker.global_position.x > 1520.0:
			break
	assert_float(walker.global_position.x).is_greater(1520.0)


func test_a_lost_thing_never_falls_inside_a_wall() -> void:
	await _mount("cementerio")
	# El centro de un edificio de 400 de lado.
	var inside: Vector2 = Vector2(1300.0, 1300.0)
	assert_bool(zone.nav.is_walkable(inside)).is_false()
	assert_bool(zone.nav.is_walkable(zone.live_world._nearest_open(inside))).is_true()
