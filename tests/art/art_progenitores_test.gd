extends GdUnitTestSuite
## Arte de los 15 progenitores, cinco vistas cada uno, dibujado con las reglas del
## protagonista (ADR 0087): tamaño, transparencia, contenido y registro de origen.

const CARPETA: String = "res://art/shared/progenitores/"
const ORIGEN: String = "res://art/shared/progenitores/ORIGEN.md"
const DATOS: String = "res://data/world/progenitors.json"
const SUFIJOS: Array[String] = ["", "_se", "_e", "_ne", "_n"]
const ANCHO: int = 256
const ALTO: int = 280


func _progenitores() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(DATOS)) as Dictionary


func _ruta(identificador: String, sufijo: String) -> String:
	return CARPETA + identificador + sufijo + ".svg"


func test_cada_progenitor_tiene_sus_cinco_vistas() -> void:
	var total: int = 0
	for identificador: String in _progenitores():
		var rutas: Array[String] = []
		for sufijo: String in SUFIJOS:
			var ruta: String = _ruta(identificador, sufijo)
			assert_bool(ResourceLoader.exists(ruta)).is_true()
			rutas.append(ruta)
			total += 1
		## Cinco vistas distintas: no se reutiliza la base para las diagonales.
		var unicas: Dictionary = {}
		for ruta: String in rutas:
			unicas[ruta] = true
		assert_int(unicas.size()).is_equal(SUFIJOS.size())
	assert_int(total).is_equal(75)


func test_todas_las_vistas_cargan_al_tamano_y_con_transparencia() -> void:
	for identificador: String in _progenitores():
		for sufijo: String in SUFIJOS:
			var tex: Texture2D = load(_ruta(identificador, sufijo)) as Texture2D
			assert_object(tex).is_not_null()
			assert_int(int(tex.get_size().x)).is_equal(ANCHO)
			assert_int(int(tex.get_size().y)).is_equal(ALTO)
			var imagen: Image = tex.get_image()
			assert_int(imagen.get_width()).is_equal(ANCHO)
			assert_int(imagen.get_height()).is_equal(ALTO)
			var opacos: int = 0
			var transparentes: int = 0
			for x: int in range(0, ANCHO, 16):
				for y: int in range(0, ALTO, 16):
					var alfa: float = imagen.get_pixel(x, y).a
					if alfa > 0.8:
						opacos += 1
					elif alfa < 0.1:
						transparentes += 1
			assert_int(opacos).is_greater(5)
			assert_int(transparentes).is_greater(5)


func test_el_svg_es_dibujo_propio_sin_raster_ni_texto() -> void:
	for identificador: String in _progenitores():
		for sufijo: String in SUFIJOS:
			var texto: String = FileAccess.get_file_as_string(_ruta(identificador, sufijo))
			assert_bool(texto.contains('viewBox="0 0 512 560"')).is_true()
			assert_bool(texto.contains('width="256" height="280"')).is_true()
			assert_bool(texto.contains("<polygon")).is_true()
			for prohibido: String in ["base64", "<image", "<text", "<filter"]:
				assert_bool(texto.contains(prohibido)).override_failure_message(
					"%s%s lleva %s" % [identificador, sufijo, prohibido]
				).is_false()


## El contorno de lo que los hace familia usa la tinta del protagonista.
func test_comparten_la_tinta_del_protagonista() -> void:
	for identificador: String in _progenitores():
		var texto: String = FileAccess.get_file_as_string(_ruta(identificador, ""))
		assert_int(texto.count('stroke="#120a1e"')).override_failure_message(
			identificador
		).is_greater(25)


func test_nada_se_sale_del_lienzo() -> void:
	for identificador: String in _progenitores():
		for sufijo: String in SUFIJOS:
			var imagen: Image = (load(_ruta(identificador, sufijo)) as Texture2D).get_image()
			var dentro: Rect2i = imagen.get_used_rect()
			assert_bool(dentro.position.x > 0 and dentro.position.y > 0) \
				.override_failure_message(identificador + sufijo).is_true()
			assert_bool(dentro.end.x < ANCHO and dentro.end.y < ALTO) \
				.override_failure_message(identificador + sufijo).is_true()


func test_cada_vista_es_un_dibujo_distinto() -> void:
	var vistos: Dictionary = {}
	for identificador: String in _progenitores():
		for sufijo: String in SUFIJOS:
			vistos[FileAccess.get_file_as_string(_ruta(identificador, sufijo)).hash()] = true
	assert_int(vistos.size()).is_equal(75)


func test_ORIGEN_registra_las_75_vistas() -> void:
	var texto: String = FileAccess.get_file_as_string(ORIGEN)
	var filas: Array[String] = []
	for linea: String in texto.split("\n"):
		var limpia: String = linea.strip_edges()
		if limpia.begins_with("| `"):
			filas.append(limpia)
	assert_int(filas.size()).is_equal(75)
	var registradas: Dictionary = {}
	for fila: String in filas:
		var columnas: PackedStringArray = fila.split("|")
		assert_int(columnas.size()).is_greater_equal(5)
		if columnas.size() < 5:
			continue
		var archivo: String = columnas[1].strip_edges().replace("`", "")
		var modelo: String = columnas[3].strip_edges().replace("`", "")
		var referencia: String = columnas[4].strip_edges()
		assert_str(archivo).is_not_empty()
		assert_str(modelo).is_not_empty()
		assert_str(referencia).is_not_empty()
		assert_bool(registradas.has(archivo)).is_false()
		registradas[archivo] = true
	var esperadas: Array[String] = []
	for identificador: String in _progenitores():
		for sufijo: String in SUFIJOS:
			esperadas.append(identificador + sufijo + ".svg")
	assert_int(esperadas.size()).is_equal(75)
	for nombre: String in esperadas:
		assert_bool(registradas.has(nombre)).override_failure_message(
			"Falta en ORIGEN.md: " + nombre
		).is_true()
	var huerfanas: Array[String] = []
	for nombre: String in registradas:
		if not esperadas.has(nombre):
			huerfanas.append(nombre)
	assert_array(huerfanas).is_empty()


func test_la_ruta_de_arte_sigue_siendo_la_que_usa_guardvisual() -> void:
	for identificador: String in _progenitores():
		var datos: Dictionary = _progenitores()[identificador] as Dictionary
		assert_str(str(datos["art"])).is_equal("progenitores/" + identificador)


## Decisión del director (28-dic): un 15 % más altos que el protagonista, sin contar la cola.
func test_miden_un_quince_por_ciento_mas_que_el_protagonista() -> void:
	var datos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ProtagonistArt.DATA_PATH))
	var arriba: float = 0.0
	var abajo: float = 0.0
	var piezas: Dictionary = datos["views"][ProtagonistArt.SILHOUETTE_VIEW]["parts"]
	for pieza: Dictionary in piezas.values():
		for trazo: Dictionary in pieza["shapes"]:
			for punto: Array in trazo.get("p", []):
				arriba = minf(arriba, float(punto[1]))
				abajo = maxf(abajo, float(punto[1]))
	var protagonista: float = (abajo - arriba) * ProtagonistArt.ART_SCALE
	for identificador: String in _progenitores():
		var imagen: Image = (load(_ruta(identificador, "")) as Texture2D).get_image()
		var alto: float = ALTO * GuardVisual.ART_FEET - imagen.get_used_rect().position.y
		alto *= GuardVisual.ART_HEIGHT * ProgenitorCatalog.VISUAL_SCALE / ALTO
		assert_float(alto / protagonista).override_failure_message(identificador) \
			.is_equal_approx(1.15, 0.03)
