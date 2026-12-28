extends GdUnitTestSuite
## Cuentas de las guerras entre zonas (ADR 0064).

var registry: ZoneRegistry = ZoneRegistry.load_default()
var wars: ZoneWars
var results: Array = []


func before_test() -> void:
	wars = _new_wars(7)
	results.clear()


func _new_wars(seed_value: int) -> ZoneWars:
	var made: ZoneWars = ZoneWars.new()
	made.setup(registry, func(_a: String, _b: String) -> bool: return false,
		func(_zone: String, _race: String) -> int: return ZoneWars.MIN_PEOPLE, seed_value)
	made.resolved.connect(func(_war: Dictionary, won: bool) -> void: results.append(won))
	return made


func test_every_war_is_between_rivals_of_neighbouring_zones() -> void:
	var peaceful: Array[String] = []
	for id: String in registry.ids():
		var made: ZoneWars = _new_wars(3)
		var war: Dictionary = made.declare(id)
		if war.is_empty():
			peaceful.append(id)
			continue
		assert_bool(registry.graph.neighbours(id).has(war["to"])).is_true()
		assert_bool(registry.zone(id).active_species().has(war["race"])).is_true()
		assert_bool(registry.zone(war["to"]).active_species().has(SpeciesCatalog.rival(war["race"]))).is_true()
	# Solo estas tres no tienen ninguna raza rival al lado.
	assert_array(peaceful).contains_exactly_in_any_order(["archivo", "poligono", "sendero"])


func test_a_zone_starts_one_war_and_peace_protects() -> void:
	var war: Dictionary = wars.declare("taller")
	assert_dict(wars.declare("taller")).is_empty()
	wars.call_off(war)
	assert_dict(wars.declare("taller")).is_empty()
	for id: String in registry.graph.neighbours("cumbre"):
		wars.shelter(id)
	assert_dict(wars.declare("cumbre")).is_empty()


func test_far_from_the_player_it_resolves_by_itself() -> void:
	wars.declare("taller")
	wars.advance(ZoneWars.MARCH_TIME - 1.0, "archivo")
	assert_array(results).is_empty()
	wars.advance(2.0, "archivo")
	assert_int(results.size()).is_equal(1)
	assert_array(wars.wars).is_empty()


func test_where_the_player_is_it_waits_to_be_fought() -> void:
	var war: Dictionary = wars.declare("taller")
	wars.advance(ZoneWars.MARCH_TIME + 1.0, war["to"])
	wars.advance(1000.0, war["to"])
	assert_bool(war["fighting"]).is_true()
	assert_array(results).is_empty()
	# Si te vas a mitad, se decide sin ti.
	wars.advance(0.1, "archivo")
	assert_int(results.size()).is_equal(1)


func test_support_tips_the_balance() -> void:
	var won: Dictionary = {"": 0, ZoneWars.ATTACKER: 0, ZoneWars.DEFENDER: 0}
	for side: String in won:
		for seed_value: int in range(200):
			var made: ZoneWars = _new_wars(seed_value)
			made.declare("taller")["support"] = side
			results.clear()
			made.advance(ZoneWars.MARCH_TIME, "archivo")
			won[side] += int(results[0])
	assert_int(won[""]).is_between(70, 130)
	assert_int(won[ZoneWars.ATTACKER]).is_greater(won[""] + 20)
	assert_int(won[ZoneWars.DEFENDER]).is_less(won[""] - 20)


func test_it_survives_a_saved_game() -> void:
	var war: Dictionary = wars.declare("taller")
	war["support"] = ZoneWars.DEFENDER
	var copy: ZoneWars = _new_wars(99)
	copy.restore(JSON.parse_string(JSON.stringify(wars.to_dict())))
	assert_dict(copy.war_of("taller")).is_equal(war)
	assert_dict(copy.declare("taller")).is_empty()
	assert_int(copy.rng.state).is_equal(wars.rng.state)
