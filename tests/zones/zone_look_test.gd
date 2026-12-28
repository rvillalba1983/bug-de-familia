extends GdUnitTestSuite
## Aspecto de las 24 zonas (ADR 0058): decoración, sombras, halos, tono por hora y filtro.


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _mount(id: String) -> ZoneBase:
	var own: String = "res://scenes/%s/%s_zone.tscn" % [id, id]
	var scene: String = own if ResourceLoader.exists(own) else "res://scenes/zones/zone.tscn"
	var zone: ZoneBase = (load(scene) as PackedScene).instantiate()
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	return zone


func _meshes_in(node: Node) -> int:
	return node.find_children("*", "MeshInstance2D", true, false).size()


func test_every_zone_has_decor_shadows_and_lights() -> void:
	for file: String in DirAccess.get_files_at("res://data/zones"):
		var id: String = file.get_basename()
		var zone: ZoneBase = await _mount(id)
		var note: String = "Zona %s" % id
		assert_int(_meshes_in(zone.decor)).override_failure_message(note).is_greater(4)
		assert_int(_meshes_in(zone.decor.shadows)).override_failure_message(note).is_greater(0)
		assert_int(_meshes_in(zone.atmosphere)).override_failure_message(note).is_greater(0)
		assert_object(zone.screen_filter).override_failure_message(note).is_not_null()
		zone.free()


func test_decor_does_not_touch_the_game_rng_and_repeats() -> void:
	var first: ZoneBase = await _mount("poligono")
	var state: int = first.rng.state
	var lights: Array[Dictionary] = first.decor.lights.duplicate()
	first.free()
	var second: ZoneBase = await _mount("poligono")
	assert_int(second.rng.state).is_equal(state)
	assert_array(second.decor.lights).is_equal(lights)
	second.free()


func test_glowing_decor_stays_away_from_things_to_use() -> void:
	var zone: ZoneBase = await _mount("poligono")
	var points: Array[Vector2] = zone._decor_clear_points()
	assert_int(points.size()).is_greater(6)
	for mine: Variant in zone.zone_hazards.mines.values():
		assert_array(points).contains([(mine as Node2D).position])
	for light: Dictionary in zone.decor.lights:
		var in_block: bool = zone.shape_blocks().any(func(block: Rect2) -> bool: return block.has_point(light["at"]))
		if in_block:
			continue
		for point: Vector2 in points:
			## Los halos de las setas se centran 10 u por encima de su pie.
			assert_float(point.distance_to(light["at"])).is_greater(ZoneDecor.CLEAR_RADIUS - 11.0)
	zone.free()


func test_night_shows_halos_and_softens_shadows() -> void:
	WorldCalendar.forced_local_unix = 1798329600 + 12 * 3600
	var zone: ZoneBase = await _mount("el_enchufe")
	assert_bool(zone.atmosphere._halos.visible).is_false()
	assert_float(zone.decor.shadows.modulate.a).is_equal(1.0)
	WorldCalendar.forced_local_unix = 1798329600 + 23 * 3600
	zone.atmosphere._apply_hour()
	assert_bool(zone.atmosphere._halos.visible).is_true()
	assert_float(zone.decor.shadows.modulate.a).is_less(0.5)
	assert_bool(zone.atmosphere.is_night()).is_equal(zone.is_night())
	zone.free()


func test_hour_color_is_night_exactly_when_rules_say_so() -> void:
	for hour: float in [21.0, 23.5, 0.0, 3.0, 7.0]:
		assert_bool(ZoneAtmosphere.color_at(hour).is_equal_approx(ZoneAtmosphere.NIGHT_COLOR)).is_true()
	assert_bool(ZoneAtmosphere.color_at(12.0).is_equal_approx(Color.WHITE)).is_true()
	assert_float(ZoneAtmosphere.color_at(19.5).b).is_less(ZoneAtmosphere.color_at(19.5).r)


func test_joined_shadows_do_not_overlap() -> void:
	var decor: ZoneDecor = auto_free(ZoneDecor.new())
	decor.cast_shadows([
		{"footprint": Rect2(0.0, 0.0, 200.0, 40.0), "height": 90.0},
		{"footprint": Rect2(120.0, 0.0, 200.0, 40.0), "height": 90.0},
	] as Array[Dictionary])
	var area: float = 0.0
	for child: Node in decor.shadows.get_children():
		var faces: PackedVector3Array = (child as MeshInstance2D).mesh.get_faces()
		for index: int in range(0, faces.size(), 3):
			area += absf((faces[index + 1] - faces[index]).cross(faces[index + 2] - faces[index]).z) * 0.5
	var joined: Array[PackedVector2Array] = Geometry2D.merge_polygons(
		LongShadow.outline(Rect2(0.0, 0.0, 200.0, 40.0), 90.0), LongShadow.outline(Rect2(120.0, 0.0, 200.0, 40.0), 90.0)
	)
	var points: PackedVector2Array = joined[0]
	var expected: float = 0.0
	for index: int in range(points.size()):
		expected += points[index].cross(points[(index + 1) % points.size()]) * 0.5
	assert_float(area).is_equal_approx(absf(expected), 5.0)


func test_robot_eyes_glow_only_when_seen_from_the_front() -> void:
	var zone: ZoneBase = await _mount("el_enchufe")
	var robot: Guard = zone.add_citizen("prueba", "jubilado", Vector2(2000.0, 1900.0), Rect2(1900.0, 1800.0, 200.0, 200.0))
	robot.detector.facing_angle = PI * 0.5
	assert_bool(EyeGlow.eye_of(robot) != null).is_true()
	robot.detector.facing_angle = 0.0
	var right: Vector2 = EyeGlow.eye_of(robot)
	robot.detector.facing_angle = PI
	assert_float((EyeGlow.eye_of(robot) as Vector2).x).is_equal_approx(-right.x, 0.01)
	robot.detector.facing_angle = -PI * 0.5
	assert_bool(EyeGlow.eye_of(robot) == null).is_true()
	zone.free()


func test_full_screen_filter_only_works_in_pause_or_high_contrast() -> void:
	var filter: ScreenFilter = auto_free(ScreenFilter.new())
	add_child(filter)
	assert_bool(filter._rect.visible).is_false()
	assert_bool(filter._vignette.visible).is_true()
	filter._set_strength(1.0)
	assert_bool(filter._rect.visible).is_true()
	filter._set_strength(0.0)
	assert_bool(filter._rect.visible).is_false()
	GameSettings.high_contrast = true
	filter.apply_settings()
	assert_bool(filter._rect.visible).is_true()
