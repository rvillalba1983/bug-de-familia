extends GdUnitTestSuite
## Cambios permanentes de las zonas (ADR 0060): inundaciones, pasos hundidos y calmas.

const HOME: String = "despliegue_cero"

var zone: ZoneBase


## Doble del gestor: solo sabe qué pasos cortó una vecina.
class FakeManager:
	extends Node
	var cut: Array[String] = []
	var wanderers: Wanderers = Wanderers.new()
	var pursuer: Pursuer = Pursuer.new()
	var deeds: Deeds = Deeds.new()
	var memory_leads: Array = []
	var oddities: Dictionary = {}
	var press: Press = Press.new()
	var wars: ZoneWars = ZoneWars.new()

	func is_passage_cut(_zone_id: String, other_id: String) -> bool:
		return cut.has(other_id)


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _ids() -> Array:
	return DataFile.load_dictionary("res://data/world/zones.json")["zones"]


func _mount(id: String) -> void:
	var scene: String = "res://scenes/zones/zone.tscn"
	if id == HOME:
		scene = "res://scenes/despliegue_cero/despliegue_cero_zone.tscn"
	zone = auto_free(load(scene).instantiate())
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


func _entry(kind: String) -> Dictionary:
	for entry: Dictionary in zone.zone_changes.spec:
		if entry["kind"] == kind:
			return entry
	return {}


## Final del caso y espera, sin depender del reloj.
func _finish(flag: String) -> void:
	zone.investigation.flags[flag] = true
	zone.zone_changes._physics_process(ZoneChanges.DELAY + 0.1)


## Sitios a los que hay que poder llegar siempre, y pasos que siguen abiertos.
func _unreachable() -> Array[String]:
	var result: Array[String] = []
	var from: Vector2 = zone.start_point()
	var spots: Dictionary = {}
	for index: int in range(zone.zone_definition().points("save_points").size()):
		spots["guardado %d" % index] = zone.zone_definition().points("save_points")[index]
	for corridor: Dictionary in zone.zone_definition().corridors():
		if not zone.zone_changes.cut_to.has(corridor["to"]):
			spots["paso a %s" % corridor["to"]] = zone.zone_definition().entry_point(corridor["to"])
	for id: String in zone.investigation.npc_nodes:
		spots["personaje %s" % id] = (zone.investigation.npc_nodes[id] as Node2D).global_position
	for name: String in spots:
		if from.distance_to(spots[name]) > 60.0 and zone.nav.find_path(from, spots[name]).is_empty():
			result.append(name)
	return result


func test_every_zone_changes_with_war_and_with_peace() -> void:
	for id: String in _ids():
		await _mount(id)
		var before: Array[String] = _unreachable()
		for flag: String in ["guerra", "paz"]:
			_finish(flag)
		assert_int(zone.zone_changes.applied_ids().size()).override_failure_message(id).is_equal(2)
		assert_array(_unreachable()).override_failure_message("%s: %s" % [id, _unreachable()]).is_equal(before)
		zone.free()


func test_changes_survive_saving_and_loading() -> void:
	for id: String in ["despliegue_cero", "canon", "gran_mercado"]:
		await _mount(id)
		for flag: String in ["guerra", "paz"]:
			_finish(flag)
		var pools: int = zone.zone_changes.pools.size()
		var cuts: Array[String] = zone.zone_changes.cut_to.duplicate()
		await _remount(id)
		assert_int(zone.zone_changes.applied_ids().size()).override_failure_message(id).is_equal(2)
		assert_int(zone.zone_changes.pools.size()).override_failure_message(id).is_equal(pools)
		assert_array(zone.zone_changes.cut_to).override_failure_message(id).is_equal(cuts)
		zone.free()


func test_a_truce_leaves_the_zone_as_it_was() -> void:
	await _mount("gran_mercado")
	_finish("tregua")
	assert_dict(zone.zone_changes.applied_ids()).is_empty()


func test_the_change_waits_until_nobody_is_talking() -> void:
	await _mount("gran_mercado")
	zone.investigation.current_node = "root"
	_finish("guerra")
	assert_dict(zone.zone_changes.applied_ids()).is_empty()
	zone.investigation.current_node = ""
	zone.zone_changes._physics_process(0.1)
	assert_int(zone.zone_changes.applied_ids().size()).is_equal(1)


func test_flood_slows_everyone_and_splashes_betray() -> void:
	await _mount("gran_mercado")
	_finish("guerra")
	var player: Player = zone.player
	var dry: float = player.current_speed()
	var enemy: Guard = zone.guards()[0]
	var pool: Rect2 = zone.zone_changes.pools[0]
	var noises: Array[Vector2] = []
	zone.noise_bus.noise_emitted.connect(func(at: Vector2, _radius: float) -> void: noises.append(at))
	player.global_position = pool.get_center()
	enemy.global_position = pool.get_center() + Vector2(60.0, 0.0)
	player.velocity = Vector2(100.0, 0.0)
	zone.zone_changes._tick_water(1.0)
	assert_float(player.current_speed()).is_equal_approx(dry * ZoneChanges.WATER_FACTOR, 0.01)
	assert_float(enemy.ground_factor).is_equal(ZoneChanges.WATER_FACTOR)
	assert_int(noises.size()).is_equal(1)
	player.is_crouching = true
	zone.zone_changes._tick_water(1.0)
	assert_int(noises.size()).is_equal(1)
	player.is_crouching = false
	# La esquina del rectángulo queda fuera de la elipse.
	player.global_position = pool.position + Vector2(5.0, 5.0)
	zone.zone_changes._tick_water(1.0)
	assert_float(player.current_speed()).is_equal_approx(dry, 0.01)


func test_a_passage_does_not_sink_under_anyone() -> void:
	await _mount("canon")
	var to_zone: String = _entry(ZoneChanges.CUT)["to"]
	var area: Rect2 = ZoneChanges.cut_rect(zone.zone_definition().corridor_to(to_zone))
	assert_bool(zone.nav.is_walkable(area.get_center())).is_true()
	zone.player.global_position = area.get_center()
	_finish("guerra")
	assert_array(zone.zone_changes.cut_to).is_empty()
	zone.player.global_position = zone.start_point()
	zone.zone_changes._physics_process(0.1)
	assert_array(zone.zone_changes.cut_to).contains_exactly([to_zone])
	assert_bool(zone.nav.is_walkable(area.get_center())).is_false()
	assert_str((zone._zone_signs[to_zone] as OldSign).note).is_equal(tr("ZONE_PASSAGE_CUT"))


func test_the_neighbour_sees_the_passage_cut_and_nobody_lands_in_the_hole() -> void:
	var manager: FakeManager = auto_free(FakeManager.new())
	manager.cut = ["canon"]
	await _mount("instalacion")
	zone.zone_manager = manager
	zone.zone_changes.apply_saved()
	assert_array(zone.zone_changes.cut_to).contains_exactly(["canon"])
	zone.after_enter("canon")
	assert_vector(zone.player.global_position).is_equal(zone.start_point())


func test_calm_removes_the_hazard_for_good() -> void:
	for id: String in ["camara", "paso", "sendero", "poligono", HOME]:
		await _mount(id)
		var part: String = _entry(ZoneChanges.CALM)["stops"][0]
		_finish("paz")
		await get_tree().process_frame
		for turn: int in range(2):
			assert_bool(_is_gone(part)).override_failure_message("%s: %s (%d)" % [id, part, turn]).is_true()
			if turn == 0:
				await _remount(id)
				await get_tree().process_frame
		zone.free()


func _is_gone(part: String) -> bool:
	match part:
		"rain":
			var rain: AcidRain = zone.get("rain") if zone.zone_hazards == null else zone.zone_hazards.rain
			return not rain.raining and not rain.is_physics_processing()
		"mines":
			return zone.zone_hazards.mines.is_empty()
		"camera":
			return not zone.entities.has(Sandbox.ID_CAMERA)
		_:
			return not zone.entities.has(Sandbox.ID_DRONE)
