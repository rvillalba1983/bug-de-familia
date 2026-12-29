extends GdUnitTestSuite
## Sucesos extraordinarios (ADR 0105).

var manager: ZoneManager
var zone: ZoneBase
var odd: ZonePhenomena


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800
	_enter("gran_cruce")


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _enter(id: String) -> void:
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	manager.start(id)
	manager.set_process(false)
	zone = manager.current_zone
	odd = zone.zone_phenomena
	odd.set_physics_process(false)
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _relations() -> float:
	var total: float = 0.0
	for value: float in zone.live_world.sim.relations.values.values():
		total += value
	return total


func test_every_phenomenon_starts_and_leaves_no_trace_behind() -> void:
	var someone: Guard = zone.live_world.citizens.values()[0]
	var hearing: float = someone.hearing
	var view: float = someone.detector.view_range
	for entry: Dictionary in odd._data["phenomena"]:
		assert_bool(odd.start(entry["id"])).override_failure_message(entry["id"]).is_true()
		assert_bool(zone.live_world.is_open(odd.origin.global_position)).is_true()
		assert_str(zone.live_world.sim.truth.records[-1]["x"]).is_equal(entry["report"])
		for second: int in range(12):
			odd._physics_process(1.0)
		odd.fix()
		assert_bool(odd.is_running()).is_false()
		assert_float(someone.hearing).is_equal(hearing)
		assert_float(someone.detector.view_range).is_equal_approx(view, 0.01)
		assert_float(someone.odd_speed).is_equal(1.0)
		assert_float(zone.player.odd_speed).is_equal(1.0)
	assert_array(manager.oddities[ZonePhenomena.SEEN]).has_size(6)


func test_finding_the_cause_unites_and_ignoring_it_divides() -> void:
	var before: float = _relations()
	odd.start("gravedad_floja")
	odd.origin.activate()
	assert_bool(odd.is_running()).is_false()
	assert_float(_relations()).is_equal(before + ZonePhenomena.FIXED_RELATION)
	odd.start("gravedad_pesada")
	odd._physics_process(ZonePhenomena.LENGTH + 1.0)
	assert_bool(odd.is_running()).is_false()
	assert_float(_relations()).is_equal(before + ZonePhenomena.FIXED_RELATION + ZonePhenomena.BLAME_RELATION)


func test_under_the_nuts_nobody_hears() -> void:
	odd.start("lluvia_de_tuercas")
	odd._physics_process(0.1)
	for enemy: Guard in zone.guards():
		assert_float(enemy.hearing).is_equal(0.0)


func test_time_goes_back_for_everyone_but_you() -> void:
	odd.start("tiempo_a_tirones")
	var id: String = zone.live_world.citizens_near(zone.player.global_position)[0]
	var someone: Guard = zone.live_world.citizens[id]
	var there: Vector2 = someone.global_position
	odd._remember(1.0)
	someone.global_position += Vector2(200.0, 0.0)
	odd._rewind()
	assert_vector(someone.global_position).is_equal(there)


func test_all_appear_before_any_repeats() -> void:
	var seen: Array = []
	for turn: int in range(6):
		var id: String = odd._next_id()
		assert_array(seen).not_contains([id])
		seen.append(id)
		odd.start(id)
		odd.fix()


func test_it_breaks_in_every_zone() -> void:
	for id: String in ["cumbre", "despliegue_cero", "canon", "taller", "ultima_ruta"]:
		_enter(id)
		assert_bool(odd.start("luz_espesa")).override_failure_message(id).is_true()
