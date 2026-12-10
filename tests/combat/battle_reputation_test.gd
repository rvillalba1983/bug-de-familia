extends GdUnitTestSuite
## Pruebas del sistema de reputación de facciones.

var battle_system: BattleSystem = null
var _cambios_rep: Array = []

func _on_reputation_changed(faction: String, amount: int) -> void:
	_cambios_rep.append(amount)

func before_test() -> void:
	TestSupport.reset_session()
	_cambios_rep.clear()
	battle_system = BattleSystem.new()
	battle_system.load_battles()
	battle_system.initialize_reputation()
	add_child(battle_system)
	battle_system._ready()

func after_test() -> void:
	if battle_system != null:
		battle_system.queue_free()

func test_reputation_initialization() -> void:
	assert_int(battle_system.get_reputation("jubilado")).is_equal(0)
	assert_int(battle_system.get_reputation("mohocrata")).is_equal(0)
	assert_int(battle_system.get_reputation("plegado")).is_equal(0)

func test_reputation_change() -> void:
	var initial: int = battle_system.get_reputation("jubilado")
	battle_system.change_reputation("jubilado", 5)
	assert_int(battle_system.get_reputation("jubilado")).is_equal(initial + 5)
	battle_system.change_reputation("jubilado", -2)
	assert_int(battle_system.get_reputation("jubilado")).is_equal(initial + 3)

func test_reputation_cannot_go_below_zero() -> void:
	battle_system.change_reputation("mohocrata", -10)
	assert_int(battle_system.get_reputation("mohocrata")).is_equal(0)

func test_reputation_changed_signal() -> void:
	battle_system.reputation_changed.connect(_on_reputation_changed)
	battle_system.change_reputation("eco", 3)
	var changed: int = 0
	for amount in _cambios_rep:
		changed += amount
	assert_int(changed).is_equal(3)

func test_battle_reputation_on_victory() -> void:
	var battle_id: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2"], ["m1", "m2", "m3"])
	battle_system.active_battles[battle_id]["state"] = "active"
	# Simular victoria de la facción b
	battle_system.end_battle(battle_id, "faction_b")
	assert_int(battle_system.get_reputation("mohocrata")).is_equal(5)  # ganadora: +5
	assert_int(battle_system.get_reputation("jubilado")).is_equal(0)  # perdedora: -2 con suelo en 0

func test_multiple_battles_reputation() -> void:
	# Primera batalla: jubilados vs mohócratas, jubilados ganan
	var battle_id1: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2"], ["m1", "m2"])
	battle_system.active_battles[battle_id1]["state"] = "active"
	battle_system.end_battle(battle_id1, "faction_a")  # jubilados ganan
	assert_int(battle_system.get_reputation("jubilado")).is_equal(5)
	assert_int(battle_system.get_reputation("mohocrata")).is_equal(0)
	
	# Segunda batalla: mohócratas vs plegados, mohócratas ganan
	var battle_id2: String = battle_system.start_battle("batalla_valle_esquinas", ["m3", "m4"], ["p1", "p2"])
	battle_system.active_battles[battle_id2]["state"] = "active"
	battle_system.end_battle(battle_id2, "faction_b")  # mohócratas ganan
	# En valle_esquinas las facciones son plegado (a) vs grux (b): gana grux.
	assert_int(battle_system.get_reputation("grux")).is_equal(5)  # ganadora b: +5
	assert_int(battle_system.get_reputation("plegado")).is_equal(0)  # perdedora: -2 con suelo en 0
	assert_int(battle_system.get_reputation("mohocrata")).is_equal(0)  # no participa en esta batalla
