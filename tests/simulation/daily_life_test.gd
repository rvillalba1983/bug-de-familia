extends GdUnitTestSuite
## Paseos con destino y reuniones en las que se hace algo (ADR 0091).

const TICK: float = 1.0 / 60.0


func before_test() -> void:
	TestSupport.reset_session()


func after_test() -> void:
	get_tree().paused = false


func _mount(id: String = "lonja") -> ZoneBase:
	Sandbox.forced_seed = 5
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	return zone


## Hace pasar el tiempo a mano: en las pruebas los fotogramas no llevan un ritmo fijo.
func _live(zone: ZoneBase, seconds: float) -> void:
	for _frame: int in range(roundi(seconds / TICK)):
		zone.live_world._physics_process(TICK)
		for guard: Guard in zone.guards():
			if guard.passive:
				guard._pending = 0.0
				guard._turn = -Engine.get_physics_frames()
				guard._physics_process(TICK)


func _own_the_clock(zone: ZoneBase) -> void:
	zone.live_world.set_physics_process(false)
	for guard: Guard in zone.guards():
		guard.set_physics_process(false)


func test_the_zone_opens_with_people_already_gathered_around_something() -> void:
	var zone: ZoneBase = _mount()
	_own_the_clock(zone)
	_live(zone, 4.0)
	var life: DailyLife = zone.live_world.life
	assert_int(life.gatherings.size()).is_between(3, DailyLife.MAX_GATHERINGS)
	for gathering: Gathering in life.gatherings:
		assert_int(life._present_at(gathering).size()).is_equal(gathering.places.size())
		for id: String in gathering.places:
			var guard: Guard = zone.live_world.citizens[id]
			assert_str(str(guard.gesture())).is_not_empty()
			assert_float(guard.global_position.distance_to(gathering.center)).is_less(80.0)
			var facing: Vector2 = Vector2.from_angle(guard.detector.facing_angle)
			assert_float(facing.dot(guard.global_position.direction_to(gathering.center))).is_greater(0.9)


func test_the_turn_goes_round_the_group() -> void:
	var gathering: Gathering = Gathering.new()
	gathering.activity = {"turn": "votar", "rest": "escuchar", "cheer": "aplaudir"}
	gathering.time_left = 60.0
	gathering.places = {"a": Vector2.ZERO, "b": Vector2.ZERO, "c": Vector2.ZERO}
	var present: Array[String] = ["a", "b", "c"]
	var turns: Dictionary = {}
	for _beat: int in range(4):
		assert_bool(gathering.advance(Gathering.BEAT)).is_true()
		gathering.next_turn(present)
		turns[gathering.actor] = true
		assert_str(str(gathering.gesture_of(gathering.actor))).is_equal("votar")
	assert_int(turns.size()).is_equal(3)
	gathering.next_turn(present)
	assert_str(str(gathering.gesture_of("a"))).is_equal("aplaudir")


func test_a_walk_goes_somewhere_instead_of_back_and_forth() -> void:
	var zone: ZoneBase = _mount()
	_own_the_clock(zone)
	var world: LiveWorld = zone.live_world
	var from: Dictionary = {}
	for id: String in world.citizens:
		from[id] = (world.citizens[id] as Guard).global_position
	_live(zone, 25.0)
	var away: int = 0
	var free: int = 0
	for id: String in world.citizens:
		if not from.has(id) or world.life.gathering_of(id) != null:
			continue
		free += 1
		if (world.citizens[id] as Guard).global_position.distance_to(from[id]) > 250.0:
			away += 1
	assert_int(away).is_greater(free / 2)


func test_who_arrives_stays_a_while_and_then_goes_elsewhere() -> void:
	var zone: ZoneBase = _mount()
	_own_the_clock(zone)
	var life: DailyLife = zone.live_world.life
	var npc: NpcState = zone.live_world.sim.alive_of("grux")[0]
	var guard: Guard = zone.live_world.citizens[npc.id]
	life._clock = 100.0
	life._plan_of(npc.id, false)["until"] = 0.0
	life.direct(npc, guard)
	var first: Vector2 = life._plans[npc.id]["goal"]
	assert_bool(guard.is_strolling()).is_true()
	assert_float(guard.global_position.distance_to(first)).is_greater(250.0)
	guard.global_position = first
	guard._physics_process(TICK)
	life.direct(npc, guard)
	assert_int(guard.state).is_equal(Guard.State.WAIT)
	life._clock += DailyLife.PAUSE.y + 1.0
	life.direct(npc, guard)
	assert_bool(guard.is_strolling()).is_true()
	assert_vector(life._plans[npc.id]["goal"]).is_not_equal(first)


func test_an_attacked_member_leaves_the_group_and_the_rest_carry_on() -> void:
	var zone: ZoneBase = _mount()
	_own_the_clock(zone)
	_live(zone, 3.0)
	var life: DailyLife = zone.live_world.life
	var gathering: Gathering = life.gatherings.filter(func(it: Gathering) -> bool: return it.places.size() > 2)[0]
	var id: String = gathering.places.keys()[0]
	zone.live_world.sim.kill(id)
	life.round()
	assert_bool(gathering.places.has(id)).is_false()
	assert_object(life.gathering_of(id)).is_null()
	assert_bool(life.gatherings.has(gathering)).is_true()


func test_news_do_not_take_the_whole_day() -> void:
	var zone: ZoneBase = _mount()
	_own_the_clock(zone)
	var world: LiveWorld = zone.live_world
	var people: Array[NpcState] = world.sim.alive_of("grux")
	var guard: Guard = world.citizens[people[0].id]
	guard.global_position = (world.citizens[people[1].id] as Guard).global_position + Vector2(20.0, 0.0)
	world._sync_positions()
	world.life._clock = 200.0
	world.life._plan_of(people[0].id, false)["until"] = 0.0
	world.life._plans[people[0].id]["gossip"] = 0.0
	world.life.gossip(people[0], guard, people[1])
	assert_str(str(guard.gesture())).is_equal("hablar")
	world.life._clock += DailyLife.GOSSIP_TIME + 1.0
	world.life.gossip(people[0], guard, people[1])
	assert_bool(guard.is_strolling()).is_true()


func test_every_activity_can_be_drawn_and_acted() -> void:
	var clips: Dictionary = DataFile.load_dictionary(EnemyRig.CLIPS_PATH)
	var activities: Dictionary = DataFile.load_dictionary(DailyLife.DATA_PATH)["activities"]
	for id: String in activities:
		var activity: Dictionary = activities[id]
		for key: String in ["turn", "rest", "cheer", "host"]:
			if activity.has(key):
				assert_bool(clips.has(activity[key])).override_failure_message("%s: %s" % [id, key]).is_true()
				assert_bool(BodyPose.MOVES.has(StringName(str(activity[key])))).is_true()
		for lines: Array in activity["talk"]:
			assert_int(lines.size()).is_equal(2)
	for race: String in WorldSim.new().species_data:
		var own: Array = activities.values().filter(
			func(entry: Dictionary) -> bool: return (entry.get("species", []) as Array).has(race)
		)
		assert_array(own).is_not_empty()


func test_a_straight_walk_never_crosses_a_wall() -> void:
	var blockers: Array[Rect2] = [Rect2(200.0, 0.0, 40.0, 300.0)]
	var nav: NavGrid = NavGrid.new(Rect2(0.0, 0.0, 480.0, 480.0), blockers, 10.0)
	var path: PackedVector2Array = nav.find_walk(Vector2(60.0, 60.0), Vector2(420.0, 60.0))
	assert_int(path.size()).is_less(nav.find_path(Vector2(60.0, 60.0), Vector2(420.0, 60.0)).size())
	for index: int in range(1, path.size()):
		assert_bool(nav.is_clear(path[index - 1], path[index])).is_true()


func test_a_load_is_dropped_in_a_fight() -> void:
	var zone: ZoneBase = _mount()
	var guard: Guard = zone.live_world.citizens.values()[0]
	guard.visual.carry("caja")
	assert_str(guard.visual.carried).is_equal("caja")
	guard.take_damage(5.0)
	guard._physics_process(TICK)
	assert_str(guard.visual.carried).is_empty()


func test_named_characters_stay_near_where_they_are_looked_for() -> void:
	var zone: ZoneBase = _mount()
	_own_the_clock(zone)
	var actors: Dictionary = zone.strolling_actors()
	assert_dict(actors).is_not_empty()
	_live(zone, 20.0)
	for id: String in actors:
		var room: Rect2 = zone.live_world.life._actors[id]["room"]
		assert_bool(room.grow(DailyLife.PLACE_RING.y).has_point((actors[id][0] as Guard).global_position)).is_true()


## Si no hay camino hasta donde querían ir juntos, cada uno sigue por su lado.
func test_a_group_with_no_way_out_just_splits() -> void:
	var zone: ZoneBase = _mount()
	var life: DailyLife = zone.live_world.life
	var gathering: Gathering = Gathering.new()
	gathering.species = zone.live_world.sim.active_species[0]
	var people: Array = zone.live_world.citizens.keys().filter(
		func(id: String) -> bool: return zone.live_world.sim.npcs[id].species == gathering.species).slice(0, 2)
	gathering.center = zone.start_point()
	var cell: Vector2i = zone.nav._to_cell(gathering.center)
	zone.nav._grid.fill_solid_region(Rect2i(cell - Vector2i.ONE * 2, Vector2i.ONE * 5), true)
	zone.nav._grid.set_point_solid(cell, false)
	life._leave_together(people, gathering)
	assert_vector(life._plan_of(people[0], false)["goal"]).is_equal(Vector2.INF)
