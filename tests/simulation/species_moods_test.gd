extends GdUnitTestSuite
## Un suceso gordo cambia el humor de una raza unos días (P-14, ADR 0115).

const NOON: int = 1798545600


func before_test() -> void:
	TestSupport.reset_session()
	WorldCalendar.forced_local_unix = NOON


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _sim() -> WorldSim:
	var sim: WorldSim = WorldSim.new()
	sim.spawn_areas = {"jubilado": Rect2(0, 0, 10, 10), "mohocrata": Rect2(0, 0, 10, 10)}
	sim.active_species = ["jubilado", "mohocrata"]
	sim.start(5, {})
	sim.stabilized = true
	return sim


func test_a_big_event_changes_only_that_race() -> void:
	var sim: WorldSim = _sim()
	var said: Array[String] = []
	sim.moods.changed.connect(func(_species: String, text: String) -> void: said.append(text))
	sim.events.report(sim, "muere_ramon", sim.npc_ids[0], "", Vector2.ZERO)
	assert_str(sim.moods.mood_of("jubilado")).is_equal("luto")
	assert_str(sim.moods.mood_of("mohocrata")).is_empty()
	assert_int(said.size()).is_equal(1)
	assert_str(said[0]).contains("los Jubilados").not_contains("{")
	assert_str(sim.moods.reason("jubilado")).contains("Don Ramón").not_contains("{")
	sim.tick(5.0)
	for npc: NpcState in sim.alive_of("jubilado"):
		assert_float(npc.emotion("tristeza")).is_greater(25.0)
	for npc: NpcState in sim.alive_of("mohocrata"):
		assert_float(npc.emotion("tristeza")).is_less(25.0)


func test_it_lasts_days_and_is_saved() -> void:
	var sim: WorldSim = _sim()
	sim.moods.begin("batalla_perdida", "mohocrata")
	var data: Dictionary = JSON.parse_string(JSON.stringify(sim.to_dict()))
	var later: WorldSim = WorldSim.new()
	later.active_species = ["jubilado", "mohocrata"]
	later.stabilized = true
	later.start(5, data)
	assert_str(later.moods.mood_of("mohocrata")).is_equal("luto")
	WorldCalendar.forced_local_unix = NOON + SpeciesMoods.SECONDS_PER_DAY
	later.tick(4.0)
	assert_str(later.moods.mood_of("mohocrata")).is_equal("luto")
	WorldCalendar.forced_local_unix = NOON + 3 * SpeciesMoods.SECONDS_PER_DAY
	later.tick(4.0)
	assert_str(later.moods.mood_of("mohocrata")).is_empty()


func test_games_from_before_have_no_mood() -> void:
	var data: Dictionary = _sim().to_dict()
	data.erase("moods")
	data["events"]["moods"] = {"jubilado": {"event": "lluvia_de_sal", "until": NOON * 2}}
	var sim: WorldSim = WorldSim.new()
	sim.start(5, data)
	assert_dict(sim.moods.current).is_empty()


func test_killing_three_of_them_makes_the_race_afraid_of_you() -> void:
	var sim: WorldSim = _sim()
	var victims: Array[NpcState] = sim.alive_of("jubilado")
	for index: int in range(3):
		assert_str(sim.moods.mood_of("jubilado")).is_empty()
		sim.kill(victims[index].id)
		sim.events.report(sim, "el_sobrante_mata", WorldSim.PLAYER_ID, victims[index].id, Vector2.ZERO)
	assert_str(sim.moods.mood_of("jubilado")).is_equal("miedo")


func test_neighbours_greet_and_explain_it() -> void:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/lonja.json"))
	zone.world_mode = true
	add_child(zone)
	var world: LiveWorld = zone.live_world
	var npc: NpcState = world.sim.npcs[world.sim.npc_ids[0]]
	var question: String = tr("LIVE_ASK_MOOD")
	world.dialogue.open(npc)
	assert_bool(world.dialogue.options().any(func(entry: Array) -> bool: return entry[0] == question)).is_false()
	world.dialogue.close()
	for type: String in ["batalla_ganada", "batalla_perdida", "matanza"]:
		world.sim.moods.begin(type, npc.species)
		assert_array(world.sim.moods.greetings(npc.species)).contains([world.dialogue._greeting(npc)])
		world.dialogue.open(npc)
		assert_bool(world.dialogue.options().any(func(entry: Array) -> bool: return entry[0] == question)).is_true()
		world.dialogue.close()
