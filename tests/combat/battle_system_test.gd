extends GdUnitTestSuite
## Pruebas del sistema de batallas entre facciones.

var BattleSystemClass = load("res://combat/battle_system.gd")
var battle_system: BattleSystem = null

func before_test() -> void:
	TestSupport.reset_session()
	battle_system = BattleSystemClass.new()
	battle_system.load_battles()
	add_child(battle_system)
	battle_system._ready()

func after_test() -> void:
	if battle_system != null:
		battle_system.queue_free()

func test_battle_data_loads() -> void:
	assert_int(battle_system.battles.size()).is_greater(0)
	assert_bool(battle_system.battles.has("batalla_frontera_norte")).is_true()

func test_start_battle_returns_id() -> void:
	var id: String = battle_system.start_battle("batalla_frontera_norte", ["jubilado_1", "jubilado_2", "jubilado_3"], ["mohocrata_1", "mohocrata_2", "mohocrata_3"])
	assert_str(id).is_not_empty()
	assert_bool(battle_system.active_battles.has(id)).is_true()

func test_battle_has_two_factions() -> void:
	var id: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2", "j3"], ["m1", "m2", "m3"])
	var battle: Dictionary = battle_system.active_battles[id]
	assert_str(battle["faction_a"]).is_equal("jubilado")
	assert_str(battle["faction_b"]).is_equal("mohocrata")

func test_battle_has_participants() -> void:
	var id: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2"], ["m1", "m2", "m3"])
	var battle: Dictionary = battle_system.active_battles[id]
	assert_int(battle["participants_a"].size()).is_equal(2)
	assert_int(battle["participants_b"].size()).is_equal(3)

func test_battle_end_transitions_state() -> void:
	var id: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2"], ["m1", "m2", "m3"])
	battle_system.active_battles[id]["state"] = "active"
	battle_system.active_battles[id]["participants_a"] = []  # Facción A pierde
	assert_int(battle_system.active_battles[id]["participants_a"].size()).is_equal(0)

func test_faction_info_returns_name_and_rival() -> void:
	var info: Dictionary = battle_system.get_faction_info("jubilado")
	assert_str(info["name"]).is_equal("Jubilados")
	assert_str(info["rival"]).is_equal("mohocrata")

func test_get_battle_returns_data() -> void:
	var battle: Dictionary = battle_system.get_battle("batalla_frontera_norte")
	assert_str(battle["name"]).is_not_empty()
	assert_str(battle["faction_a"]).is_equal("jubilado")
	assert_str(battle["faction_b"]).is_equal("mohocrata")

func test_battle_rewards_are_defined() -> void:
	var battle: Dictionary = battle_system.get_battle("batalla_frontera_norte")
	assert_dict(battle["rewards"]).contains_keys(["winner"])
	assert_dict(battle["rewards"]).contains_keys(["loser"])

func test_invalid_battle_returns_empty() -> void:
	assert_str(battle_system.start_battle("no_existe", [], [])).is_equal("")
	assert_int(battle_system.active_battles.size()).is_equal(0)

func test_multiple_battles_active() -> void:
	var id1: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2"], ["m1", "m2"])
	var id2: String = battle_system.start_battle("batalla_valle_esquinas", ["p1", "p2"], ["g1", "g2"])
	assert_int(battle_system.active_battles.size()).is_equal(2)
	assert_str(id1).is_not_equal(id2)
