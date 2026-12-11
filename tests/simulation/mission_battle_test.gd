extends GdUnitTestSuite
## Fase G: las misiones de batalla lanzan una batalla de facciones y se cierran
## según su resultado; el botín no toca el inventario (ADR 0051).

var _bs: BattleSystem = null


func before_test() -> void:
	TestSupport.reset_session()


func after_test() -> void:
	if _bs != null:
		_bs.queue_free()
		_bs = null


func _sim(seed_value: int = 11) -> WorldSim:
	var sim: WorldSim = WorldSim.new()
	sim.spawn_areas = {"jubilado": Rect2(0, 0, 300, 300), "mohocrata": Rect2(0, 0, 300, 300)}
	sim.open_spots = [Vector2(100, 100), Vector2(200, 200)]
	sim.gates = {"jubilado": Vector2(5, 5), "mohocrata": Vector2(6, 6)}
	sim.start(seed_value, {})
	return sim


func _battles_for(sim: WorldSim) -> BattleSystem:
	_bs = BattleSystem.new()
	add_child(_bs)
	_bs.load_battles()
	sim.missions.battles = _bs
	return _bs


## Suceso bronca_fronteriza (jubilado contra mohocrata) con narrador jubilado.
func _battle_mission(sim: WorldSim) -> Dictionary:
	var teller: NpcState = sim.alive_of("jubilado")[0]
	var rival: NpcState = sim.alive_of("mohocrata")[0]
	var record: Dictionary = sim.events.report(sim, "bronca_fronteriza", teller.id, rival.id,
		Vector2(50, 50))
	assert_bool(int(record["id"]) >= 0).is_true()
	assert_array(sim.missions.open_missions()).is_not_empty()
	return sim.missions.open_missions().back()


func test_battle_event_spawns_battle_mission() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _battle_mission(sim)
	assert_str(mission["template"]).is_equal("batalla")
	assert_str(mission["stage"]).is_equal("sin_contar")
	assert_str(str(mission["battle_id"])).is_equal("batalla_frontera_norte")
	assert_str(str(mission["supported_faction"])).is_equal("jubilado")


func test_battle_mission_rejected_when_teller_not_in_battle() -> void:
	var sim: WorldSim = _sim()
	var outsider: NpcState = sim.spawn("plegado", Vector2(10, 10), "prueba")
	var rival: NpcState = sim.alive_of("jubilado")[0]
	sim.events.report(sim, "bronca_fronteriza", outsider.id, rival.id, Vector2(50, 50))
	assert_array(sim.missions.open_missions()).is_empty()


func test_told_mission_offers_fight_option() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _battle_mission(sim)
	var teller: NpcState = sim.npcs[mission["teller"]]
	assert_str(sim.missions.perform(sim, int(mission["id"]), "contar")).is_not_empty()
	var actions: Array = []
	for option: Array in sim.missions.options_for(teller):
		actions.append(str(option[2]))
	assert_array(actions).contains(["luchar"])


func test_fight_without_battle_system_does_not_start() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _battle_mission(sim)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	assert_str(sim.missions.perform(sim, int(mission["id"]), "luchar")).is_empty()
	assert_str(mission["stage"]).is_equal("contada")
	assert_str(mission["state"]).is_equal("abierta")


func test_fight_starts_battle_and_victory_pays_standing() -> void:
	var sim: WorldSim = _sim()
	var bs: BattleSystem = _battles_for(sim)
	var mission: Dictionary = _battle_mission(sim)
	assert_int(bs.battles.size()).is_greater(0)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	assert_str(sim.missions.perform(sim, int(mission["id"]), "luchar")).is_not_empty()
	assert_str(mission["stage"]).is_equal("en_batalla")
	assert_bool(bs.active_battles.has("batalla_frontera_norte")).is_true()
	var state: Dictionary = bs.active_battles["batalla_frontera_norte"]
	assert_int(state["participants_a"].size()).is_greater(0)
	assert_int(state["participants_b"].size()).is_greater(0)
	var text: String = sim.missions.on_battle_ended(sim, "batalla_frontera_norte",
		"faction_a", {})
	assert_str(text).is_not_empty()
	assert_str(mission["state"]).is_equal("cerrada")
	assert_str(mission["result"]).is_equal("victoria_batalla")
	assert_float(float(sim.player_standing.get("jubilado", 0.0))).is_equal(3.0)
	assert_array(sim.missions.open_missions()).is_empty()


func test_defeat_closes_without_standing() -> void:
	var sim: WorldSim = _sim()
	_battles_for(sim)
	var mission: Dictionary = _battle_mission(sim)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	sim.missions.perform(sim, int(mission["id"]), "luchar")
	sim.missions.on_battle_ended(sim, "batalla_frontera_norte", "faction_b", {})
	assert_str(mission["result"]).is_equal("derrota_batalla")
	assert_float(float(sim.player_standing.get("jubilado", 0.0))).is_equal(0.0)


func test_unrelated_battle_end_is_ignored() -> void:
	var sim: WorldSim = _sim()
	_battles_for(sim)
	var mission: Dictionary = _battle_mission(sim)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	sim.missions.perform(sim, int(mission["id"]), "luchar")
	assert_str(sim.missions.on_battle_ended(sim, "batalla_valle_esquinas",
		"faction_a", {})).is_empty()
	assert_str(mission["state"]).is_equal("abierta")
	assert_str(mission["stage"]).is_equal("en_batalla")


func test_battle_mission_survives_save_roundtrip() -> void:
	var sim: WorldSim = _sim()
	_battles_for(sim)
	var mission: Dictionary = _battle_mission(sim)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	sim.missions.perform(sim, int(mission["id"]), "luchar")
	var copy: WorldSim = WorldSim.new()
	copy.spawn_areas = sim.spawn_areas
	copy.open_spots = sim.open_spots
	copy.gates = sim.gates
	copy.start(0, JSON.parse_string(JSON.stringify(sim.to_dict())))
	var restored: Dictionary = copy.missions.open_missions().back()
	assert_str(restored["template"]).is_equal("batalla")
	assert_str(restored["stage"]).is_equal("en_batalla")
	assert_str(str(restored["battle_id"])).is_equal("batalla_frontera_norte")
	assert_str(str(restored["supported_faction"])).is_equal("jubilado")


func test_old_templates_unchanged() -> void:
	var sim: WorldSim = _sim()
	assert_dict(sim.missions.templates).contains_keys(
		["pertenencia", "aviso", "recado", "batalla"])
	assert_str(str(sim.missions.templates["batalla"]["battle_id"])).is_equal(
		"batalla_frontera_norte")


func test_scene_wires_battle_system_into_missions() -> void:
	TestSupport.reset_session()
	DespliegueCeroZone.forced_hour = 12
	var path: String = "res://scenes/despliegue_cero/despliegue_cero_zone.tscn"
	var runner: GdUnitSceneRunner = scene_runner(path)
	var zone: DespliegueCeroZone = runner.scene()
	await await_millis(100)
	var world: LiveWorld = zone.live_world
	assert_bool(world.battles != null).is_true()
	assert_bool(world.sim.missions.battles == world.battles).is_true()
	assert_int(world.battles.battles.size()).is_greater(0)
	DespliegueCeroZone.forced_hour = -1
