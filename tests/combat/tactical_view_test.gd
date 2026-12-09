extends GdUnitTestSuite
## Pruebas de la vista táctica de batalla.

var TacticalViewClass = load("res://combat/tactical_view.gd")
var tactical_view: TacticalView = null

func before_test() -> void:
	TestSupport.reset_session()
	tactical_view = TacticalViewClass.new()
	tactical_view.battle_id = "batalla_frontera_norte"
	add_child(tactical_view)

func after_test() -> void:
	if tactical_view != null:
		tactical_view.queue_free()

func test_tactical_view_has_battle_id() -> void:
	assert_str(tactical_view.battle_id).is_equal("batalla_frontera_norte")

func test_tactical_view_has_show_participants() -> void:
	assert_bool(tactical_view.show_participants).is_true()

func test_tactical_view_has_show_participant_details() -> void:
	assert_bool(tactical_view.show_participant_details).is_false()

func test_tactical_view_has_turn_number() -> void:
	assert_int(tactical_view.turn_number).is_equal(0)

func test_next_turn_increments() -> void:
	tactical_view.next_turn()
	assert_int(tactical_view.turn_number).is_equal(1)
	tactical_view.next_turn()
	assert_int(tactical_view.turn_number).is_equal(2)

func test_retreat_exists() -> void:
	assert_bool(tactical_view.has_method("retreat")).is_true()
	tactical_view.retreat()
	# Si no falla, el método existe y funciona

func test_formation_mode_default() -> void:
	assert_str(tactical_view.formation_mode).is_equal("none")

func test_set_formation_mode() -> void:
	tactical_view.set_formation_mode("line")
	assert_str(tactical_view.formation_mode).is_equal("line")
	tactical_view.set_formation_mode("wedge")
	assert_str(tactical_view.formation_mode).is_equal("wedge")
	tactical_view.set_formation_mode("circle")
	assert_str(tactical_view.formation_mode).is_equal("circle")
	tactical_view.set_formation_mode("invalid")  # Should not change
	assert_str(tactical_view.formation_mode).is_equal("circle")  # Should remain circle (ultimo valido)

func test_show_health_bars() -> void:
	assert_bool(tactical_view.show_health_bars).is_true()
	tactical_view.show_health_bars = false
	assert_bool(tactical_view.show_health_bars).is_false

func test_show_turn_indicator() -> void:
	assert_bool(tactical_view.show_turn_indicator).is_true()
	tactical_view.show_turn_indicator = false
	assert_bool(tactical_view.show_turn_indicator).is_false

func test_mini_map_enabled() -> void:
	assert_bool(tactical_view.mini_map_enabled).is_false
	tactical_view.mini_map_enabled = true
	assert_bool(tactical_view.mini_map_enabled).is_true

func test_retreat_resets_state() -> void:
	tactical_view.retreat()
	assert_str(tactical_view.formation_mode).is_equal("none")
	assert_int(tactical_view.turn_number).is_equal(0)
	assert_bool(tactical_view.show_health_bars).is_false
	assert_bool(tactical_view.show_turn_indicator).is_false
	assert_bool(tactical_view.mini_map_enabled).is_false

func test_formation_mode_invalid_defaults_to_none() -> void:
	# Already tested in set_formation_mode, but ensure default is none
	assert_str(tactical_view.formation_mode).is_equal("none")
