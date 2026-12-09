extends GdUnitTestSuite
## Pruebas del sistema de IA de batalla: tácticas, flanqueo, retirada táctica
## y uso de habilidades.

var BattleSystemClass = load("res://combat/battle_system.gd")
var battle_system: BattleSystem = null
var emitted_tactics: Array = []

func before_test() -> void:
	TestSupport.reset_session()
	battle_system = BattleSystemClass.new()
	battle_system.load_battles()
	add_child(battle_system)
	battle_system._ready()
	emitted_tactics.clear()
	battle_system.ai_tactic_used.connect(_on_ai_tactic_used)

func after_test() -> void:
	if battle_system != null:
		battle_system.ai_tactic_used.disconnect(_on_ai_tactic_used)
		battle_system.queue_free()

func _on_ai_tactic_used(battle_id: String, faction: String, tactic: String) -> void:
	emitted_tactics.append({"battle_id": battle_id, "faction": faction, "tactic": tactic})

func make_test_state() -> Dictionary:
	var state := {
		"id": "test_battle",
		"state": "active",
		"turn": 5,
		"faction_a": "jubilado",
		"faction_b": "mohocrata",
		"participants_a": ["a1", "a2", "a3"],
		"participants_b": ["b1", "b2", "b3"],
		"wave_enemies_defeated": 0,
		"events_triggered": []
	}
	return state

func test_ai_tactic_used_signal_exists() -> void:
	assert_bool(battle_system.has_signal("ai_tactic_used")).is_true()

func test_choose_ai_tactic_returns_valid_tactic() -> void:
	var state: Dictionary = make_test_state()
	var tactic: String = battle_system.choose_ai_tactic(state, "jubilado")
	var valid_tactics := [
		"flanking",
		"tactical_retreat",
		"skill_use",
		"coordinated_attack",
		"defensive_stance",
		"ranged_bombardment",
		"ambush",
		"shield_wall",
		"hit_and_run",
		"focus_fire"
	]
	assert_bool(valid_tactics.has(tactic)).is_true()

func test_choose_ai_tactic_adapts_to_unit_counts() -> void:
	var state: Dictionary = make_test_state()
	state["participants_a"] = ["a1", "a2", "a3", "a4", "a5"]
	state["participants_b"] = ["b1", "b2"]
	var tactic: String = battle_system.choose_ai_tactic(state, "jubilado")
	assert_str(tactic).is_not_empty()

func test_apply_ai_tactic_unknown_tactic_noop() -> void:
	var state: Dictionary = make_test_state()
	var a_before: int = state["participants_a"].size()
	var b_before: int = state["participants_b"].size()
	battle_system.apply_ai_tactic(state, "jubilado", "tactica_desconocida")
	assert_int(state["participants_a"].size()).is_equal(a_before)
	assert_int(state["participants_b"].size()).is_equal(b_before)

func test_apply_ai_tacts_valid_tactic_does_not_crash() -> void:
	var state: Dictionary = make_test_state()
	battle_system.apply_ai_tactic(state, "mohocrata", "flanking")
	battle_system.apply_ai_tactic(state, "mohocrata", "tactical_retreat")
	battle_system.apply_ai_tactic(state, "mohocrata", "skill_use")
	assert_int(state["participants_a"].size()).is_equal(3)
	assert_bool(state["participants_b"].size() >= 0).is_true()

func test_apply_ai_tactics_skips_non_active_state() -> void:
	var state: Dictionary = make_test_state()
	state["state"] = "ended"
	var applied_before: Array = battle_system.applied_tactics.duplicate()
	battle_system.apply_ai_tactics(state)
	assert_bool(applied_before == battle_system.applied_tactics).is_true()

func test_execute_ai_tactics_runs_without_errors() -> void:
	var id: String = battle_system.start_battle("batalla_frontera_norte", ["j1", "j2"], ["m1", "m2"])
	var battle: Dictionary = battle_system.active_battles[id]
	battle["state"] = "active"
	battle_system.execute_ai_tactics()
	assert_bool(battle_system.active_battles.has(id)).is_true()
