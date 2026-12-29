extends GdUnitTestSuite
## Los objetos graciosos (P-23) salen en las zonas, y ningún objeto queda dentro de un edificio (ADR 0100).

const BASE_MATERIALS: Array[String] = [
	"nanoacero", "cristal_plasma", "gel_memoria", "fibra_fotonica", "aleacion_magnetica",
	"bioceramica", "antimateria", "madera_cuantica", "restos",
]


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func test_every_funny_object_is_in_some_zone_with_its_own_art() -> void:
	var placed: Array = []
	for id: String in ZoneRegistry.load_default().ids():
		for entry: Dictionary in ZoneRegistry.load_default().zone(id).list("convertibles"):
			placed.append(entry["material"])
	var materials: Dictionary = DataFile.load_dictionary("res://data/conversion/catalog.json")["materials"]
	for material: String in materials:
		if material in BASE_MATERIALS:
			continue
		assert_bool(placed.has(material)).override_failure_message("sin zona: " + material).is_true()
		assert_bool(ResourceLoader.exists(PropArt.FOLDER + material + ".svg")).override_failure_message("sin dibujo: " + material).is_true()


func test_no_object_is_inside_a_building_and_all_can_be_reached() -> void:
	for id: String in ZoneRegistry.load_default().ids():
		var first_city: bool = id == "despliegue_cero"
		var path: String = ZoneManager.DESPLEGUE_CERO_SCENE if first_city else "res://scenes/zones/zone.tscn"
		var zone: ZoneBase = load(path).instantiate()
		zone.set_definition(ZoneRegistry.load_default().zone(id))
		zone.world_mode = true
		add_child(zone)
		for item: Interactable in zone.items.values():
			var at: Vector2 = item.global_position
			for block: Rect2 in zone.shape_blocks():
				assert_bool(block.has_point(at)).override_failure_message(
					"%s: %s está dentro de un edificio" % [id, item.item_id]).is_false()
			var route: PackedVector2Array = zone.nav.find_path(zone.start_point(), at)
			var reached: bool = not route.is_empty() and route[-1].distance_to(at) <= Interactable.RANGE
			assert_bool(reached).override_failure_message("%s: no se llega a %s" % [id, item.item_id]).is_true()
		zone.free()
