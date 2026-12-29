extends GdUnitTestSuite
## Caminos entre zonas (ADR 0107): sinuosos, entre maleza y con un cartel viejo al empezar.

const ZONES_PATH: String = "res://data/zones/"
const GENERIC: String = "res://scenes/zones/zone.tscn"
const FIRST_CITY: String = "res://scenes/despliegue_cero/despliegue_cero_zone.tscn"
const MIN_SWAY: float = 60.0
const MIN_THICKETS: int = 3


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}


func _definitions() -> Array[ZoneDefinition]:
	var result: Array[ZoneDefinition] = []
	for file_name: String in DirAccess.get_files_at(ZONES_PATH):
		result.append(ZoneDefinition.load_from(ZONES_PATH + file_name))
	return result


func _mount(id: String) -> ZoneBase:
	var zone: ZoneBase = auto_free(load(FIRST_CITY if id == "despliegue_cero" else GENERIC).instantiate())
	zone.set_definition(ZoneDefinition.load_from(ZONES_PATH + id + ".json"))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	return zone


func test_every_trail_winds_between_thickets() -> void:
	var definitions: Array[ZoneDefinition] = _definitions()
	assert_int(definitions.size()).is_equal(24)
	for definition: ZoneDefinition in definitions:
		for corridor: Dictionary in definition.corridors():
			var name: String = "%s hacia %s" % [definition.id, corridor["to"]]
			var is_vertical: bool = corridor["edge"] in ["north", "south"]
			var least: float = INF
			var most: float = -INF
			for point: Vector2 in corridor["trail"]:
				least = minf(least, point.x if is_vertical else point.y)
				most = maxf(most, point.x if is_vertical else point.y)
			assert_float(most - least).override_failure_message(name + ": va recto").is_greater(MIN_SWAY)
			assert_int((corridor["thickets"] as Array).size()).override_failure_message(name + ": sin maleza").is_greater_equal(MIN_THICKETS)


## Se anda por todo el camino, y la maleza y el cartel no lo tapan.
func test_every_exit_is_reached_along_its_trail() -> void:
	for definition: ZoneDefinition in _definitions():
		var zone: ZoneBase = await _mount(definition.id)
		for corridor: Dictionary in definition.corridors():
			var name: String = "%s hacia %s" % [definition.id, corridor["to"]]
			var goal: Vector2 = (corridor["rect"] as Rect2).get_center()
			var trail: PackedVector2Array = corridor["trail"]
			for index: int in range(1, trail.size() - 1):
				for point: Vector2 in [trail[index], trail[index].lerp(trail[index + 1], 0.5)]:
					assert_bool(zone.nav.is_walkable(point)).override_failure_message("%s: tapado en %s" % [name, point]).is_true()
			assert_bool(zone.nav.is_walkable(definition.entry_point(str(corridor["to"])))).is_true()
			assert_int(zone.nav.find_path(zone.start_point(), goal).size()).override_failure_message(name + ": no se llega").is_greater(0)
			for area: Rect2 in corridor["thickets"]:
				assert_bool(zone.nav.is_walkable(area.get_center())).is_false()
		zone.queue_free()
		await get_tree().process_frame


func test_the_old_sign_names_the_next_zone_and_points_to_the_trail() -> void:
	var zone: ZoneBase = await _mount("valle")
	for corridor: Dictionary in zone.zone_definition().corridors():
		var sign_post: OldSign = zone._zone_signs[corridor["to"]]
		assert_object(sign_post.get_parent()).is_same(zone.actors)
		assert_vector(sign_post.position).is_equal(corridor["sign_at"])
		assert_str(sign_post.text).is_equal(corridor["to"])
		assert_str(sign_post.note).is_equal("%d m" % corridor["distance"])
		assert_bool(zone.floor_rect().has_point(sign_post.position)).is_true()


func test_a_thicket_blocks_the_way_and_keeps_its_shape() -> void:
	var area: Rect2 = Rect2(300.0, 200.0, 110.0, 70.0)
	var first: Thicket = auto_free(Thicket.new())
	first.setup(area, "bosque")
	var second: Thicket = auto_free(Thicket.new())
	second.setup(area, "bosque")
	assert_int(first.collision_layer).is_equal(PhysicsLayers.WALLS)
	assert_vector(first.position).is_equal(Vector2(355.0, 270.0))
	assert_array(first.shape.all_points()).is_equal(second.shape.all_points())
