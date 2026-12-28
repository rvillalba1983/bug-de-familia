extends GdUnitTestSuite
## Gestor multi-zona: niveles, transiciones, viaje rápido y persistencia.

class StubZone extends ZoneBase:
	var _mounted: int = 0

	func _ready() -> void:
		_mounted += 1
	func _physics_process(_delta: float) -> void:
		pass

	func snapshot() -> Dictionary:
		var data: Dictionary = LevelSaveState.fresh(start_point(), Sandbox.forced_seed, Sandbox.default_body())
		data["world"] = {}
		return data

	func population_counts() -> Dictionary:
		return {}

	func after_enter(_from_zone: String) -> void:
		pass

	func freeze_player(_frozen: bool) -> void:
		pass

	func is_in_combat() -> bool:
		return false


var manager: ZoneManager
var host: Node2D


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	host = auto_free(Node2D.new())
	add_child(host)
	manager = ZoneManager.new()
	manager.setup(host)
	manager.zone_factory = func(_id: String) -> ZoneBase: return StubZone.new()
	manager.min_transition = 0.0
	add_child(manager)
	assert_bool(manager.start("despliegue_cero")).is_true()


func after_test() -> void:
	get_tree().paused = false


func test_levels_by_hops_from_despliegue_cero() -> void:
	assert_int(manager.level_of("despliegue_cero")).is_equal(ZoneRecord.Level.FULL)
	assert_int(manager.level_of("cumbre")).is_equal(ZoneRecord.Level.SIMPLIFIED)
	assert_int(manager.level_of("cementerio")).is_equal(ZoneRecord.Level.STATISTICAL)


func test_transition_moves_to_destination() -> void:
	assert_bool(manager.enter("el_enchufe")).is_true()
	assert_str(manager.current_id).is_equal("el_enchufe")
	assert_int(manager.level_of("el_enchufe")).is_equal(ZoneRecord.Level.FULL)
	assert_int(manager.level_of("despliegue_cero")).is_equal(ZoneRecord.Level.SIMPLIFIED)


func test_minimum_transition_waits_five_seconds() -> void:
	manager.min_transition = ZoneManager.MIN_TRANSITION
	manager.enter("cumbre")
	assert_str(manager.current_id).is_equal("despliegue_cero")
	assert_bool(manager.loading).is_true()
	manager._process(4.9)
	assert_str(manager.current_id).is_equal("despliegue_cero")
	manager._process(0.2)
	assert_str(manager.current_id).is_equal("cumbre")


func test_fast_travel_requires_visited_destination() -> void:
	manager.enter("el_enchufe")
	manager.enter("despliegue_cero")
	assert_bool(manager.can_fast_travel("el_enchufe")).is_true()
	assert_int(manager.travel_destinations().size()).is_greater(0)
	var before: float = manager.world_seconds
	assert_bool(manager.fast_travel("el_enchufe")).is_true()
	assert_str(manager.current_id).is_equal("el_enchufe")
	assert_float(manager.world_seconds - before).is_equal(ZoneManager.TRAVEL_SECONDS_PER_HOP)


func test_unknown_destination_is_not_fast_travel() -> void:
	assert_bool(manager.can_fast_travel("cumbre")).is_false()


func test_persistence_round_trip() -> void:
	manager.enter("el_enchufe")
	manager.enter("despliegue_cero")
	var second: ZoneManager = ZoneManager.new()
	var second_host: Node2D = Node2D.new()
	add_child(second_host)
	second.setup(second_host)
	second.zone_factory = func(_id: String) -> ZoneBase: return StubZone.new()
	second.min_transition = 0.0
	add_child(second)
	assert_bool(second.start("despliegue_cero")).is_true()
	assert_str(second.current_id).is_equal("despliegue_cero")
	assert_bool(second.is_known("el_enchufe")).is_true()


func test_transition_hides_loading_when_zone_fails_to_load() -> void:
	manager.zone_factory = func(_id: String) -> ZoneBase: return null
	assert_bool(manager.enter("el_enchufe")).is_true()
	assert_bool(manager.loading).is_false()


func test_statistical_zone_moves_toward_target() -> void:
	manager.enter("el_enchufe")
	manager.enter("despliegue_cero")
	var record: ZoneRecord = manager.records.get("el_enchufe") as ZoneRecord
	record.population = {"jubilado": 40, "mohocrata": 42}
	manager.enter("archivo")
	assert_int(manager.level_of("el_enchufe")).is_equal(ZoneRecord.Level.STATISTICAL)
	manager._advance_world(100.0)
	assert_int(int(record.population.get("jubilado", 0))).is_equal(44)
	assert_int(int(record.population.get("mohocrata", 0))).is_equal(44)


func test_rumored_zone_can_be_fast_travelled() -> void:
	assert_bool(manager.is_known("cumbre")).is_false()
	assert_bool(manager.can_fast_travel("cumbre")).is_false()
	assert_bool(manager.hear_about_zone("cumbre")).is_true()
	assert_bool(manager.hear_about_zone("cumbre")).is_false()
	assert_bool(manager.hear_about_zone("despliegue_cero")).is_false()
	assert_bool(manager.hear_about_zone("zona_inexistente")).is_false()
	assert_bool(manager.is_known("cumbre")).is_true()
	assert_bool(manager.can_fast_travel("cumbre")).is_true()
	var ids: Array[String] = []
	for entry: Dictionary in manager.travel_destinations():
		ids.append(str(entry["id"]))
	assert_array(ids).contains(["cumbre"])
	var start_seconds: float = manager.world_seconds
	assert_bool(manager.fast_travel("cumbre")).is_true()
	assert_str(manager.current_id).is_equal("cumbre")
	assert_float(manager.world_seconds - start_seconds).is_greater(0.0)


func test_rumor_persists_and_simulates_statistically() -> void:
	assert_bool(manager.hear_about_zone("cumbre")).is_true()
	assert_int(manager.level_of("cumbre")).is_equal(ZoneRecord.Level.STATISTICAL)
	var record: ZoneRecord = manager.records["cumbre"]
	assert_int(int(record.population.get("plegado", 0))).is_equal(80)
	assert_bool(record.world.is_empty()).is_true()
	manager._advance_world(100.0)
	assert_int(int(record.population.get("plegado", 0))).is_equal(85)
	assert_bool(record.world.is_empty()).is_true()
	assert_bool(manager.autosave()).is_true()
	var second: ZoneManager = ZoneManager.new()
	var second_host: Node2D = Node2D.new()
	add_child(second_host)
	second.setup(second_host)
	second.zone_factory = func(_id: String) -> ZoneBase: return StubZone.new()
	second.min_transition = 0.0
	add_child(second)
	assert_bool(second.start("despliegue_cero")).is_true()
	assert_bool(second.is_known("cumbre")).is_true()
	assert_bool(second.can_fast_travel("cumbre")).is_true()
	assert_int(int(second.records["cumbre"].population.get("plegado", 0))).is_equal(85)


func test_visit_supersedes_rumor() -> void:
	assert_bool(manager.hear_about_zone("cumbre")).is_true()
	assert_bool(manager.fast_travel("cumbre")).is_true()
	var record: ZoneRecord = manager.records["cumbre"]
	assert_bool(record.rumored).is_true()
	assert_bool(record.visited).is_true()
	assert_bool(manager.is_known("cumbre")).is_true()
	assert_str(manager.current_id).is_equal("cumbre")
	assert_bool(manager.hear_about_zone("cumbre")).is_false()


## P-59: cuando un grupo entra o sale de una zona conocida se emite la señal con
## los nombres legibles que necesitan los avisos de las IAs.
func test_population_migration_signal_reports_the_group() -> void:
	assert_bool(manager.hear_about_zone("cumbre")).is_true()
	var seen: Array = []
	manager.population_migrated.connect(
		func(zone_id: String, zone_name: String, species: String, species_name: String, delta: int) -> void:
			seen.append({
				"zone": zone_id, "name": zone_name, "species": species,
				"plural": species_name, "delta": delta,
			})
	)
	manager._advance_world(100.0)
	assert_int(seen.size()).is_greater(0)
	var first: Dictionary = seen[0]
	assert_str(str(first["zone"])).is_equal("cumbre")
	assert_str(str(first["name"])).is_not_empty()
	assert_str(str(first["plural"])).is_not_empty()
	assert_int(int(first["delta"])).is_greater(0)


## Un paso hundido se ve igual desde las dos zonas (ADR 0060).
func test_a_cut_passage_is_cut_from_both_sides() -> void:
	manager.enter("canon")
	manager.enter("instalacion")
	assert_bool(manager.is_passage_cut("canon", "instalacion")).is_false()
	(manager.records["canon"] as ZoneRecord).changes = {"paso_hundido": true}
	assert_bool(manager.is_passage_cut("canon", "instalacion")).is_true()
	assert_bool(manager.is_passage_cut("instalacion", "canon")).is_true()
	assert_bool(manager.is_passage_cut("canon", "cementerio")).is_false()
