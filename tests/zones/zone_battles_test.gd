extends GdUnitTestSuite
## Batallas entre razas rivales fuera de la primera ciudad (ADR 0055).

const BATTLE_ZONES: Array[String] = [
	"camara", "camino", "despliegue_cero", "el_enchufe", "encrucijada",
	"gran_cruce", "paso", "taller", "valle",
]


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5


func after_test() -> void:
	Sandbox.pending_save = {}
	Sandbox.forced_seed = -1
	Engine.time_scale = 1.0
	get_tree().paused = false


func _mount(id: String) -> ZoneBase:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	var events: EventSystem = zone.live_world.sim.events
	events.timer = 1e9
	events.staged.clear()
	events.pending.clear()
	return zone


## Misión contada y batalla en marcha, por la conversación real.
func _fight_for(zone: ZoneBase, side: String) -> Dictionary:
	var sim: WorldSim = zone.live_world.sim
	sim.events.report(sim, "bronca_fronteriza", sim.alive_of(side)[0].id,
		sim.alive_of(SpeciesCatalog.rival(side))[0].id, Vector2(50, 50))
	var mission: Dictionary = sim.missions.open_missions().back()
	zone.live_world.dialogue.open(sim.npcs[mission["teller"]])
	zone.live_world._do_mission(int(mission["id"]), "contar")
	zone.live_world._do_mission(int(mission["id"]), "luchar")
	return mission


func _win(zone: ZoneBase, winner: String) -> void:
	for fighter: Guard in zone.battles.alive_in(SpeciesCatalog.rival(winner)):
		fighter.health = 1.0
		zone.battles._strike(fighter)
	zone.battles._run(0.1)


func _spares(zone: ZoneBase) -> int:
	var total: int = 0
	for slot: int in ModularBody.Slot.values():
		total += zone.player.body.spares(slot as ModularBody.Slot).size()
		total += int(zone.player.body.equipped(slot as ModularBody.Slot) != null)
	return total


func test_only_zones_with_rivals_have_battles() -> void:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at("res://data/zones"):
		var zone: ZoneDefinition = ZoneDefinition.load_from("res://data/zones/" + file)
		if not BattleDirector.rival_pair(zone.active_species()).is_empty():
			found.append(zone.id)
	assert_array(found).contains_exactly_in_any_order(BATTLE_ZONES)


func test_battle_texts_exist_for_every_species() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BattleDirector.DATA_PATH))
	for side: String in ["jubilado", "mohocrata", "plegado", "grux", "eco", "manada"]:
		assert_str(str(data["names"].get(side, ""))).is_not_empty()
		assert_str(str(data["witness"].get(side, ""))).is_not_empty()
		assert_array(data["orders"].get(side, [])).is_not_empty()


func test_zone_without_rivals_has_no_battles() -> void:
	var zone: ZoneBase = await _mount("lonja")
	assert_object(zone.battles).is_null()


func _check_won_mission(place: String, side: String) -> void:
	var zone: ZoneBase = await _mount(place)
	var before: int = _spares(zone)
	var mission: Dictionary = _fight_for(zone, side)
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.RUNNING)
	assert_str(zone.battles.joined).is_equal(side)
	_win(zone, side)
	assert_str(mission["result"]).is_equal("victoria_batalla")
	assert_int(_spares(zone)).is_equal(before + 1)
	assert_str(zone.hud.notice_label.text).contains("Te llevas")


func test_plegado_and_grux_mission_battle_gives_a_piece() -> void:
	await _check_won_mission("camino", "plegado")


func test_eco_and_manada_mission_battle_gives_a_piece() -> void:
	await _check_won_mission("camara", "eco")


func test_losing_gives_no_piece() -> void:
	var zone: ZoneBase = await _mount("camino")
	var before: int = _spares(zone)
	var mission: Dictionary = _fight_for(zone, "grux")
	_win(zone, "plegado")
	assert_str(mission["result"]).is_equal("derrota_batalla")
	assert_int(_spares(zone)).is_equal(before)


func test_full_body_gets_no_piece_and_no_error() -> void:
	var zone: ZoneBase = await _mount("camino")
	while zone.reward_battle_piece("grux") != null:
		pass
	var before: int = _spares(zone)
	assert_object(zone.reward_battle_piece("grux")).is_null()
	assert_int(_spares(zone)).is_equal(before)


func test_a_battle_does_not_empty_a_small_zone() -> void:
	var zone: ZoneBase = await _mount("encrucijada")
	assert_bool(zone.battles.begin()).is_true()
	for side: String in zone.battles.species:
		var alive: int = zone.live_world.sim.alive_of(side).size()
		assert_int((zone.battles.sides[side] as Array).size()).is_less(alive)


func test_interrupted_battle_can_be_retried_after_reload() -> void:
	var zone: ZoneBase = await _mount("camino")
	var mission: Dictionary = _fight_for(zone, "grux")
	assert_str(mission["stage"]).is_equal("en_batalla")
	var id: int = int(mission["id"])
	Sandbox.pending_save = zone.snapshot()
	Sandbox.session_started = true
	zone.queue_free()
	await get_tree().process_frame
	zone = await _mount("camino")
	var again: Dictionary = zone.live_world.sim.missions._by_id(id)
	assert_str(again["state"]).is_equal("abierta")
	assert_str(again["stage"]).is_equal("contada")
	zone.live_world.dialogue.open(zone.live_world.sim.npcs[again["teller"]])
	zone.live_world._do_mission(id, "luchar")
	assert_str(again["stage"]).is_equal("en_batalla")
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.RUNNING)
