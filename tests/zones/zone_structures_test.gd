extends GdUnitTestSuite
## Estructuras propias de cada zona en lugar de bloques oscuros (ADR 0108).

const DIR: String = "res://data/zones/"
## Lo que puede asomar el dibujo por cada lado de la huella sin engañar ni esconder a nadie.
const OVER_NORTH: float = 45.0
const OVER_SIDE: float = 24.0
const OVER_SOUTH: float = 14.0
const MAX_FACES: int = 60000


func _zones() -> Array[ZoneDefinition]:
	var result: Array[ZoneDefinition] = []
	for file: String in DirAccess.get_files_at(DIR):
		if file.ends_with(".json"):
			result.append(ZoneDefinition.load_from(DIR + file))
	return result


func _structure(zone: ZoneDefinition, index: int) -> ZoneStructure:
	var structure: ZoneStructure = auto_free(ZoneStructure.new())
	structure.setup(zone.shape_blocks()[index], zone.id, index)
	return structure


func test_every_zone_with_blocks_has_its_own_structures() -> void:
	var seen: int = 0
	for zone: ZoneDefinition in _zones():
		if zone.shape_blocks().is_empty():
			continue
		seen += 1
		assert_bool(ZoneStructure.MAKERS.has(zone.id)).override_failure_message(zone.id).is_true()
	assert_int(seen).is_equal(ZoneStructure.MAKERS.size())


func test_drawings_stay_on_their_footprint() -> void:
	for zone: ZoneDefinition in _zones():
		var faces: int = 0
		for index: int in range(zone.shape_blocks().size()):
			var structure: ZoneStructure = _structure(zone, index)
			var size: Vector2 = structure.footprint.size
			var drawn: Rect2 = structure.model.drawn_bounds()
			var note: String = "%s %s dibuja %s" % [zone.id, structure.footprint, drawn]
			assert_float(drawn.position.y).override_failure_message(note).is_greater(-OVER_NORTH)
			assert_float(drawn.position.x).override_failure_message(note).is_greater(-OVER_SIDE)
			assert_float(drawn.end.x).override_failure_message(note).is_less(size.x + OVER_SIDE)
			assert_float(drawn.end.y).override_failure_message(note).is_less(size.y + OVER_SOUTH)
			## Que llene su sitio: si no, se choca con algo que no se ve.
			assert_float(drawn.size.x).override_failure_message(note).is_greater(size.x * 0.85)
			assert_float(drawn.size.y).override_failure_message(note).is_greater(size.y * 0.85)
			faces += structure.model.face_count()
		assert_int(faces).override_failure_message(zone.id).is_less(MAX_FACES)


func test_same_place_gives_the_same_structure() -> void:
	var zone: ZoneDefinition = ZoneDefinition.load_from(DIR + "desguace.json")
	var first: ZoneStructure = _structure(zone, 0)
	var second: ZoneStructure = _structure(zone, 0)
	assert_int(first.model.face_count()).is_equal(second.model.face_count())
	assert_that(first.model.drawn_bounds()).is_equal(second.model.drawn_bounds())


func test_model_gives_volume_in_third_person() -> void:
	var zone: ZoneDefinition = ZoneDefinition.load_from(DIR + "gran_mercado.json")
	var structure: ZoneStructure = _structure(zone, 0)
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	structure.model.build_3d(tool, structure.footprint.position, structure.rise())
	var bounds: AABB = tool.commit().get_aabb()
	assert_float(bounds.size.y).is_greater(80.0)
	assert_float(bounds.get_center().x).is_equal_approx(structure.footprint.get_center().x, 30.0)


func test_zone_mounts_one_structure_per_block() -> void:
	var zone: ZoneBase = (load("res://scenes/zones/zone.tscn") as PackedScene).instantiate()
	zone.set_definition(ZoneDefinition.load_from(DIR + "colmena.json"))
	add_child(zone)
	var found: Array[Rect2] = []
	for node: Node in zone.actors.get_children():
		if node is ZoneStructure:
			found.append((node as ZoneStructure).footprint)
	assert_array(found).contains_exactly(zone.shape_blocks())
	zone.free()
