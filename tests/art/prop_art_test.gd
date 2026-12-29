extends GdUnitTestSuite
## Todos los objetos tienen dibujo propio y un tamaño en proporción a los vecinos (ADR 0117).

const PERSON: float = 38.5
## Lo que en la vida real es más alto que una persona.
const TALL: Array[String] = ["antena", "mirador", "quiosco", "altar", "cartel_busca", "toldo", "nevera_que_te_juzga_por_lo_que_comes",
	"reloj_pie", "escalera_biblioteca", "senal_confusa", "semaforo", "garita", "bocina", "banderin_cumbre", "silla_dentista", "cepillo_gigante",
	"diapason", "gong", "farol", "grua_iman", "tanque_probeta", "torre_servidores"]
const SMALLEST: float = 17.0


func test_every_drawing_named_in_the_data_exists() -> void:
	for folder: String in ["res://data/zones/", "res://data/investigation/"]:
		for file: String in DirAccess.get_files_at(folder):
			_check_names(DataFile.load_dictionary(folder + file), file)


func _check_names(value: Variant, file: String) -> void:
	if value is Array:
		for entry: Variant in value:
			_check_names(entry, file)
	elif value is Dictionary:
		for key: Variant in value:
			if str(key) in ["art", "prop"] and not value[key] is Dictionary:
				var art: String = str(value[key][0] if value[key] is Array else value[key])
				var path: String = art if art.begins_with("res://") else PropArt.FOLDER + art + ".svg"
				assert_bool(PropArt.BY_ID.has(art) or ResourceLoader.exists(path)).override_failure_message("%s: falta «%s»" % [file, art]).is_true()
			_check_names(value[key], file)


func test_no_object_is_bigger_than_it_should_next_to_a_person() -> void:
	for file: String in DirAccess.get_files_at(PropArt.FOLDER):
		if not file.ends_with(".svg.import") or file.begins_with(RarePieces.ITEM_PREFIX):
			continue
		var art: String = file.trim_suffix(".svg.import")
		var tall: float = PropArt.size_of([art]).y
		assert_float(tall).override_failure_message("%s mide %.1f" % [art, tall]).is_between(
			SMALLEST, PERSON * (2.6 if TALL.has(art) else 1.3))


func test_the_size_in_the_data_does_not_change_an_object() -> void:
	assert_vector(PropArt.size_of(["placa", 480, 480])).is_equal(PropArt.size_of(["placa"]))
	assert_vector(PropArt.size_of(["res://art/shared/grux.svg", 77, 77])).is_equal(Vector2.ONE * 77.0 * CharacterScale.value)
