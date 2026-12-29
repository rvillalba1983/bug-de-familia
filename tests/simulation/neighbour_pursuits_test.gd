extends GdUnitTestSuite
## Los vecinos hacen cosas por su cuenta y tienen pandilla (ADR 0114).

const TICK: float = 1.0 / 30.0

var zone: ZoneBase
var world: LiveWorld
var pursuits: NeighbourPursuits


func before_test() -> void:
	TestSupport.reset_session()
	BattleDirector.auto_start = false
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/lonja.json"))
	zone.world_mode = true
	add_child(zone)
	world = zone.live_world
	pursuits = world.pursuits
	world.set_physics_process(false)
	world.sim.stabilized = true
	for guard: Guard in zone.guards():
		guard.set_physics_process(false)


func after_test() -> void:
	get_tree().paused = false


func _live(seconds: float) -> void:
	for _frame: int in range(roundi(seconds / TICK)):
		world._physics_process(TICK)
		for guard: Guard in zone.guards():
			if guard.passive:
				guard._pending = 0.0
				guard._turn = -Engine.get_physics_frames()
				guard._physics_process(TICK)


## Alguien libre a quien se le puede encargar eso, sin que nadie más empiece nada.
func _someone_for(kind: String) -> NpcState:
	pursuits._start_left = INF
	for id: String in world.citizens:
		if pursuits._can_start(id) and pursuits._options_of(world.sim.npcs[id]).has(kind):
			return world.sim.npcs[id]
	return null


func _crime(witness: NpcState, near: Vector2) -> int:
	var others: Array[NpcState] = world.sim.alive_of(witness.species).filter(
		func(npc: NpcState) -> bool: return npc != witness)
	var record: Dictionary = world.sim.truth.add({
		"type": "robo_tornillo", "actors": [others[0].id, others[1].id], "cause": -1, "time": world.sim.elapsed,
		"importance": 30.0, "a": others[0].name, "b": others[1].name, "x": "un tornillo", "where": "la plaza",
		"px": near.x, "py": near.y,
	})
	world.sim.rumors.witness(world.sim, record, witness)
	return int(record["id"])


func test_everybody_belongs_to_a_gang_of_their_race() -> void:
	var seen: Dictionary = {}
	for id: String in world.sim.npc_ids:
		var npc: NpcState = world.sim.npcs[id]
		assert_str(npc.group).starts_with(npc.species + "_")
		assert_str(Gangs.name_of(npc.group)).is_not_empty()
		seen[npc.group] = true
	assert_int(seen.size()).is_greater(world.sim.active_species.size())


func test_games_from_before_the_gangs_get_one() -> void:
	var npc: NpcState = world.sim.npcs[world.sim.npc_ids[0]]
	var data: Dictionary = npc.to_dict()
	data["group"] = npc.species
	assert_str(NpcState.from_dict(data).group).is_equal(npc.group)


func test_character_decides_what_they_feel_like_doing() -> void:
	var calm: Callable = func() -> float: return 0.0
	var options: Dictionary = {"visitar": "a", "encarar": "b", "regalar": "a", "investigar": "3", "espiar": "p"}
	for expected: Array in [
		["sociabilidad", "visitar"], ["agresividad", "encarar"], ["generosidad", "regalar"], ["suspicacia", "espiar"],
	]:
		var npc: NpcState = NpcState.new()
		for key: String in NpcState.TRAITS:
			npc.personality[key] = 5.0
		npc.personality[expected[0]] = 100.0
		assert_str(Motivation.pursue(npc, options, calm)["kind"]).is_equal(expected[1])


## Se dan varias oportunidades: a veces el amigo se va a una reunión y la visita se queda en nada.
func test_visiting_brings_two_friends_closer() -> void:
	_live(3.0)
	var worked: bool = false
	for _try: int in range(4):
		var npc: NpcState = _someone_for("visitar")
		assert_bool(pursuits.begin(npc, "visitar")).is_true()
		var friend: NpcState = world.sim.npcs[pursuits.active[npc.id]["target"]]
		var before: float = npc.relation(friend.id, "afecto")
		_live(50.0)
		worked = npc.relation(friend.id, "afecto") > before and friend.relation(npc.id, "afecto") > before
		if worked:
			assert_bool(pursuits.active.has(npc.id)).is_false()
			break
	assert_bool(worked).is_true()


func test_the_other_one_waits_when_he_sees_him_coming() -> void:
	_live(3.0)
	var npc: NpcState = _someone_for("visitar")
	pursuits.begin(npc, "visitar")
	var friend: NpcState = world.sim.npcs[pursuits.active[npc.id]["target"]]
	npc.pos = friend.pos + Vector2(NeighbourPursuits.SEEN_COMING - 40.0, 0.0)
	pursuits.direct(npc, world.citizens[npc.id])
	assert_bool((world.citizens[friend.id] as Guard).is_strolling()).is_false()
	assert_bool(pursuits.is_busy(friend.id)).is_true()
	assert_bool(pursuits.active.has(npc.id)).is_true()
	pursuits.forget(npc.id)
	assert_bool(pursuits.is_busy(friend.id)).is_false()


func test_recruiting_can_change_the_gang() -> void:
	_live(3.0)
	var npc: NpcState = _someone_for("reclutar")
	pursuits.begin(npc, "reclutar")
	var other: NpcState = world.sim.npcs[pursuits.active[npc.id]["target"]]
	assert_str(other.group).is_not_equal(npc.group)
	pursuits.active[npc.id]["joined"] = true
	pursuits._settle(npc, pursuits.active[npc.id])
	assert_str(other.group).is_equal(npc.group)


func test_a_curious_neighbour_investigates_and_reaches_a_conclusion() -> void:
	_live(3.0)
	var npc: NpcState = _someone_for("visitar")
	var case_id: int = _crime(npc, npc.pos)
	assert_bool(pursuits.begin(npc, "investigar")).is_true()
	_live(80.0)
	assert_bool(pursuits.active.has(npc.id)).is_false()
	assert_int(pursuits.theory_of(npc)).is_equal(case_id)
	# La verdad no cambia por lo que él crea, y no vuelve a investigar lo mismo.
	assert_str(world.sim.truth.get_record(case_id)["type"]).is_equal("robo_tornillo")
	assert_int(pursuits._open_case(npc)).is_equal(-1)
	# La conclusión se guarda con la partida.
	assert_bool(NpcState.from_dict(npc.to_dict()).beliefs[str(case_id)]["theory"]).is_true()


func test_you_can_mislead_the_investigator() -> void:
	_live(3.0)
	var npc: NpcState = _someone_for("visitar")
	var case_id: int = _crime(npc, npc.pos)
	pursuits.accuse(npc, case_id, EventSystem.PLAYER_NAME)
	world.dialogue.open(npc)
	pursuits.answer(npc)
	assert_int(world.dialogue.options().size()).is_equal(4)
	world.dialogue.choose(1)
	var blamed: String = npc.beliefs[str(case_id)]["a"]
	assert_str(blamed).is_equal(pursuits._rival_of(npc).name)
	assert_float(npc.relation(pursuits._rival_of(npc).id, "afecto")).is_less(50.0)
	world.dialogue.close()


func test_a_spy_keeps_his_distance_until_caught() -> void:
	_live(3.0)
	var npc: NpcState = _someone_for("visitar")
	var guard: Guard = world.citizens[npc.id]
	zone.player.global_position = world._nearest_open(npc.pos + Vector2(200.0, 0.0))
	assert_bool(pursuits.begin(npc, "espiar")).is_true()
	_live(12.0)
	assert_bool(pursuits.active.has(npc.id)).is_true()
	assert_float(guard.global_position.distance_to(zone.player.global_position)).is_between(100.0, 330.0)
	pursuits.active[npc.id]["stage"] = 1
	zone.player.global_position = guard.global_position + Vector2(60.0, 0.0)
	_live(2.5)
	assert_bool(pursuits.active.has(npc.id)).is_false()


## Varios minutos seguidos: siempre hay alguien a lo suyo, de varias maneras, y nadie se queda colgado.
func test_the_zone_is_always_up_to_something() -> void:
	# Solo se animan cerca del jugador, y la entrada de la zona empieza vacía: se le pone entre ellos.
	zone.player.global_position = world._nearest_open(world.sim.npcs[world.citizens.keys()[0]].pos)
	var seen: Dictionary = {}
	var busy: int = 0
	for _step: int in range(60):
		_live(2.0)
		for id: String in pursuits.active:
			seen[pursuits.active[id]["kind"]] = true
			assert_float(pursuits._clock - float(pursuits.active[id]["since"])).is_less(NeighbourPursuits.LONGEST + 3.0)
		busy += int(not pursuits.active.is_empty())
		assert_int(pursuits.active.size()).is_less_equal(NeighbourPursuits.MAX_ACTIVE)
	assert_int(busy).is_greater(50)
	assert_int(seen.size()).is_greater_equal(3)


func test_every_line_can_be_filled() -> void:
	var npc: NpcState = world.sim.npcs[world.sim.npc_ids[0]]
	var other: NpcState = pursuits._rival_of(npc)
	for kind: String in pursuits.data["kinds"]:
		var entry: Dictionary = pursuits.data["kinds"][kind]
		for key: String in ["talk", "yes", "no", "ask"]:
			for talk: Dictionary in entry.get(key, []):
				assert_str(pursuits._fill(talk["a"] + talk["b"], npc, other)).not_contains("{")
		assert_str(pursuits._fill(entry["status"], npc, other)).not_contains("{")
