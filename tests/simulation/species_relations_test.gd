extends GdUnitTestSuite
## Relaciones entre las seis razas (ADR 0104).


func _sim(races: Array[String], data: Dictionary = {}) -> WorldSim:
	var sim: WorldSim = WorldSim.new()
	sim.active_species = races
	sim.start(5, data)
	return sim


func test_each_pair_has_its_own_relation() -> void:
	var sim: WorldSim = _sim(["eco", "grux", "jubilado", "plegado"])
	var before: Dictionary = sim.relations.values.duplicate()
	sim.relations.change("jubilado", "eco", -10.0)
	assert_float(sim.relations.between("eco", "jubilado")).is_equal(-30.0)
	assert_float(sim.relations.between("jubilado", "plegado")).is_equal(before["jubilado|plegado"])
	assert_array(sim.relations.main_pair(sim.active_species)).contains_exactly_in_any_order(["grux", "plegado"])
	assert_array(sim.relations.main_pair(["jubilado", "grux"])).contains_exactly_in_any_order(["jubilado", "grux"])


func test_relations_are_saved_and_old_games_still_load() -> void:
	var sim: WorldSim = _sim(["grux", "manada"])
	sim.relations.change("grux", "manada", 50.0)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(sim.to_dict()))
	assert_float(_sim(["grux", "manada"], saved).relations.between("manada", "grux")).is_equal(30.0)
	saved.erase("relations")
	saved["species_relation"] = -72.0
	var old: WorldSim = _sim(["grux", "manada"], saved)
	assert_float(old.relations.between("grux", "manada")).is_equal(-72.0)
	assert_float(old.relations.between("eco", "manada")).is_equal(-30.0)


func test_changing_the_treatment_is_announced_once() -> void:
	var relations: SpeciesRelations = SpeciesRelations.new()
	var told: Array = []
	relations.shifted.connect(func(one: String, two: String, state: Dictionary, better: bool) -> void:
		told.append([state["id"], better, relations.shift_text(one, two, state, better)]))
	relations.change("eco", "manada", -10.0)
	assert_array(told).is_empty()
	relations.change("eco", "manada", -30.0)
	relations.change("eco", "manada", 40.0)
	assert_int(told.size()).is_equal(2)
	assert_str(told[0][0]).is_equal("odio")
	assert_bool(told[1][1]).is_true()
	for entry: Array in told:
		assert_str(entry[2]).is_not_empty()
		assert_str(entry[2]).not_contains("{")


func test_friends_and_enemies_of_a_race_take_sides() -> void:
	var sim: WorldSim = _sim(["jubilado", "plegado"])
	sim.relations.change("jubilado", "plegado", 60.0)
	sim.change_standing("jubilado", 20.0)
	assert_float(float(sim.player_standing["plegado"])).is_greater(0.0)
	sim.relations.change("jubilado", "plegado", -150.0)
	sim.player_standing.clear()
	sim.change_standing("jubilado", 20.0)
	assert_float(float(sim.player_standing["plegado"])).is_less(0.0)


func test_only_friendly_races_marry() -> void:
	var sim: WorldSim = _sim(["jubilado", "plegado"])
	for species: String in sim.active_species:
		sim.spawn(species, Vector2(100, 100), "prueba")
	assert_bool(sim.events.stage(sim, "boda_mixta", -1, 1)).is_false()
	sim.relations.change("jubilado", "plegado", 30.0)
	assert_bool(sim.events.stage(sim, "boda_mixta", -1, 1)).is_true()
	assert_bool(sim.events.stage(sim, "boicot", -1, 1)).is_false()
