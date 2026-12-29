extends GdUnitTestSuite
## Casos de la fase 5: todas las zonas con caso, menos El Enchufe, que tiene el suyo.
## Cada zona recorre sus nueve caminos y sus tres finales con la misma tabla.
## Un paso es ["examine", prueba], ["talk", npc, [opciones]], ["use", objeto],
## ["crouch", objeto] o ["kill", actor].

const CASES: Dictionary = {
	"lonja": {
		"free": "dormido_libre", "goal": "bolsa_parada", "sides": ["remedios", "colmillo"],
		"ask": "¿Por qué sube", "show": "Era un jubilado", "deal": "cerráis la bolsa",
		"peace": "era un ronquido. Devolved", "truce": "Se cierra la bolsa", "blame": "Son los Grux",
		"enter": [["examine", "e_recibo"], ["talk", "portero", ["Traigo una queja"]]],
		"core_talk": [
			["talk", "remedios", ["¿Por qué sube", "Lo miraré"]], ["talk", "dormido", ["Buenos días"]],
		],
		"core_quiet": [["use", "clavija"], ["crouch", "cable_suave"]],
		"core_loud": [["talk", "dormido", ["Arrancarle"]]],
		"locked": [["dormido", "Buenos días"], ["portero", "Traigo una queja"]],
	},
	"taller": {
		"free": "robot_fuera", "goal": "ficha_resuelta", "sides": ["virtudes", "espora"],
		"ask": "¿Qué ha pasado", "show": "No estaba muerto", "deal": "«vecino» y ya",
		"peace": "está vivo", "truce": "ficha queda pendiente", "blame": "Lo han reciclado",
		"enter": [["examine", "e_pizarra"], ["talk", "portero", ["queja 215"]]],
		"core_talk": [["examine", "e_ficha"], ["talk", "armario", ["Sal. Nadie"]]],
		"core_quiet": [["use", "pieza"], ["crouch", "ofrenda"]],
		"core_loud": [["talk", "armario", ["Echar la puerta"]]],
		"locked": [["armario", "Sal. Nadie"], ["portero", "queja 215"]],
	},
	"desguace": {
		"free": "paquete", "goal": "mina_segura", "sides": ["cipriano", "zarpa"],
		"ask": "¿Qué ha pasado", "show": "La mina iba", "deal": "en depósito?",
		"peace": "no estalla. Entregadla", "truce": "Ahí se queda", "blame": "La Manada os ha",
		"enter": [["examine", "e_acta"], ["talk", "portero", ["yo tampoco existo"]]],
		"core_talk": [["examine", "e_etiquetas"], ["talk", "repartidora", ["¿Dónde firmo?"]]],
		"core_quiet": [["use", "paquete_igual"], ["crouch", "cambiazo"]],
		"core_loud": [["talk", "repartidora", ["Quitarle"]]],
		"locked": [["repartidora", "¿Dónde firmo?"], ["portero", "yo tampoco existo"]],
	},
	"atajo": {
		"free": "papeleta", "goal": "giro_abierto", "sides": ["brujula", "papeleta_moho"],
		"ask": "¿Qué pasa con", "show": "Mira la papeleta", "deal": "por turnos?",
		"peace": "La leo en voz alta", "truce": "Giro abierto", "blame": "Los hongos cerraron",
		"enter": [
			["talk", "papeleta_moho", ["¿Qué pasa con", "Lo miraré"]],
			["talk", "portero", ["Me abstengo", "También me abstengo", "Me abstengo"]],
		],
		"core_talk": [["examine", "e_acta_giro"], ["talk", "urna", ["recuento del recuento"]]],
		"core_quiet": [["use", "campanilla"], ["crouch", "ranura"]],
		"core_loud": [["talk", "urna", ["Volcar"]]],
		"locked": [["urna", "recuento del recuento"], ["portero", "Me abstengo"]],
	},
	"asamblea": {
		"free": "banco_levantado", "goal": "votacion_cerrada", "sides": ["esporina", "cartela"],
		"ask": "¿De dónde ha salido", "show": "No es un banco", "deal": "votáis de pie",
		"peace": "Dejadle votar", "truce": "nunca lo hubo", "blame": "Lo pusieron los Plegados",
		"enter": [["examine", "e_acta_banco"], ["talk", "portero", ["Tengo el turno"]]],
		"core_talk": [
			["talk", "cartela", ["¿De dónde ha salido", "Lo miraré"]], ["talk", "banco", ["saludo del acordeón"]],
		],
		"core_quiet": [["use", "palanca_aplauso"], ["crouch", "cojin"]],
		"core_loud": [["talk", "banco", ["Volcarlo"]]],
		"locked": [["banco", "saludo del acordeón"], ["portero", "Tengo el turno"]],
	},
	"archivo": {
		"free": "despertador", "goal": "expediente_cerrado", "sides": ["casimiro", "indice"],
		"ask": "¿Qué pasa con", "show": "está vacío. Sonaba", "deal": "una sola ficha?",
		"peace": "vuelva con su dueño", "truce": "Archivadlo", "blame": "Han escondido algo",
		"enter": [["use", "piedra"], ["talk", "portero", ["Toma esta piedra"]]],
		"core_talk": [["examine", "e_etiqueta_cajon"], ["talk", "cajonera", ["al revés"]]],
		"core_quiet": [["use", "aceite_guias"], ["crouch", "cajon_bajo"]],
		"core_loud": [["talk", "cajonera", ["Forzar"]]],
		"locked": [["cajonera", "al revés"], ["portero", "Toma esta piedra"]],
	},
	"ultima_ruta": {
		"free": "cachorro_fuera", "goal": "entrega_salvada", "sides": ["tasajo", "lazarilla"],
		"ask": "¿Qué le ha pasado", "show": "Se rompió desde dentro", "deal": "volvéis a envolver",
		"peace": "Celebrad que ha llegado", "truce": "Papel nuevo y silencio", "blame": "La Manada lo ha roto",
		"enter": [["examine", "e_tablon"], ["talk", "portero", ["Ruta 110"]]],
		"core_talk": [["examine", "e_huellas_cachorro"], ["talk", "cachorro", ["Ya has llegado"]]],
		"core_quiet": [["use", "caja_manta"], ["crouch", "cama"]],
		"core_loud": [["talk", "cachorro", ["Volcar"]]],
		"locked": [["cachorro", "Ya has llegado"], ["portero", "Ruta 110"]],
	},
	"camara": {
		"free": "boton_libre", "goal": "timbre_callado", "sides": ["reverbero", "galope"],
		"ask": "¿Quién toca", "show": "El timbre es de verdad", "deal": "minuto de silencio?",
		"peace": "entregue el paquete", "truce": "Timbre solo con entrada", "blame": "La Manada golpea",
		"enter": [
			["talk", "reverbero", ["¿Quién toca", "Lo miraré"]], ["talk", "portero", ["Buenas tardes"]],
		],
		"core_talk": [["examine", "e_albaran"], ["talk", "boton", ["Firmar la entrega"]]],
		"core_quiet": [["use", "paquete_blando"], ["crouch", "cambio_boton"]],
		"core_loud": [["talk", "boton", ["Arrancar"]]],
		"locked": [["boton", "Firmar la entrega"], ["portero", "Buenas tardes"]],
	},
	"gran_mercado": {
		"free": "tomate_hallado", "goal": "precio_cerrado", "sides": ["quilate", "enmienda"],
		"ask": "¿Dónde está", "show": "No lo ha tocado nadie", "deal": "precio a la semilla?",
		"peace": "Repartid lo que salga", "truce": "conste como vendido", "blame": "Los hongos se lo comieron",
		"enter": [["examine", "e_tasacion"], ["talk", "portero", ["Tásame"]]],
		"core_talk": [["examine", "e_mancha"], ["talk", "tendero", ["Hay una mancha"]]],
		"core_quiet": [["use", "campana_oferta"], ["crouch", "tierra"]],
		"core_loud": [["talk", "tendero", ["Arrancar"]]],
		"locked": [["tendero", "Hay una mancha"], ["portero", "Tásame"]],
	},
	"colmena": {
		"free": "seta_callada", "goal": "ley_derogada", "sides": ["quorum", "sordina"],
		"ask": "¿Quién aprueba", "show": "Vota una seta hueca", "deal": "el viento no vota?",
		"peace": "pero sin voto", "truce": "días de viento", "blame": "Los Ecos inventan votos",
		"enter": [["use", "impreso"], ["talk", "portero", ["Aquí está el permiso"]]],
		"core_talk": [
			["talk", "sordina", ["¿Quién aprueba", "Lo miraré"]], ["talk", "recuento", ["por favor"]],
		],
		"core_quiet": [["use", "musgo"], ["crouch", "boca_seta"]],
		"core_loud": [["talk", "recuento", ["Partir la seta"]]],
		"locked": [["recuento", "por favor"], ["portero", "Aquí está el permiso"]],
	},
	"poligono": {
		"free": "firma_aclarada", "goal": "ruta_resuelta", "sides": ["eusebia", "trotona"],
		"ask": "¿Quién ha firmado", "show": "No es una firma", "deal": "la ruta sigue pendiente?",
		"peace": "La ruta 9 continúa", "truce": "Archivad la mancha", "blame": "La Manada se ha firmado",
		"enter": [["examine", "e_expediente"], ["talk", "portero", ["Traigo un paquete"]]],
		"core_talk": [["examine", "e_mancha_suelo"], ["talk", "mesa_acuse", ["Mire hacia arriba"]]],
		"core_quiet": [["use", "cubo"], ["crouch", "gotera"]],
		"core_loud": [["talk", "mesa_acuse", ["Sacudir"]]],
		"locked": [["mesa_acuse", "Mire hacia arriba"], ["portero", "Traigo un paquete"]],
	},
	"paso": {
		"free": "cartel_derecho", "goal": "reclamacion_cerrada", "sides": ["anselmo", "trufina"],
		"ask": "¿Qué ha pasado", "show": "Están los nueve", "deal": "firmáis los dos",
		"peace": "Contadlos juntos", "truce": "por su lado", "blame": "Los hongos han reciclado",
		"enter": [
			["talk", "anselmo", ["¿Qué ha pasado", "Lo miraré"]], ["talk", "portero", ["Vengo del 97"]],
		],
		"core_talk": [["examine", "e_marca_pared"], ["talk", "cartel", ["en voz alta"]]],
		"core_quiet": [["use", "tornillo"], ["crouch", "soporte"]],
		"core_loud": [["talk", "cartel", ["Darle un golpe"]]],
		"locked": [["cartel", "en voz alta"], ["portero", "Vengo del 97"]],
	},
	"cumbre": {
		"free": "papel_hallado", "goal": "papeleo_parado", "sides": ["carpeta", "solapa"],
		"ask": "¿Por qué ha crecido", "show": "No crece la montaña", "deal": "un solo formulario?",
		"peace": "Desplegad un pliegue", "truce": "Archivad la cumbre", "blame": "Los Desplegadores la abren",
		"enter": [["use", "taco_impresos"], ["talk", "portero", ["Traigo el formulario"]]],
		"core_talk": [["examine", "e_esquina"], ["talk", "medidor", ["Lea el suelo"]]],
		"core_quiet": [["use", "regla"], ["crouch", "rendija"]],
		"core_loud": [["talk", "medidor", ["Dar un pisotón"]]],
		"locked": [["medidor", "Lea el suelo"], ["portero", "Traigo el formulario"]],
	},
	"camino": {
		"free": "diente_hallado", "goal": "camino_abierto", "sides": ["peajero", "escuadrita"],
		"ask": "¿Dónde está", "show": "Solo había un diente", "deal": "compartís el diente?",
		"peace": "Hacedlo socio", "truce": "pero con recibo", "blame": "Los Plegados han archivado",
		"enter": [["examine", "e_tasacion_puesto"], ["talk", "portero", ["tasado en 0"]]],
		"core_talk": [["examine", "e_libros"], ["talk", "contable", ["Junte los libros"]]],
		"core_quiet": [["use", "iman"], ["crouch", "grieta_suelo"]],
		"core_loud": [["talk", "contable", ["Levantar"]]],
		"locked": [["contable", "Junte los libros"], ["portero", "tasado en 0"]],
	},
	"valle": {
		"free": "escuadra_aclarada", "goal": "giro_arreglado", "sides": ["palco", "vertice"],
		"ask": "¿Por qué falla", "show": "La escuadra está gastada", "deal": "estrenáis escuadra?",
		"peace": "Volved a los noventa", "truce": "noventa provisional", "blame": "La Orden gira mal",
		"enter": [["talk", "vertice", ["¿Por qué falla", "Lo miraré"]], ["talk", "portero", ["De perfil"]]],
		"core_talk": [["use", "libro"], ["talk", "maestro", ["Mida la esquina"]]],
		"core_quiet": [["use", "calco"], ["crouch", "escuadra_lado"]],
		"core_loud": [["talk", "maestro", ["Dejar caer"]]],
		"locked": [["maestro", "Mida la esquina"], ["portero", "De perfil"]],
	},
	"canon": {
		"free": "eco_hallado", "goal": "eco_devuelto", "sides": ["taquillero_eco", "resonio"],
		"ask": "¿Por qué no contesta", "show": "El fondo está lleno", "deal": "sacáis las cajas",
		"peace": "gritad algo bonito", "truce": "Poned un horario", "blame": "Los Ecos están en huelga",
		"enter": [["use", "eco_usado"], ["talk", "portero", ["Vengo a devolver"]]],
		"core_talk": [["examine", "e_devoluciones"], ["talk", "mozo", ["Grita dentro"]]],
		"core_quiet": [["use", "cuter"], ["crouch", "caja_baja"]],
		"core_loud": [["talk", "mozo", ["Derribar"]]],
		"locked": [["mozo", "Grita dentro"], ["portero", "Vengo a devolver"]],
	},
	"cementerio": {
		"free": "hoja_hallada", "goal": "entierro_acabado", "sides": ["mortaja", "rosario"],
		"ask": "¿Por qué no acaba", "show": "le falta la última hoja", "deal": "«descanse»",
		"peace": "Que la lea", "truce": "por capítulos", "blame": "Los Jubilados lo alargan",
		"enter": [["talk", "rosario", ["¿Por qué no acaba", "Lo miraré"]], ["talk", "portero", ["Era muy suyo"]]],
		"core_talk": [["examine", "e_hoja_40"], ["talk", "orador", ["va por la 40"]]],
		"core_quiet": [["use", "regadera"], ["crouch", "tierra_tumba"]],
		"core_loud": [["talk", "orador", ["Quitarle"]]],
		"locked": [["orador", "va por la 40"], ["portero", "Era muy suyo"]],
	},
	"sendero": {
		"free": "doblez_hallado", "goal": "sendero_entero", "sides": ["colleja", "dobladillo"],
		"ask": "¿Dónde está", "show": "El sendero está entero", "deal": "mapa sin dobleces?",
		"peace": "pedir perdón a las casas", "truce": "el medio por turnos", "blame": "Los Plegados han plegado",
		"enter": [["talk", "colleja", ["¿Dónde está", "Lo miraré"]], ["talk", "portero", ["por la derecha"]]],
		"core_talk": [["examine", "e_cartas"], ["talk", "mapa", ["Cuente las casas"]]],
		"core_quiet": [["use", "tetera"], ["crouch", "doblez"]],
		"core_loud": [["talk", "mapa", ["Tirar del papel"]]],
		"locked": [["mapa", "Cuente las casas"], ["portero", "por la derecha"]],
	},
	"encrucijada": {
		"free": "voz_hallada", "goal": "cruce_libre", "sides": ["caries", "cortesia"],
		"ask": "¿Por qué no cruza", "show": "Nadie os cede", "deal": "cruzáis los dos",
		"peace": "Cruzad juntos", "truce": "Por orden de llegada", "blame": "Los Plegados no cruzan",
		"enter": [
			["talk", "cortesia", ["¿Por qué no cruza", "Lo miraré"]],
			["talk", "portero", ["Insisto. Tres veces"]],
		],
		"core_talk": [["examine", "e_voces"], ["talk", "voz", ["yo primero"]]],
		"core_quiet": [["use", "caramelo"], ["crouch", "platito"]],
		"core_loud": [["talk", "voz", ["Tocar la bocina"]]],
		"locked": [["voz", "yo primero"], ["portero", "Insisto. Tres veces"]],
	},
	"gran_cruce": {
		"free": "farola_habla", "goal": "farola_libre", "sides": ["bombilla", "expediente"],
		"ask": "¿Por qué no habla", "show": "La farola solo contesta", "deal": "saludáis por turnos?",
		"peace": "Dadle los buenos días", "truce": "Que no conste", "blame": "Los Plegados la han archivado",
		"enter": [
			["talk", "expediente", ["¿Por qué no habla", "Lo miraré"]],
			["talk", "portero", ["chatarra con patas"]],
		],
		"core_talk": [["examine", "e_ultimo_saludo"], ["talk", "farola", ["Buenos días"]]],
		"core_quiet": [["use", "pano"], ["crouch", "cristal"]],
		"core_loud": [["talk", "farola", ["Darle una patada"]]],
		"locked": [["farola", "Buenos días"], ["portero", "chatarra con patas"]],
	},
	"antecamara": {
		"free": "golpes_aclarados", "goal": "guardia_resuelta", "sides": ["tictoc", "centinel"],
		"ask": "¿Quién golpea", "show": "Al otro lado hay otro turno", "deal": "os turnáis",
		"peace": "Presentaos", "truce": "Acordad los golpes", "blame": "Los Plegados golpean dormidos",
		"enter": [["use", "hoja_relevo"], ["talk", "portero", ["Vengo al relevo"]]],
		"core_talk": [["examine", "e_cuadrante"], ["talk", "esquina", ["quién vigila"]]],
		"core_quiet": [["use", "lapiz"], ["crouch", "zocalo"]],
		"core_loud": [["talk", "esquina", ["Dar un porrazo"]]],
		"locked": [["esquina", "quién vigila"], ["portero", "Vengo al relevo"]],
	},
	"instalacion": {
		"free": "boton_aclarado", "goal": "cola_disuelta", "sides": ["murmullo", "ojal"],
		"ask": "¿Qué hace", "show": "No hace nada", "deal": "contáis entre los dos?",
		"peace": "Devolvedlo a su abrigo", "truce": "conste en mantenimiento", "blame": "Los Plegados saben",
		"enter": [["talk", "ojal", ["¿Qué hace", "Lo miraré"]], ["talk", "portero", ["No vengo por"]]],
		"core_talk": [["examine", "e_abrigo"], ["talk", "boton_pared", ["los agujeros"]]],
		"core_quiet": [["use", "hilo"], ["crouch", "boton_bajo"]],
		"core_loud": [["talk", "boton_pared", ["Aporrearlo"]]],
		"locked": [["boton_pared", "los agujeros"], ["portero", "No vengo por"]],
	},
}

var zone: ZoneBase
var noises: Array[float] = []


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _mount(id: String, layout: Dictionary = {}) -> void:
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.layout = layout
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	noises.clear()
	zone.noise_bus.noise_emitted.connect(func(_at: Vector2, radius: float) -> void: noises.append(radius))


func _option(text: String) -> int:
	var options: Array = zone.investigation.available_options(zone.investigation.current_node)
	for index: int in range(options.size()):
		if (options[index]["text"] as String).contains(text):
			return index
	return -1


func _talk(npc: String, texts: Array) -> void:
	(zone.investigation.npc_nodes[npc] as Interactable).activate()
	for text: String in texts:
		var found: int = _option(text)
		assert_int(found).override_failure_message("%s: falta «%s»" % [npc, text]).is_greater_equal(0)
		zone.investigation.choose(found)
	if not zone.investigation.current_node.is_empty():
		zone.investigation._close()


func _offers(npc: String, text: String) -> bool:
	(zone.investigation.npc_nodes[npc] as Interactable).activate()
	var found: int = _option(text)
	zone.investigation._close()
	return found >= 0


func _use(id: String, crouching: bool) -> void:
	zone.player.set_crouching(crouching)
	(zone.zone_challenges.objects[id] as Interactable).activate()


func _run(steps: Array) -> void:
	for step: Array in steps:
		match step[0]:
			"examine":
				zone.investigation.examine(step[1])
			"talk":
				_talk(step[1], step[2])
			"use":
				_use(step[1], false)
			"crouch":
				_use(step[1], false)
				_use(step[1], true)
			"kill":
				zone.guard_by_id(step[1]).take_damage(Guard.MAX_HEALTH * 10.0)


func _flag(id: String) -> bool:
	return zone.investigation.has_flag(id)


func _done(id: String) -> bool:
	zone.zone_challenges._physics_process(0.0)
	return zone.zone_challenges.is_done(id)


func _case_rect(section: String, id: String, key: String) -> Rect2:
	for entry: Dictionary in zone.zone_challenges.case_data[section]:
		if entry["id"] == id:
			var value: Array = entry["goal"]["area"] if section == "challenges" else entry[key]
			return Rect2(value[0], value[1], value[2], value[3])
	return Rect2()


func _door_open(id: String) -> bool:
	return zone.nav.is_walkable(_case_rect("doors", id, "rect").get_center())


@warning_ignore("unused_parameter")
func test_everything_is_reachable(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	await _mount(id)
	assert_array(zone.investigation.validate()).is_empty()
	var room: Rect2 = _case_rect("challenges", "reto_sala", "")
	var from: Vector2 = zone.start_point()
	assert_int(zone.nav.find_path(from, room.get_center()).size()).is_equal(0)
	var data: Dictionary = zone.zone_challenges.case_data
	for door: Dictionary in data["doors"]:
		zone.investigation.set_flag(door["flag"])
	for entry: Dictionary in (data["npcs"] as Array) + (data["evidence"] as Array) + (data["objects"] as Array):
		var at: Vector2 = Vector2(entry["pos"][0], entry["pos"][1])
		var reached: bool = false
		for turn: int in range(8):
			var spot: Vector2 = at + Vector2.from_angle(turn * PI / 4.0) * 60.0
			reached = reached or (zone.nav.is_walkable(spot) and not zone.nav.find_path(from, spot).is_empty())
		assert_bool(reached).override_failure_message("%s: no se llega a %s" % [id, entry["id"]]).is_true()


@warning_ignore("unused_parameter")
func test_three_ways_in(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	await _mount(id)
	for lock: Array in CASES[id]["locked"]:
		assert_bool(_offers(lock[0], lock[1])).override_failure_message(str(lock)).is_false()
	_run(CASES[id]["enter"])
	assert_bool(_door_open("puerta_sala")).is_true()
	assert_array(noises).is_empty()
	await _remount(id)
	_run([["crouch", "hueco"]])
	assert_bool(_door_open("hueco_sala")).is_true()
	assert_bool(_door_open("puerta_sala")).is_false()
	assert_array(noises).is_empty()
	await _remount(id)
	_run([["use", "cerradura"]])
	assert_bool(_door_open("puerta_sala")).is_false()
	_run([["kill", "portero"], ["use", "cerradura"]])
	assert_bool(_door_open("puerta_sala")).is_true()


## Con el secreto en el otro testigo (ADR 0063), los mismos caminos salen preguntándole a él.
@warning_ignore("unused_parameter")
func test_the_other_witness_can_hold_the_secret(id: String, test_parameters := [
	["lonja"], ["atajo"], ["asamblea"], ["camara"], ["colmena"], ["paso"], ["valle"],
	["cementerio"], ["sendero"], ["encrucijada"], ["gran_cruce"], ["instalacion"],
]) -> void:
	await _mount(id, {"swap_secret": true})
	var secret: Dictionary = zone.case_data()["secret"]
	var asked: int = 0
	for way: String in ["enter", "core_talk"]:
		for step: Array in CASES[id][way]:
			if step[0] == "talk" and step[1] == secret["from"]:
				_talk(step[1], step[2])
				_talk(secret["to"], step[2])
				asked += 1
			else:
				_run([step])
	assert_int(asked).is_greater(0)
	assert_bool(_door_open("puerta_sala")).is_true()
	assert_bool(_done("reto_centro")).is_true()
	# Quien ya no lo sabe no sirve: sin hablar con el otro, la respuesta no aparece.
	await _remount(id)
	await _mount(id, {"swap_secret": true})
	zone.investigation.set_flag("oido_" + str(secret["from"]))
	var offered: int = 0
	for node: Dictionary in zone.investigation.case_data["dialogue"].values():
		if node["speaker"] in [secret["from"], secret["to"]]:
			continue
		for option: Dictionary in node["options"]:
			offered += int((option["requires"] as Array).has("oido_" + str(secret["from"])))
	assert_int(offered).is_equal(0)


@warning_ignore("unused_parameter")
func test_walking_in_completes_the_room(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	await _mount(id)
	zone.investigation.set_flag("sala_abierta")
	await get_tree().physics_frame
	var door: Vector2 = _case_rect("doors", "puerta_sala", "rect").get_center()
	zone.player.global_position = door + Vector2(0, 60)
	assert_bool(_done("reto_sala")).is_false()
	zone.player.set_path(zone.nav.find_path(zone.player.global_position, door + Vector2(0, -120)))
	for _frame: int in range(240):
		if zone.zone_challenges.is_done("reto_sala"):
			break
		await get_tree().physics_frame
	assert_bool(zone.zone_challenges.is_done("reto_sala")).is_true()


@warning_ignore("unused_parameter")
func test_three_ways_through_the_middle(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	for way: String in ["core_talk", "core_quiet", "core_loud"]:
		if zone == null or not is_instance_valid(zone) or not zone.is_inside_tree():
			await _mount(id)
		else:
			await _remount(id)
		_run(CASES[id][way])
		assert_bool(_done("reto_centro")).override_failure_message("%s %s" % [id, way]).is_true()
		if way != "core_loud":
			assert_array(noises).override_failure_message("%s %s" % [id, way]).is_empty()
	assert_int(noises.size()).is_equal(1)
	for guard: String in ["celadora_1", "celadora_2"]:
		assert_int(zone.guard_by_id(guard).state).override_failure_message(guard).is_equal(Guard.State.INVESTIGATE)


@warning_ignore("unused_parameter")
func test_quiet_and_forced_endings(id: String, test_parameters := [
	["lonja"], ["taller"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	await _mount(id)
	_run([["crouch", "atajo_final"]])
	assert_bool(_flag(CASES[id]["goal"])).is_false()
	_run(CASES[id]["core_quiet"] + [["crouch", "atajo_final"]])
	assert_bool(_done("reto_final")).is_true()
	assert_array(noises).is_empty()
	await _remount(id)
	_run(CASES[id]["core_quiet"] + [["kill", "celadora_1"], ["use", "fuerza_final"]])
	assert_bool(_flag(CASES[id]["goal"])).is_false()
	_run([["kill", "celadora_2"], ["use", "fuerza_final"]])
	assert_bool(_done("reto_final")).is_true()


func test_desguace_three_ways_with_the_mine() -> void:
	var quiet: Array = CASES["desguace"]["core_quiet"]
	await _mount("desguace")
	_run([["use", "pista_vacia"], ["crouch", "cubo_arena"]])
	assert_bool(_flag("mina_segura")).is_false()
	assert_bool(_offers("nueve", "Tengo tu mina")).is_false()
	_run(quiet + [["talk", "nueve", ["Tengo tu mina"]]])
	assert_bool(_done("reto_final")).is_true()
	await _remount("desguace")
	_run(quiet + [["crouch", "cubo_arena"]])
	assert_bool(_done("reto_final")).is_true()
	assert_array(noises).is_empty()
	await _remount("desguace")
	_run(quiet + [["use", "pista_vacia"]])
	assert_bool(_done("reto_final")).is_true()
	assert_array(noises).contains_exactly([1800.0])


func test_exploded_mine_rules_out_peace() -> void:
	await _mount("desguace")
	_run(CASES["desguace"]["core_quiet"] + [["use", "pista_vacia"]])
	_tell_both("desguace")
	assert_bool(_offers("zarpa", CASES["desguace"]["peace"])).is_false()


func _tell_both(id: String) -> void:
	for side: String in CASES[id]["sides"]:
		_talk(side, [CASES[id]["show"], "Ahora se lo"])


@warning_ignore("unused_parameter")
func test_peace_truce_and_war(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	var info: Dictionary = CASES[id]
	var first: String = info["sides"][0]
	await _mount(id)
	assert_bool(_offers(first, info["show"])).is_false()
	_run(info["core_quiet"])
	if id == "desguace":
		_run([["crouch", "cubo_arena"]])
	_tell_both(id)
	_talk(info["sides"][1], [info["peace"]])
	assert_bool(_flag("paz")).is_true()
	assert_bool(_done("reto_final")).is_true()
	assert_bool(zone.guard_by_id("celadora_1").passive).is_true()
	await _remount(id)
	for side: String in info["sides"]:
		_talk(side, [info["ask"], "Lo miraré"])
		_talk(side, [info["deal"], "Hecho"])
	assert_bool(_offers(first, info["truce"])).is_false()
	_run(info["core_quiet"])
	_talk(first, [info["truce"]])
	assert_bool(_flag("tregua")).is_true()
	assert_bool(_done("reto_final")).is_true()
	await _remount(id)
	_talk(first, [info["ask"], "Lo miraré"])
	_talk(first, [info["blame"]])
	assert_bool(_flag("guerra")).is_true()


@warning_ignore("unused_parameter")
func test_progress_survives_reload(id: String, test_parameters := [
	["lonja"], ["taller"], ["desguace"], ["atajo"], ["asamblea"], ["archivo"], ["ultima_ruta"], ["camara"],
	["gran_mercado"], ["colmena"], ["poligono"], ["paso"],
	["cumbre"], ["camino"], ["valle"], ["canon"], ["cementerio"],
	["sendero"], ["encrucijada"], ["gran_cruce"], ["antecamara"], ["instalacion"],
]) -> void:
	await _mount(id)
	_run([["kill", "portero"], ["use", "cerradura"]] + CASES[id]["core_quiet"])
	_done("reto_centro")
	var saved: Dictionary = zone.snapshot()
	zone.queue_free()
	await get_tree().process_frame
	Sandbox.pending_save = saved
	Sandbox.session_started = true
	await _mount(id)
	assert_object(zone.guard_by_id("portero")).is_null()
	assert_bool(_door_open("puerta_sala")).is_true()
	assert_bool(zone.zone_challenges.is_done("reto_centro")).is_true()


## Partida nueva en la misma prueba: sin borrar, la zona cargaría lo ya hecho.
func _remount(id: String) -> void:
	zone.queue_free()
	await get_tree().process_frame
	SaveSystem.delete_all()
	Sandbox.pending_save = {}
	await _mount(id)
