extends GdUnitTestSuite
## Pruebas del catálogo de batallas y facciones (data/combat/battles.json).

func test_battle_file_loads() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	assert_dict(battles_data).contains_keys(["battles"])
	assert_dict(battles_data).contains_keys(["factions"])
	assert_dict(battles_data).contains_keys(["battle_events"])

func test_three_battles_defined() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	assert_int(battles_data["battles"].size()).is_equal(3)

func test_all_battles_have_required_fields() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	for battle in battles_data["battles"]:
		assert_str(battle["id"]).is_not_empty()
		assert_str(battle["name"]).is_not_empty()
		assert_str(battle["description"]).is_not_empty()
		assert_str(battle["faction_a"]).is_not_empty()
		assert_str(battle["faction_b"]).is_not_empty()
		assert_str(battle["location"]).is_not_empty()
		assert_dict(battle["rewards"]).contains_keys(["winner"])
		assert_dict(battle["rewards"]).contains_keys(["loser"])
		assert_int(int(battle["min_participants"])).is_greater(0)
		assert_int(int(battle["max_participants"])).is_greater_equal(int(battle["min_participants"]))

func test_factions_have_six_species() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	assert_int(battles_data["factions"].size()).is_equal(6)
	for faction_id in battles_data["factions"].keys():
		var faction = battles_data["factions"][faction_id]
		assert_str(faction["name"]).is_not_empty()
		assert_str(faction["rival"]).is_not_empty()
		assert_str(faction["color"]).is_not_empty()

func test_battle_events_defined() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	assert_int(battles_data["battle_events"].size()).is_equal(3)
	for event in battles_data["battle_events"]:
		assert_str(event["id"]).is_not_empty()
		assert_str(event["name"]).is_not_empty()
		assert_str(event["description"]).is_not_empty()
		assert_str(event["trigger"]).is_not_empty()
		assert_str(event["effect"]).is_not_empty()

func test_faction_pairs_are_reciprocal() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	var factions = battles_data["factions"]
	# Verificar que los rivales son recíprocos
	for faction_id in factions.keys():
		var faction = factions[faction_id]
		var rival_id = faction["rival"]
		assert_bool(factions.has(rival_id)).is_true()
		assert_str(factions[rival_id]["rival"]).is_equal(faction_id)
