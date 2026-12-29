extends GdUnitTestSuite
## Identidad visual de las 24 zonas (ADR 0044): suelo y tinte. Comprueba los datos y la escena sin depender del renders.

const ZONES_PATH: String = "res://data/zones/"
func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}


func _zone_ids() -> Array[String]:
	var result: Array[String] = []
	var directory: DirAccess = DirAccess.open(ZONES_PATH)
	assert_object(directory).is_not_null()
	for file_name: String in directory.get_files():
		if file_name.ends_with(".json"):
			result.append(file_name.trim_suffix(".json"))
	result.sort()
	return result


## Las 24 zonas tienen bioma, y tinte declarados.
func test_all_zones_have_declared_floor() -> void:
	var ids: Array[String] = _zone_ids()
	assert_int(ids.size()).is_equal(24)
	for id: String in ids:
		assert_bool(ZoneBase.FLOOR_ART_BY_ZONE.has(id)).is_true().override_failure_message(
			"%s no tiene suelo declarado" % id)
		var art: Array = ZoneBase.FLOOR_ART_BY_ZONE[id]
		assert_bool(ZoneBase.FLOOR_TEXTURES.has(str(art[0]))).is_true(
			).override_failure_message("%s usa un bioma sin textura" % id)
		assert_bool(art[1] is Color).is_true()
