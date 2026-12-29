extends GdUnitTestSuite
## Objetos de fondo propios de cada zona (ADR 0116).

const PREFIX: String = "fondo_"
## Provisional: por debajo de esto la zona vuelve a parecer vacía.
const MIN_KINDS: int = 5
const MIN_OBJECTS: int = 18
const CLEAR: float = 40.0
const SCENES: Dictionary = {
	"taller": "res://scenes/zones/zone.tscn",
	"despliegue_cero": "res://scenes/despliegue_cero/despliegue_cero_zone.tscn",
}


func _background(zone: ZoneDefinition) -> Array:
	return zone.list("props").filter(func(prop: Dictionary) -> bool: return str(prop["at"]).begins_with(PREFIX))


func test_every_zone_has_its_own_mix() -> void:
	var registry: ZoneRegistry = ZoneRegistry.load_default()
	var seen: Dictionary = {}
	for zone_id: String in registry.ids():
		var kinds: Array = _background(registry.zone(zone_id)).map(func(prop: Dictionary) -> String: return str(prop["prop"]))
		var total: int = 0
		for prop: Dictionary in _background(registry.zone(zone_id)):
			total += registry.zone(zone_id).points(str(prop["at"])).size()
		assert_int(kinds.size()).override_failure_message("%s: %s" % [zone_id, kinds]).is_greater_equal(MIN_KINDS)
		assert_int(total).override_failure_message("%s: %d objetos" % [zone_id, total]).is_greater_equal(MIN_OBJECTS)
		kinds.sort()
		assert_bool(seen.has(str(kinds))).override_failure_message("%s repite lo de %s" % [zone_id, seen.get(str(kinds), "")]).is_false()
		seen[str(kinds)] = zone_id
	assert_int(seen.size()).is_equal(24)


func test_nothing_lands_in_a_wall_or_on_a_door() -> void:
	var registry: ZoneRegistry = ZoneRegistry.load_default()
	for zone_id: String in registry.ids():
		var zone: ZoneDefinition = registry.zone(zone_id)
		var shape: Dictionary = DataFile.load_dictionary("res://data/zones/%s.json" % zone_id)["geometry"]
		var solids: Array = shape["walls"] + shape.get("shape_blocks", [])
		for corridor: Dictionary in shape["corridors"]:
			solids += corridor["thickets"]
		for prop: Dictionary in _background(zone):
			for at: Vector2 in zone.points(str(prop["at"])):
				for solid: Array in solids:
					var wall: Rect2 = Rect2(solid[0], solid[1], solid[2], solid[3]).grow(CLEAR)
					assert_bool(wall.has_point(at)).override_failure_message("%s: %s en %s" % [zone_id, prop["prop"], at]).is_false()
				assert_float(at.distance_to(zone.start())).is_greater(CLEAR)


func test_they_stand_in_the_zone_and_can_be_converted() -> void:
	for zone_id: String in SCENES:
		var zone: ZoneBase = auto_free(load(SCENES[zone_id]).instantiate())
		zone.set_definition(ZoneRegistry.load_default().zone(zone_id))
		add_child(zone)
		for prop: Dictionary in _background(ZoneRegistry.load_default().zone(zone_id)):
			assert_bool(zone.entities.has("%s_0" % prop["id_prefix"])).override_failure_message("%s: %s" % [zone_id, prop]).is_true()
