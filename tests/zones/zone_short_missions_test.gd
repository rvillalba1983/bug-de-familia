extends GdUnitTestSuite
## Misiones cortas (ADR 0111). Cada una se resuelve de verdad: se busca qué pone cada marca, se
## cumplen sus condiciones y se usa el objeto o se habla con quien toca.

const NOON: int = 1798372800
const MIDNIGHT: int = NOON + 12 * 3600

var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = NOON


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _mount(id: String) -> void:
	if is_instance_valid(zone) and zone.is_inside_tree():
		zone.queue_free()
		await get_tree().process_frame
		SaveSystem.delete_all()
		WorldCalendar.forced_local_unix = NOON
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _data() -> Dictionary:
	return zone.zone_challenges.case_data


func _missions() -> Array:
	return (_data()["enclosures"] as Array).map(func(room: Dictionary) -> String: return room["id"])


func _doors_of(mission: String) -> Array:
	return (_data()["doors"] as Array).filter(func(door: Dictionary) -> bool: return door["id"].begins_with(mission + "_"))


func _meet(conditions: Array) -> void:
	for condition: String in conditions:
		match condition:
			"night":
				WorldCalendar.forced_local_unix = MIDNIGHT
			"crouch":
				zone.player.set_crouching(true)
			"still":
				zone.short_missions._still = 99.0
			"spare":
				zone.reward_battle_piece("jubilado")
			_:
				zone.reward_battle_piece(condition.trim_prefix("piece:"))
				for slot: int in ModularBody.Slot.values():
					var last: int = zone.player.body.spares(slot as ModularBody.Slot).size() - 1
					if last >= 0:
						zone.player.body.swap(slot as ModularBody.Slot, last)


## Camino de respuestas desde el saludo de un personaje hasta la que pone la marca.
func _way_to(npc: Dictionary, flag: String) -> Array:
	var queue: Array = [[npc["dialogue"], []]]
	var seen: Dictionary = {}
	while not queue.is_empty():
		var step: Array = queue.pop_front()
		if seen.has(step[0]):
			continue
		seen[step[0]] = true
		for option: Dictionary in _data()["dialogue"][step[0]]["options"]:
			if (option["sets"] as Array).has(flag):
				return step[1] + [option]
			if not str(option["next"]).is_empty():
				queue.append([option["next"], step[1] + [option]])
	return []


func _achieve(flag: String) -> void:
	if zone.investigation.has_flag(flag):
		return
	for entry: Dictionary in _data()["evidence"]:
		if entry["id"] == flag:
			zone.investigation.examine(flag)
			return
	for entry: Dictionary in _data()["objects"]:
		if (entry["sets"] as Array).has(flag):
			_use(entry)
			return
	for npc: Dictionary in _data()["npcs"]:
		var way: Array = _way_to(npc, flag)
		if not way.is_empty():
			_choose(npc, way)
			return
	fail("nadie pone la marca %s" % flag)


func _use(entry: Dictionary) -> void:
	for need: String in entry["requires"]:
		_achieve(need)
	var item: Interactable = zone.zone_challenges.objects[entry["id"]]
	var before: int = zone.player.body.spare_count()
	if entry.has("when") and not entry["when"].has("spare"):
		item.activate()
		assert_bool(zone.investigation.has_flag(entry["sets"][0])).override_failure_message("%s sin cumplir %s" % [entry["id"], entry["when"]]).is_false()
	_meet(entry.get("when", []))
	if entry.get("cost_piece", false) and before == 0:
		_meet(["spare"])
	before = zone.player.body.spare_count()
	item.activate()
	zone.player.set_crouching(false)
	assert_bool(zone.investigation.has_flag(entry["sets"][0])).override_failure_message(entry["id"]).is_true()
	assert_int(zone.player.body.spare_count()).is_equal(before - int(entry.get("cost_piece", false)))


func _choose(npc: Dictionary, way: Array) -> void:
	for option: Dictionary in way:
		for need: String in option["requires"]:
			_achieve(need)
		_meet(option.get("when", []))
	(zone.investigation.npc_nodes[npc["id"]] as Interactable).activate()
	for option: Dictionary in way:
		var offered: Array = zone.investigation.available_options(zone.investigation.current_node)
		var texts: Array = offered.map(func(one: Dictionary) -> String: return one["text"])
		assert_array(texts).override_failure_message("%s no ofrece «%s»" % [npc["id"], option["text"]]).contains([option["text"]])
		zone.investigation.choose(texts.find(option["text"]))
	if not zone.investigation.current_node.is_empty():
		zone.investigation._close()


## Todo lo que pone una marca, para probar cada truco por separado.
func _setters(flag: String) -> Array:
	var result: Array = []
	for entry: Dictionary in _data()["objects"]:
		if (entry["sets"] as Array).has(flag):
			result.append(entry["id"])
	for npc: Dictionary in _data()["npcs"]:
		if not _way_to(npc, flag).is_empty():
			result.append(npc["id"])
	return result


func _inside(mission: String) -> Array:
	for room: Dictionary in _data()["enclosures"]:
		if room["id"] == mission:
			return room["inside"]
	return []


func _can_enter(mission: String) -> bool:
	for part: Array in _inside(mission):
		var middle: Vector2 = Vector2(part[0] + part[2] * 0.5, part[1] + part[3] * 0.5)
		if zone.nav.is_walkable(middle) and not zone.nav.find_path(zone.start_point(), middle).is_empty():
			return true
	return false


func _endings(mission: String) -> Array:
	var result: Array = []
	for node: Dictionary in (_data()["dialogue"] as Dictionary).values():
		for option: Dictionary in node["options"]:
			if option.has("ending") and (option["sets"] as Array).has(mission + "_hecha"):
				result.append({"option": option, "speaker": node["speaker"]})
	return result


@warning_ignore("unused_parameter")
func test_every_trick_opens_its_room(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"], ["cumbre"], ["camino"], ["valle"], ["canon"],
	["cementerio"], ["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"], ["el_enchufe"],
]) -> void:
	await _mount(id)
	assert_array(zone.investigation.validate()).is_empty()
	assert_int(_missions().size()).is_equal(2)
	for mission: String in _missions():
		assert_int(_doors_of(mission).size()).is_greater(0)
		assert_bool(_can_enter(mission)).override_failure_message("%s se abre solo" % mission).is_false()
	for mission: String in _missions():
		for door: Dictionary in _doors_of(mission):
			for setter: String in _setters(door["flag"]):
				await _mount(id)
				var npc: Array = (_data()["npcs"] as Array).filter(func(one: Dictionary) -> bool: return one["id"] == setter)
				if npc.is_empty():
					_use((_data()["objects"] as Array).filter(func(one: Dictionary) -> bool: return one["id"] == setter)[0])
				else:
					_choose(npc[0], _way_to(npc[0], door["flag"]))
				var gate: Array = door["rect"]
				assert_bool(zone.nav.is_walkable(Vector2(gate[0] + gate[2] * 0.5, gate[1] + gate[3] * 0.5))).override_failure_message("%s con %s" % [door["id"], setter]).is_true()
				assert_bool(_can_enter(mission)).override_failure_message("%s con %s" % [mission, setter]).is_true()


@warning_ignore("unused_parameter")
func test_both_endings(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"], ["cumbre"], ["camino"], ["valle"], ["canon"],
	["cementerio"], ["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"], ["el_enchufe"],
]) -> void:
	for which: int in range(2):
		await _mount(id)
		for mission: String in _missions():
			var endings: Array = _endings(mission)
			assert_int(endings.size()).is_equal(2)
			var ending: Dictionary = endings[which]["option"]
			var own: String = ""
			for flag: String in ending["sets"]:
				if flag.contains("_fin"):
					own = flag
			_achieve(mission + "_oido")
			zone.zone_challenges.apply_flags()
			assert_bool(zone.investigation.has_known(mission)).override_failure_message(mission).is_true()
			var before: Dictionary = zone.live_world.sim.player_standing.duplicate()
			_achieve(own)
			for race: String in ending["ending"]["standing"]:
				var moved: float = float(zone.live_world.sim.player_standing[race]) - float(before.get(race, 0.0))
				assert_float(signf(moved)).override_failure_message("%s %s" % [mission, race]).is_equal(signf(float(ending["ending"]["standing"][race])))
			zone.zone_challenges._physics_process(0.0)
			assert_bool(zone.zone_challenges.is_done(mission)).override_failure_message(mission).is_true()
			for other: Dictionary in _endings(mission):
				assert_bool(zone.investigation.meets(other["option"])).override_failure_message("%s se decide dos veces" % mission).is_false()


func test_walls_and_doors_wear_the_skin_of_their_mission() -> void:
	await _mount("colmena")
	assert_int(zone.wall_rects().size()).is_equal(zone.wall_skins().size())
	var dressed: int = 0
	for wall: Wall in zone.walls:
		dressed += int(wall.model != null)
	assert_int(dressed).is_equal(zone.wall_rects().size() + _data()["doors"].size())


func test_result_survives_reload() -> void:
	await _mount("cementerio")
	_achieve("m_vivo_D")
	_achieve("m_vivo_fin0")
	zone.zone_challenges._physics_process(0.0)
	var saved: Dictionary = zone.snapshot()
	zone.queue_free()
	await get_tree().process_frame
	Sandbox.pending_save = saved
	Sandbox.session_started = true
	await _mount("cementerio")
	assert_bool(zone.zone_challenges.is_done("m_vivo")).is_true()
	assert_bool(_can_enter("m_vivo")).is_true()
