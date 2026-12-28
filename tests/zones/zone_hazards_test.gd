extends GdUnitTestSuite
## Peligros de las zonas genéricas (ADR 0057): lluvia, minas, cámara, dron y rondas.

var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _mount(id: String) -> void:
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _remount(id: String) -> void:
	var data: Dictionary = JSON.parse_string(JSON.stringify(zone.snapshot()))
	remove_child(zone)
	Sandbox.pending_save = data
	await _mount(id)


func _flag(id: String) -> bool:
	return zone.investigation.has_flag(id)


func _ronda() -> Interactable:
	return zone.investigation.npc_nodes["ronda"]


func _meet() -> void:
	zone.player.global_position = _ronda().global_position + Vector2(100.0, 0.0)
	zone.zone_hazards._check_encounters()


func _answer(text: String) -> void:
	var options: Array = zone.investigation.available_options(zone.investigation.current_node)
	for index: int in range(options.size()):
		if (options[index]["text"] as String).contains(text):
			zone.investigation.choose(index)
			return
	fail("falta la respuesta «%s»" % text)


## Todas las zonas menos la primera ciudad, que monta los suyos en su escena.
func test_every_zone_mounts_its_hazards_in_walkable_places() -> void:
	var registry: Dictionary = DataFile.load_dictionary("res://data/world/zones.json")
	for id: String in registry["zones"]:
		if id == "despliegue_cero":
			continue
		await _mount(id)
		var hazards: ZoneHazards = zone.zone_hazards
		assert_object(hazards).override_failure_message(id).is_not_null()
		assert_int(hazards.spec.size()).override_failure_message(id).is_greater_equal(2)
		var from: Vector2 = zone.start_point()
		var spots: Array[Vector2] = []
		for mine: PetanqueMine in hazards.mines.values():
			spots.append(mine.global_position)
		for awning: Rect2 in hazards.awnings:
			spots.append(awning.get_center())
		for entry: Dictionary in hazards.encounters():
			spots.append_array(zone.definition.points(entry["route"]))
			spots.append(zone.definition.point(entry["away"]))
		for spot: Vector2 in spots:
			assert_bool(zone.nav.is_walkable(spot) and not zone.nav.find_path(from, spot).is_empty()) \
				.override_failure_message("%s: no se llega a %s" % [id, spot]).is_true()
		zone.free()


## Nada peligroso donde el jugador aparece, guarda o habla.
func test_nothing_waits_where_the_player_must_stand() -> void:
	var registry: Dictionary = DataFile.load_dictionary("res://data/world/zones.json")
	for id: String in registry["zones"]:
		if id == "despliegue_cero":
			continue
		await _mount(id)
		var stands: Array[Vector2] = [zone.start_point()]
		stands.append_array(zone.save_point_positions())
		for corridor: Dictionary in zone.definition.corridors():
			stands.append(zone.definition.entry_point_of(corridor))
		for section: String in ["npcs", "evidence", "objects"]:
			for entry: Dictionary in zone.case_data()[section]:
				if entry["id"] != "ronda":
					stands.append(Vector2(entry["pos"][0], entry["pos"][1]))
		for at: Vector2 in stands:
			for mine: PetanqueMine in zone.zone_hazards.mines.values():
				assert_float(mine.global_position.distance_to(at)) \
					.override_failure_message("%s: mina junto a %s" % [id, at]).is_greater(150.0)
			for entry: Dictionary in zone.zone_hazards.encounters():
				var route: Array[Vector2] = zone.definition.points(entry["route"])
				var close: Vector2 = Geometry2D.get_closest_point_to_segment(at, route[0], route[1])
				assert_float(close.distance_to(at)) \
					.override_failure_message("%s: ronda junto a %s" % [id, at]).is_greater(ZoneHazards.ENCOUNTER_RANGE)
		zone.free()


func test_rain_wears_metal_only_in_the_open() -> void:
	await _mount("valle")
	var rain: AcidRain = zone.zone_hazards.rain
	assert_object(rain).is_not_null()
	zone.player.global_position = zone.start_point()
	assert_bool(rain.is_sheltered()).is_false()
	zone.player.global_position = zone.zone_hazards.awnings[0].get_center()
	assert_bool(rain.is_sheltered()).is_true()
	zone.player.global_position = zone.indoor_rects()[0].get_center()
	assert_bool(rain.is_sheltered()).is_true()
	rain._set_raining(true)
	assert_bool(zone.zone_hazards.rain_label.visible).is_true()
	assert_bool(zone.zone_hazards.rain_view.emitting).is_true()
	rain._set_raining(false)
	assert_bool(zone.zone_hazards.rain_label.visible).is_false()


func test_an_exploded_mine_does_not_come_back() -> void:
	await _mount("paso")
	var count: int = zone.zone_hazards.mines.size()
	var mine: PetanqueMine = zone.zone_hazards.mines["mine_0"]
	mine.detonate(false)
	assert_bool(_flag("mine_0")).is_true()
	await _remount("paso")
	await get_tree().process_frame
	assert_int(zone.zone_hazards.mines.size()).is_equal(count - 1)
	assert_bool(zone.entities.has("mine_0")).is_false()
	assert_bool(zone.entities.has("mine_1")).is_true()


func test_a_converted_mine_does_not_come_back() -> void:
	await _mount("paso")
	zone._on_converted("mine_2")
	await _remount("paso")
	await get_tree().process_frame
	assert_bool(zone.zone_hazards.mines.has("mine_2")).is_false()
	assert_bool(zone.entities.has("mine_2")).is_false()


func test_alarms_call_the_wardens_and_nobody_else() -> void:
	await _mount("instalacion")
	assert_object(zone.security_camera).is_not_null()
	assert_object(zone.drone).is_not_null()
	# Algún habitante puede ir ya de camino a sus cosas.
	var walking: Array = zone.guards().filter(func(enemy: Guard) -> bool: return enemy.state == Guard.State.INVESTIGATE)
	zone.security_camera.alarm_raised.emit(zone.start_point())
	for enemy: Guard in zone.guards():
		var called: bool = enemy.state == Guard.State.INVESTIGATE and not walking.has(enemy)
		assert_bool(called).is_equal(zone.hostile_actors().has(enemy))


func test_nobody_answers_the_alarm_after_the_peace() -> void:
	await _mount("instalacion")
	zone.investigation.set_flag("paz")
	zone.drone.alarm_raised.emit(zone.start_point())
	for enemy: Guard in zone.hostile_actors():
		assert_int(enemy.state).is_not_equal(Guard.State.INVESTIGATE)


func test_silence_is_an_answer_and_ends_in_a_brawl() -> void:
	await _mount("valle")
	_meet()
	assert_str(zone.investigation.current_node).is_equal("ronda_alto")
	assert_float(zone.investigation.answer_time_left).is_between(5.0, 10.0)
	zone.investigation._tick_answer_limit(11.0)
	assert_str(zone.investigation.current_node).is_empty()
	assert_bool(_flag("ronda_bronca")).is_true()
	assert_bool(_flag("ronda_avisados")).is_true()
	_meet()
	assert_str(zone.investigation.current_node).is_empty()


func test_the_brawl_brings_at_most_two_neighbours() -> void:
	await _mount("valle")
	zone.player.global_position = zone.definition.home_area("grux").get_center()
	assert_int(zone.citizens_near("grux", zone.player.global_position, 900.0).size()).is_greater(2)
	zone.investigation.set_flag("ronda_bronca")
	var angry: int = 0
	for enemy: Guard in zone.guards():
		if enemy.is_alert():
			angry += 1
	assert_int(angry).is_equal(ZoneHazards.BRAWL_NEIGHBOURS)


func test_crouching_avoids_the_round() -> void:
	await _mount("valle")
	zone.player.set_crouching(true)
	_meet()
	assert_str(zone.investigation.current_node).is_empty()


func test_a_misled_round_walks_away_and_stays_there() -> void:
	await _mount("valle")
	_meet()
	_answer("esquina sin dueño")
	assert_bool(_flag("ronda_desviada")).is_true()
	var away: Vector2 = zone.definition.point("ronda_fuera")
	for _step: int in range(2000):
		zone.zone_hazards._walk(zone.zone_hazards.encounters()[0], 1.0 / 60.0)
		assert_bool(zone.nav.is_walkable(_ronda().position)).is_true()
		if _ronda().position.distance_to(away) <= ZoneHazards.ARRIVED:
			break
	assert_float(_ronda().position.distance_to(away)).is_less_equal(ZoneHazards.ARRIVED)
	await _remount("valle")
	assert_float(_ronda().position.distance_to(away)).is_less_equal(ZoneHazards.ARRIVED + 2.0)


func test_the_first_city_keeps_its_own_hazards() -> void:
	var city: DespliegueCeroZone = auto_free(
		load("res://scenes/despliegue_cero/despliegue_cero_zone.tscn").instantiate()
	)
	add_child(city)
	assert_object(city.zone_hazards).is_null()
	assert_int(city.mines.size()).is_equal(DespliegueCeroLayout.mines.size())
	assert_int(city.alarm_listeners().size()).is_equal(city.guards().size())
