extends GdUnitTestSuite
## Reparto distinto en cada partida (ADR 0063).

const SEEDS: int = 40

var manager: ZoneManager


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	Sandbox.forced_seed = -1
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
	manager.set_process(false)


func _case_of(zone: ZoneDefinition) -> Dictionary:
	return DataFile.load_dictionary(str(zone.data["case"]))


## Los de `spots`, los de cada reparto aparte y los de las cosas que van juntas.
func _all_spots(spec: Dictionary) -> Array:
	var spots: Array = spec["spots"].duplicate()
	for part: Dictionary in spec.get("sets", []):
		spots.append_array(part["spots"])
	for options: Array in spec.get("bundles", []):
		for option: Dictionary in options:
			for group: String in option:
				spots.append_array((option[group] as Dictionary).values())
	return spots


func test_same_seed_same_layout_and_other_seed_another_one() -> void:
	for id: String in ZoneRegistry.load_default().ids():
		var zone: ZoneDefinition = ZoneRegistry.load_default().zone(id)
		var case_data: Dictionary = {} if not zone.data.has("case") else _case_of(zone)
		var first: Dictionary = ZoneVariation.generate(zone, case_data, 11)
		assert_dict(ZoneVariation.generate(zone, case_data, 11)).is_equal(first)
		assert_dict(ZoneVariation.generate(zone, case_data, 12)).override_failure_message(id).is_not_equal(first)


func test_nothing_shares_a_spot() -> void:
	for id: String in ZoneRegistry.load_default().ids():
		var zone: ZoneDefinition = ZoneRegistry.load_default().zone(id)
		for seed_value: int in range(SEEDS):
			var layout: Dictionary = ZoneVariation.generate(zone, {}, seed_value)
			var used: Array = []
			for group: String in ["npcs", "evidence", "points", "routes"]:
				for at: Array in (layout[group] as Dictionary).values():
					assert_bool(used.has(at)).is_false()
					used.append(at)


func test_the_secret_changes_hands_in_about_half_of_the_games() -> void:
	var zone: ZoneDefinition = ZoneRegistry.load_default().zone("lonja")
	var swapped: int = 0
	for seed_value: int in range(200):
		swapped += int(ZoneVariation.generate(zone, _case_of(zone), seed_value)["swap_secret"])
	assert_int(swapped).is_between(70, 130)


## Todos los puntos posibles valen, así que vale cualquier reparto.
func test_every_spot_is_reachable_and_far_from_danger() -> void:
	for id: String in ZoneRegistry.load_default().ids():
		Sandbox.forced_seed = 3
		var scene: String = "res://scenes/zones/zone.tscn"
		if id == "despliegue_cero":
			scene = ZoneManager.DESPLEGUE_CERO_SCENE
		var zone: ZoneBase = load(scene).instantiate()
		zone.set_definition(ZoneRegistry.load_default().zone(id))
		zone.world_mode = true
		add_child(zone)
		var spec: Dictionary = ZoneRegistry.load_default().zone(id).data["variation"]
		var spots: Array = _all_spots(spec)
		var mines: Array = spec.get("mine_spots", [])
		for at: Array in spots + mines:
			var point: Vector2 = Vector2(at[0], at[1])
			var path: PackedVector2Array = zone.nav.find_path(zone.start_point(), point)
			assert_bool(path.is_empty()).override_failure_message("%s: no se llega a %s" % [id, at]).is_false()
		for mine: Array in mines:
			assert_float(Vector2(mine[0], mine[1]).distance_to(zone.start_point())).is_greater(200.0)
			for at: Array in spots:
				var room: float = 100.0 if id == "despliegue_cero" else 150.0
				assert_float(Vector2(mine[0], mine[1]).distance_to(Vector2(at[0], at[1]))).override_failure_message(
					"%s: %s junto a la mina %s" % [id, at, mine]).is_greater(room)
		# Los progenitores también caben enteros en cualquier punto.
		for key: String in spec.get("routes", []):
			for at: Array in spec["spots"]:
				for point: Array in ZoneVariation._moved_route(zone.definition.points(key), at):
					assert_bool(zone.nav.is_walkable(Vector2(point[0], point[1]))).override_failure_message(
						"%s: %s no cabe en %s" % [id, key, at]).is_true()
		zone.free()
	get_tree().paused = false


func test_the_mounted_zone_follows_its_layout_and_keeps_it() -> void:
	Sandbox.forced_seed = 21
	await _start("desguace")
	var layout: Dictionary = manager.records["desguace"].layout
	var zone: ZoneBase = manager.current_zone
	for id: String in layout["npcs"]:
		var at: Array = layout["npcs"][id]
		assert_vector((zone.investigation.npc_nodes[id] as Node2D).position).is_equal(Vector2(at[0], at[1]))
	var crate: Array = layout["points"]["caja_1"]
	assert_vector((zone.items["caja_1"] as Node2D).position).is_equal(Vector2(crate[0], crate[1]))
	assert_int(zone.zone_hazards.mines.size()).is_equal(6)
	var mine: Array = layout["mines"][0]
	assert_vector((zone.zone_hazards.mines["mine_0"] as Node2D).position).is_equal(Vector2(mine[0], mine[1]))
	# Al volver, y al cargar la partida, todo sigue donde estaba.
	manager.enter("taller")
	manager.enter("desguace")
	assert_dict(manager.records["desguace"].layout).is_equal(layout)
	get_tree().paused = false
	manager.current_zone.free()
	manager.current_zone = null
	await _start("desguace")
	var saved: Dictionary = manager.records["desguace"].layout
	assert_str(JSON.stringify(saved, "", true)).is_equal(JSON.stringify(JSON.parse_string(JSON.stringify(layout)), "", true))


## ADR 0113: en la primera ciudad se mueven los testigos, las pruebas, las cosas sueltas y las minas.
func test_the_first_city_changes_a_lot_between_games() -> void:
	var zone: ZoneDefinition = ZoneRegistry.load_default().zone("despliegue_cero")
	var seen: Dictionary = {}
	for seed_value: int in range(60):
		var layout: Dictionary = ZoneVariation.generate(zone, {}, seed_value)
		var used: Array[Vector2] = []
		for group: String in ZoneVariation.GROUPS:
			for id: String in layout[group]:
				var at: Vector2 = Vector2(layout[group][id][0], layout[group][id][1])
				seen.get_or_add(id, {})[at] = true
				for other: Vector2 in used:
					assert_float(at.distance_to(other)).override_failure_message(
						"partida %d: %s encima de otra cosa en %s" % [seed_value, id, at]).is_greater(60.0)
				used.append(at)
		assert_int((layout["mines"] as Array).size()).is_equal(DespliegueCeroLayout.mines.size())
	assert_int(seen.size()).is_greater_equal(16)
	for id: String in seen:
		assert_int((seen[id] as Dictionary).size()).override_failure_message(id).is_greater(2)


func test_the_first_city_is_built_with_its_layout() -> void:
	Sandbox.forced_seed = 21
	await _start("despliegue_cero")
	var layout: Dictionary = manager.records["despliegue_cero"].layout
	var city: DespliegueCeroZone = manager.current_zone as DespliegueCeroZone
	var placed: Dictionary = {"crate_north": "crate_1", "mine_pickup": "mina_suelta", "pickup_arm": "pickup_arm_1"}
	for key: String in placed:
		var at: Array = layout["points"][key]
		assert_vector((city.items[placed[key]] as Node2D).position).is_equal(Vector2(at[0], at[1]))
	for index: int in range(city.mines.size()):
		var at: Array = layout["mines"][index]
		assert_vector((city.mines["mine_%d" % index] as Node2D).position).is_equal(Vector2(at[0], at[1]))
	for id: String in ["paca", "seta"]:
		var at: Array = layout["npcs"][id]
		assert_vector((city.investigation.npc_nodes[id] as Node2D).position).is_equal(Vector2(at[0], at[1]))


func test_games_from_before_are_not_reshuffled() -> void:
	var zone: ZoneDefinition = ZoneRegistry.load_default().zone("despliegue_cero")
	var old: Dictionary = LevelSaveState.fresh(zone.start(), 5, Sandbox.default_body())
	old.erase("layout_seed")
	SaveSystem.write(old)
	await _start("despliegue_cero")
	assert_int(manager.layout_seed).is_equal(0)
	assert_dict(manager.records["despliegue_cero"].layout).is_empty()


func test_a_new_game_from_the_menu_gets_its_own_layout() -> void:
	var zone: ZoneDefinition = ZoneRegistry.load_default().zone("despliegue_cero")
	SaveSystem.write(LevelSaveState.fresh(zone.start(), 5, Sandbox.default_body()))
	await _start("despliegue_cero")
	assert_int(manager.layout_seed).is_not_equal(0)
	var layout: Dictionary = manager.records["despliegue_cero"].layout
	var at: Array = layout["evidence"]["e_acta"]
	var found: bool = false
	for item: Node in manager.current_zone.actors.get_children():
		if item is Interactable and (item as Interactable).item_id == "e_acta":
			found = (item as Node2D).position == Vector2(at[0], at[1])
	assert_bool(found).is_true()
	# La definición original no se toca.
	assert_dict(zone.data["geometry"]).is_equal(DespliegueCeroLayout.zone.data["geometry"])


## Una partida guardada con el plano viejo de una zona se abre sin nadie dentro de un edificio (ADR 0106).
func test_a_game_saved_with_the_old_plan_moves_to_the_new_one() -> void:
	Sandbox.forced_seed = 21
	await _start("canon")
	var fresh: Dictionary = manager.records["canon"].layout.duplicate(true)
	assert_bool(manager.autosave()).is_true()
	var data: Dictionary = SaveSystem.read()["data"]
	var record: Dictionary = data["world_zones"]["records"]["canon"]
	record["layout"].erase("plan")
	record["layout"]["npcs"]["resonio"] = [3000, 1000]
	var inside: Vector2 = Vector2(3000.0, 1000.0)
	for npc: Dictionary in record["world"]["npcs"]:
		npc["x"] = inside.x
		npc["y"] = inside.y
	record["level_state"]["player"] = {"x": inside.x, "y": inside.y}
	manager.current_zone.free()
	manager.current_zone = null
	SaveSystem.write(data)
	await _start("canon")
	var zone: ZoneBase = manager.current_zone
	assert_dict(manager.records["canon"].layout).is_equal(fresh)
	assert_bool(zone.nav.is_walkable(zone.player.global_position)).is_true()
	assert_int(zone.live_world.citizens.size()).is_greater(20)
	for person: Guard in zone.live_world.citizens.values():
		assert_bool(zone.nav.is_walkable(person.global_position)).is_true()
