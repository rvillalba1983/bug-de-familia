extends GdUnitTestSuite
## Zonas de 80 a 150 habitantes (ADR 0067).

const LONJA: String = "res://data/zones/lonja.json"


func before_test() -> void:
	TestSupport.reset_session()


## Una pelea abre la pausa táctica, y GdUnit no termina con el árbol en pausa.
func after_test() -> void:
	get_tree().paused = false


func _mount(path: String = LONJA) -> ZoneBase:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from(path))
	zone.world_mode = true
	add_child(zone)
	return zone


func test_everyone_starts_spread_out_in_the_open_and_reachable() -> void:
	var zone: ZoneBase = _mount()
	var world: LiveWorld = zone.live_world
	assert_int(world.citizens.size()).is_between(80, 150)
	for id: String in world.citizens:
		var npc: NpcState = world.sim.npcs[id]
		assert_bool(world.roam_of(npc.species).has_point(npc.pos)).is_true()
		assert_bool(zone.nav.is_walkable(npc.pos)).is_true()
		assert_bool(zone.nav.find_path(zone.player.global_position, npc.pos).is_empty()).is_false()


func test_living_neighbours_do_not_share_a_name() -> void:
	var world: LiveWorld = _mount("res://data/zones/cumbre.json").live_world
	var names: Dictionary = {}
	for npc: NpcState in world.sim.alive_of("plegado"):
		assert_bool(names.has(npc.name)).is_false()
		names[npc.name] = true


func test_far_from_the_camera_they_walk_as_much_as_nearby() -> void:
	var zone: ZoneBase = _mount()
	var world: LiveWorld = zone.live_world
	world.started = false
	await get_tree().physics_frame
	var walker: Guard = world.citizens[world.sim.alive_of("grux")[0].id]
	walker.global_position = world.home_of("grux").position
	assert_bool(walker._near_screen()).is_false()
	walker.investigate(world.home_of("jubilado").end)
	# Se le mueve a mano: en las pruebas los fotogramas no llevan un ritmo fijo.
	walker.set_physics_process(false)
	var step: float = 1.0 / Engine.physics_ticks_per_second
	var walked: float = 0.0
	for _round: int in range(20):
		var from: Vector2 = walker.global_position
		walker._turn = -Engine.get_physics_frames()
		walker._pending = step * (Guard.FAR_STEPS - 1)
		walker._physics_process(step)
		walked += from.distance_to(walker.global_position)
	assert_float(walked).is_between(Guard.INVESTIGATE_SPEED * 1.8, Guard.INVESTIGATE_SPEED * 2.1)


func test_a_full_quarter_does_not_jump_on_you_all_at_once() -> void:
	var zone: ZoneBase = _mount()
	zone.live_world.started = false
	var people: Array[NpcState] = zone.live_world.sim.alive_of("grux")
	var crowd: Array = people.map(func(npc: NpcState) -> Guard: return zone.live_world.citizens[npc.id])
	for index: int in range(crowd.size()):
		(crowd[index] as Guard).global_position = Vector2(900.0 + index, 900.0)
	(crowd[0] as Guard).take_damage(5.0)
	var angry: int = crowd.filter(func(guard: Guard) -> bool: return guard.is_alert()).size()
	assert_int(angry).is_equal(ZoneBase.GROUP_REACT_MAX + 1)


func test_an_emptied_quarter_fills_up_again() -> void:
	var sim: WorldSim = WorldSim.new()
	sim.spawn_areas = {"grux": Rect2(0.0, 0.0, 400.0, 400.0)}
	sim.species_limits = {"grux": {"start": 8, "target": 44, "max": 50}}
	sim.start(3, {})
	sim.tick(1800.0)
	assert_int(sim.alive_of("grux").size()).is_between(35, 50)


func test_the_saved_record_keeps_the_world_only_once() -> void:
	var record: ZoneRecord = ZoneRecord.create("lonja")
	record.world = {"npcs": [1]}
	record.level_state = {"world": record.world, "seed": 3}
	var saved: Dictionary = record.to_dict()
	assert_dict(saved["world"]).is_equal({"npcs": [1]})
	assert_dict(saved["level_state"]["world"]).is_empty()
	assert_dict(record.level_state["world"]).is_not_empty()


func test_a_neighbour_from_an_older_save_still_loads() -> void:
	var npc: NpcState = NpcState.new()
	npc.id = "npc_000001"
	npc.personality = {"agresividad": 80.0}
	npc.feel("miedo", 30.0)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(npc.to_dict()))
	assert_dict(NpcState.from_dict(saved).to_dict()).is_equal(npc.to_dict())
	saved["personality"] = {"agresividad": 80.0}
	saved["emotions"] = {"miedo": 30.0, "ira": 0.0}
	var old: NpcState = NpcState.from_dict(saved)
	assert_float(old.trait_value("agresividad")).is_equal(80.0)
	assert_float(old.emotion("miedo")).is_equal(30.0)
