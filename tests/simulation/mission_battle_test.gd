extends GdUnitTestSuite
## Las misiones de batalla lanzan la batalla visible de la zona y se cierran según su
## resultado (ADR 0051 y 0052).

const PATH: String = "res://scenes/despliegue_cero/despliegue_cero_zone.tscn"

var _launched: Array = []
var _can_launch: bool = true


func before_test() -> void:
	TestSupport.reset_session()
	_launched = []
	_can_launch = true


func after_test() -> void:
	DespliegueCeroZone.forced_hour = -1
	Engine.time_scale = 1.0
	get_tree().paused = false


func _launch(mission_id: int, side: String) -> bool:
	if _can_launch:
		_launched.append([mission_id, side])
	return _can_launch


func _sim(seed_value: int = 11) -> WorldSim:
	var sim: WorldSim = WorldSim.new()
	sim.spawn_areas = {"jubilado": Rect2(0, 0, 300, 300), "mohocrata": Rect2(0, 0, 300, 300)}
	sim.open_spots = [Vector2(100, 100), Vector2(200, 200)]
	sim.gates = {"jubilado": Vector2(5, 5), "mohocrata": Vector2(6, 6)}
	sim.start(seed_value, {})
	sim.missions.battle_launcher = _launch
	return sim


## Misión ya contada y con la batalla en marcha.
func _fighting(sim: WorldSim) -> Dictionary:
	var mission: Dictionary = _battle_mission(sim)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	sim.missions.perform(sim, int(mission["id"]), "luchar")
	assert_str(mission["stage"]).is_equal("en_batalla")
	return mission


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


func test_without_battles_in_the_zone_no_mission_is_born() -> void:
	var sim: WorldSim = _sim()
	sim.missions.battle_launcher = Callable()
	sim.events.report(sim, "bronca_fronteriza", sim.alive_of("jubilado")[0].id,
		sim.alive_of("mohocrata")[0].id, Vector2(50, 50))
	assert_array(sim.missions.open_missions()).is_empty()


func test_fight_that_cannot_start_can_be_retried() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _battle_mission(sim)
	sim.missions.perform(sim, int(mission["id"]), "contar")
	_can_launch = false
	assert_str(sim.missions.perform(sim, int(mission["id"]), "luchar")).is_not_empty()
	assert_str(mission["stage"]).is_equal("contada")
	assert_str(mission["state"]).is_equal("abierta")
	_can_launch = true
	sim.missions.perform(sim, int(mission["id"]), "luchar")
	assert_str(mission["stage"]).is_equal("en_batalla")


func test_victory_pays_standing() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _fighting(sim)
	assert_array(_launched).is_equal([[int(mission["id"]), "jubilado"]])
	assert_str(sim.missions.on_battle_ended(sim, int(mission["id"]), "jubilado")).is_not_empty()
	assert_str(mission["state"]).is_equal("cerrada")
	assert_str(mission["result"]).is_equal("victoria_batalla")
	assert_float(float(sim.player_standing.get("jubilado", 0.0))).is_equal(3.0)


func test_defeat_and_draw_close_without_standing() -> void:
	for ending: Array in [["mohocrata", "derrota_batalla"], ["", "tablas_batalla"]]:
		var sim: WorldSim = _sim()
		var mission: Dictionary = _fighting(sim)
		assert_str(sim.missions.on_battle_ended(sim, int(mission["id"]), ending[0])).is_not_empty()
		assert_str(mission["result"]).is_equal(ending[1])
		assert_float(float(sim.player_standing.get("jubilado", 0.0))).is_equal(0.0)


func test_teller_fallen_in_battle_does_not_cancel_the_mission() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _fighting(sim)
	sim.kill(mission["teller"])
	sim.missions.step(sim)
	assert_str(mission["state"]).is_equal("abierta")
	assert_array(ConsistencyChecker.check(sim)).is_empty()
	sim.missions.on_battle_ended(sim, int(mission["id"]), "jubilado")
	assert_str(mission["result"]).is_equal("victoria_batalla")


func test_expired_battle_with_fallen_teller_closes_quietly() -> void:
	var sim: WorldSim = _sim()
	var mission: Dictionary = _fighting(sim)
	sim.kill(mission["teller"])
	mission["deadline"] = sim.elapsed
	sim.missions.step(sim)
	assert_str(mission["result"]).is_equal("ignorada")
	assert_str(sim.missions.on_battle_ended(sim, int(mission["id"]), "jubilado")).is_empty()


func test_battle_mission_survives_save_roundtrip() -> void:
	var sim: WorldSim = _sim()
	_fighting(sim)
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


func _zone() -> DespliegueCeroZone:
	DespliegueCeroZone.forced_hour = 12
	var zone: DespliegueCeroZone = scene_runner(PATH).scene()
	zone.set_enemies_active(false)
	for _attempt: int in range(10):
		if zone.live_world != null and zone.live_world.started:
			break
		await get_tree().physics_frame
	var events: EventSystem = zone.live_world.sim.events
	events.timer = 1e9
	events.staged.clear()
	events.pending.clear()
	return zone


## Recorrido completo por la conversación real: contar, luchar, pelea en el mapa y cierre.
func _play_mission(side: String, winner: String) -> Dictionary:
	var zone: DespliegueCeroZone = await _zone()
	var world: LiveWorld = zone.live_world
	var sim: WorldSim = world.sim
	var rival: String = SpeciesCatalog.rival(side)
	sim.events.report(sim, "bronca_fronteriza", sim.alive_of(side)[0].id,
		sim.alive_of(rival)[0].id, Vector2(50, 50))
	var mission: Dictionary = sim.missions.open_missions().back()
	var id: int = int(mission["id"])
	world.dialogue.open(sim.npcs[mission["teller"]])
	world._do_mission(id, "contar")
	assert_bool(world.dialogue.is_open()).is_true()
	world._do_mission(id, "luchar")
	assert_bool(world.dialogue.is_open()).is_false()
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.RUNNING)
	assert_str(zone.battles.joined).is_equal(side)
	assert_int(zone.battles.alive_in(rival).size()).is_greater_equal(BattleDirector.MIN_PER_SIDE)
	assert_str(mission["stage"]).is_equal("en_batalla")
	for fighter: Guard in zone.battles.alive_in(SpeciesCatalog.rival(winner)):
		fighter.health = 1.0
		zone.battles._strike(fighter)
	zone.battles._run(0.1)
	return mission


func test_scene_mission_battle_is_won_with_mohocratas() -> void:
	var mission: Dictionary = await _play_mission("mohocrata", "mohocrata")
	assert_str(mission["result"]).is_equal("victoria_batalla")


func test_scene_mission_battle_is_lost_with_jubilados() -> void:
	var mission: Dictionary = await _play_mission("jubilado", "mohocrata")
	assert_str(mission["result"]).is_equal("derrota_batalla")


func test_scene_other_battles_do_not_close_missions() -> void:
	var zone: DespliegueCeroZone = await _zone()
	var sim: WorldSim = zone.live_world.sim
	sim.events.report(sim, "bronca_fronteriza", sim.alive_of("jubilado")[0].id,
		sim.alive_of("mohocrata")[0].id, Vector2(50, 50))
	var mission: Dictionary = sim.missions.open_missions().back()
	assert_bool(zone.battles.begin()).is_true()
	zone.battles.choose(3)
	zone.battles._finish(3, 0)
	assert_str(mission["state"]).is_equal("abierta")


func test_every_rival_pair_has_its_battle() -> void:
	var missions: MissionSystem = MissionSystem.new()
	var found: Dictionary = {}
	for side: String in ["jubilado", "mohocrata", "plegado", "grux", "eco", "manada"]:
		var battle_id: String = missions._battle_between(side, SpeciesCatalog.rival(side))
		assert_str(battle_id).override_failure_message(side).is_not_empty()
		assert_str(missions._battle_between(SpeciesCatalog.rival(side), side)).is_equal(battle_id)
		found[battle_id] = true
	assert_int(found.size()).is_equal(3)
	assert_str(missions._battle_between("eco", "grux")).is_empty()
	assert_str(missions._battle_between("eco", "eco")).is_empty()


func test_rival_pair_of_a_zone() -> void:
	assert_array(BattleDirector.rival_pair(["eco", "grux", "plegado"])).is_equal(["grux", "plegado"])
	assert_array(BattleDirector.rival_pair(["jubilado", "plegado"])).is_empty()
	assert_array(BattleDirector.rival_pair([])).is_empty()
