extends GdUnitTestSuite
## Viajes, memoria y choques de los grupos errantes (ADR 0062).

const CREW: String = "grupo_excursion"
const RIVAL: String = "grupo_comision"

var wanderers: Wanderers
var cuts: Array = []


func before_test() -> void:
	cuts = []
	wanderers = _create(7)


func _create(seed_value: int) -> Wanderers:
	var result: Wanderers = Wanderers.new()
	result.setup(
		ZoneRegistry.load_default().graph,
		func(a: String, b: String) -> bool: return cuts.has([a, b]) or cuts.has([b, a]), seed_value
	)
	return result


func test_groups_travel_only_between_neighbours_and_never_share_a_zone() -> void:
	var trips: Array = []
	wanderers.moved.connect(func(id: String, from: String, to: String) -> void: trips.append([id, from, to]))
	for step: int in range(2000):
		wanderers.advance(10.0)
		var seen: Dictionary = {}
		for id: String in wanderers.ids():
			assert_bool(seen.has(wanderers.zone_of(id))).is_false()
			seen[wanderers.zone_of(id)] = true
	assert_int(trips.size()).is_greater(500)
	var visited: Dictionary = {}
	for trip: Array in trips:
		visited[trip[2]] = true
		assert_array(wanderers.graph.neighbours(trip[1])).contains([trip[2]])
	# Con tiempo pasan por todas las zonas.
	assert_int(visited.size()).is_equal(wanderers.graph.size())


func test_a_sunken_passage_is_not_used() -> void:
	cuts = [["archivo", "sendero"]]
	wanderers.advance(5000.0)
	assert_str(wanderers.zone_of("grupo_inspeccion")).is_equal("sendero")


func test_a_held_group_waits() -> void:
	wanderers.held[CREW] = true
	wanderers.advance(5000.0)
	assert_str(wanderers.zone_of(CREW)).is_equal("taller")


func test_a_hunt_ends_in_a_clash_and_both_remember_it() -> void:
	var clashes: Array = []
	wanderers.clashed.connect(
		func(winner: String, loser: String, zone: String) -> void: clashes.append([winner, loser, zone])
	)
	wanderers.hunt(CREW)
	for step: int in range(400):
		wanderers.advance(10.0)
		if not clashes.is_empty():
			break
	assert_int(clashes.size()).is_equal(1)
	var loser: String = clashes[0][1]
	assert_str(wanderers.zone_of(loser)).is_empty()
	assert_bool(wanderers.is_hunting(CREW)).is_false()
	assert_bool(wanderers.remembers(RIVAL, Wanderers.ANGRY)).is_true()
	assert_bool(wanderers.remembers(CREW, Wanderers.FRIEND)).is_equal(loser == RIVAL)
	wanderers.advance(Wanderers.REST_TIME)
	assert_str(wanderers.zone_of(loser)).is_not_empty()


func test_a_beaten_group_comes_back_complete_and_with_memory() -> void:
	wanderers.lose_member(CREW)
	wanderers.lose_member(CREW)
	wanderers.remember(CREW, Wanderers.BEATEN)
	wanderers.scatter(CREW)
	assert_int(wanderers.size_of(CREW)).is_equal(1)
	wanderers.advance(Wanderers.REST_TIME + 1.0)
	assert_str(wanderers.zone_of(CREW)).is_equal("taller")
	assert_int(wanderers.size_of(CREW)).is_equal(Wanderers.FULL_SIZE)
	assert_bool(wanderers.remembers(CREW, Wanderers.BEATEN)).is_true()


func test_state_survives_a_json_round_trip() -> void:
	wanderers.advance(700.0)
	wanderers.lose_member(CREW)
	wanderers.remember(CREW, Wanderers.FRIEND)
	wanderers.hunt(RIVAL)
	var other: Wanderers = _create(99)
	other.restore(JSON.parse_string(JSON.stringify(wanderers.to_dict())))
	for id: String in wanderers.ids():
		assert_str(other.zone_of(id)).is_equal(wanderers.zone_of(id))
	assert_int(other.size_of(CREW)).is_equal(2)
	assert_bool(other.remembers(CREW, Wanderers.FRIEND)).is_true()
	assert_bool(other.is_hunting(RIVAL)).is_true()


func test_a_save_without_groups_starts_them_at_home() -> void:
	wanderers.restore({})
	assert_str(wanderers.zone_of(CREW)).is_equal("taller")
