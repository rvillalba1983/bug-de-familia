extends GdUnitTestSuite
## Escena genérica zone.tscn: geometría, corredores, guardado y mundo vivo.


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}


func after_test() -> void:
	get_tree().paused = false


func _mount(zone_path: String) -> ZoneBase:
	return await _mount_edited(zone_path, func(_definition: ZoneDefinition) -> void: pass)


## Monta una zona sin delimitadores. Desde el ADR 0044 todas las zonas declaran
## fachadas, así que el caso opt-in se sintetiza en memoria (no se debilita).
func _mount_without_delimiters(zone_path: String) -> ZoneBase:
	var edit: Callable = func(definition: ZoneDefinition) -> void:
		for corridor: Dictionary in definition.data["geometry"]["corridors"]:
			corridor.erase("facades")
			corridor.erase("walls")
	return await _mount_edited(zone_path, edit)


func _mount_edited(zone_path: String, edit: Callable) -> ZoneBase:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	var definition: ZoneDefinition = ZoneDefinition.load_from(zone_path)
	edit.call(definition)
	zone.set_definition(definition)
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	return zone


func test_generic_zone_mounts_geometry_and_shape_blocks() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	assert_vector(zone.world_size()).is_equal(Vector2(4600.0, 4200.0))
	assert_vector(zone.floor_rect().position).is_equal(Vector2.ZERO)
	assert_int(zone.shape_blocks().size()).is_greater(0)
	assert_int(zone.corridor_rects().size()).is_equal(zone.zone_definition().corridors().size())
	assert_int(zone.save_point_positions().size()).is_equal(4)


func test_generic_zone_nav_blocks_shape_blocks() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	var block: Rect2 = zone.shape_blocks()[0]
	assert_bool(zone.nav.is_walkable(block.get_center())).is_false()
	assert_bool(zone.nav.is_walkable(zone.start_point())).is_true()


func test_generic_zone_creates_fast_travel_interactables() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	var count: int = 0
	for child: Node in zone.actors.get_children():
		if child is Interactable and str((child as Interactable).item_id).begins_with("fast_travel_"):
			count += 1
	assert_int(count).is_equal(zone.save_point_positions().size())


func test_generic_zone_live_world_starts() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	assert_bool(zone.live_world.started).is_true()
	assert_int(zone.live_world.citizens.size()).is_greater(0)
	assert_str(zone.objective_key()).is_equal("ZONE_OBJECTIVE")


func test_la_pausa_tactica_de_una_zona_generica_ensena_fantasmas() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	var vista: AiSpectres = null
	var contados: int = 0
	for child: Node in zone.hud.get_children():
		if child is AiSpectres:
			contados += 1
			vista = child as AiSpectres
	assert_int(contados).is_equal(1)
	assert_object(vista).is_not_null()
	if vista == null:
		return
	assert_bool(vista.visible).is_false()
	zone.pause.set_paused(true)
	assert_bool(get_tree().paused).is_true()
	assert_bool(vista.visible).is_true()
	assert_int(vista.ghosts().size()).is_equal(3)
	zone.pause.set_paused(false)
	assert_bool(get_tree().paused).is_false()
	assert_bool(vista.visible).is_false()


func test_corridor_triggers_transition() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	var received: Array[String] = []
	zone.transition_requested.connect(func(to: String) -> void: received.append(to))
	zone._on_corridor_entered(zone.player, "cumbre")
	assert_array(received).is_equal(["cumbre"])


## La sección «actors» es opcional: solo algunas zonas la declaran. Montar las
## otras no debe quejar ni dejar a nadie sin facción.
func test_zone_without_actors_section_mounts_without_errors() -> void:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	var definition: ZoneDefinition = ZoneDefinition.load_from("res://data/zones/taller.json")
	definition.data.erase("actors")
	## El caso habla por boca de actores guionados: sin ellos, tampoco hay caso.
	definition.data.erase("case")
	zone.set_definition(definition)
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	assert_bool(zone.zone_definition().data.has("actors")).is_false()
	assert_bool(zone.live_world.started).is_true()
	assert_int(zone.live_world.citizens.size()).is_greater(0)
	## Sin actores guionados, los únicos cuerpos son los ciudadanos del mundo vivo.
	assert_int(zone.guards().size()).is_equal(zone.live_world.citizens.size())


## Las zonas con contenido traen actores guionados: aparecen en la escena junto
## a los ciudadanos del mundo vivo.
func test_zone_with_actors_mounts_the_scripted_actors() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/valle.json")
	assert_int(zone.zone_definition().list_optional("actors").size()).is_equal(5)
	assert_int(zone.guards().size()).is_equal(zone.live_world.citizens.size() + 5)


## Los habitantes y los actores guionados llevan su bando: sin él, las acciones
## que filtran por facción no encuentran a nadie en las zonas genéricas.
func test_citizens_and_actors_have_their_faction() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/el_enchufe.json")
	for id: String in zone.live_world.citizens:
		var citizen: Guard = zone.live_world.citizens[id]
		var npc: NpcState = zone.live_world.sim.npcs[id]
		assert_str(citizen.detector.faction).is_equal(npc.species).override_failure_message(
			"El ciudadano %s no lleva su bando" % id
		)
	for enemy: Guard in zone.guards():
		var actor_id: String = zone.id_of_guard(enemy)
		assert_str(enemy.detector.faction).is_not_empty().override_failure_message(
			"El actor %s no lleva bando" % actor_id
		)


## Los actores guionados no progenitores son hablables en zonas genéricas.
func test_scripted_actor_can_talk_in_generic_zone() -> void:
	var zone: ZoneBase = await _mount("res://data/zones/valle.json")
	var actor_id: String = str(zone.zone_definition().list_optional("actors")[0]["id"])
	var guard: Guard = null
	for enemy: Guard in zone.guards():
		if zone.id_of_guard(enemy) == actor_id:
			guard = enemy
			break
	assert_object(guard).is_not_null().override_failure_message(
		"No se encontró el actor guionado %s" % actor_id)
	if guard == null:
		return
	var item: Interactable = null
	for child: Node in guard.get_children():
		if child is Interactable and (child as Interactable).item_id == actor_id:
			item = child as Interactable
			break
	assert_object(item).is_not_null().override_failure_message(
		"El actor %s no tiene interactuable de conversación" % actor_id)
	if item == null:
		return
	item.activate()
	await get_tree().process_frame
	assert_bool(zone.live_world.dialogue.is_open()).is_true()
	assert_bool(zone.live_world.dialogue.is_external()).is_true()
	zone.live_world.dialogue.close()


func test_named_terminal_item_in_generic_zone_does_not_open_sandbox_door() -> void:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	var definition: ZoneDefinition = ZoneDefinition.load_from("res://data/zones/valle.json")
	definition.data["items"] = [{
		"at": "start",
		"id": "cartel_prueba",
		"label": "Cartel de prueba",
		"reusable": true,
		"type": "named",
		"art": "res://art/shared/props/panel.svg",
	}]
	zone.set_definition(definition)
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	var item: Interactable = zone.items.get("cartel_prueba") as Interactable
	assert_object(item).is_not_null()
	if item == null:
		return
	assert_object(item.art).is_not_null()
	item.activate()
	await get_tree().process_frame
	if zone.door != null:
		assert_bool(zone.door.is_open).is_false()
	assert_str(zone.hud.notice_label.text).is_equal("Cartel de prueba")


## Cobertura de la fase: cada actor guionado de cada zona (salvo la beta, que
## tiene suite propia) debe tener un interactuable de conversación.
func test_all_generic_zones_expose_interactable_scripted_actors() -> void:
	var files: PackedStringArray = DirAccess.get_files_at("res://data/zones")
	var revisadas: int = 0
	var actores: int = 0
	for nombre: String in files:
		if not nombre.ends_with(".json"):
			continue
		revisadas += 1
		if nombre == "despliegue_cero.json":
			continue
		var ruta: String = "res://data/zones/" + nombre
		var definition: ZoneDefinition = ZoneDefinition.load_from(ruta)
		var zone: ZoneBase = load("res://scenes/zones/zone.tscn").instantiate()
		zone.set_definition(definition)
		zone.world_mode = true
		add_child(zone)
		await get_tree().process_frame
		for entry: Dictionary in definition.list("actors"):
			var id: String = str(entry.get("id", ""))
			if str(entry.get("species", "")).is_empty():
				continue  # Progenitores: cubiertos por progenitor_encounter_test
			var guard: Guard = null
			for candidate: Guard in zone.guards():
				if zone.id_of_guard(candidate) == id:
					guard = candidate
					break
			assert_object(guard).override_failure_message(
				"%s: actor %s sin guardia" % [ruta, id]
			).is_not_null()
			if guard == null:
				continue
			var found: bool = false
			for child: Node in guard.get_children():
				if child is Interactable \
						and (child as Interactable).item_id == id \
						and (child as Interactable).kind == Interactable.Kind.NPC:
					found = true
					break
			assert_bool(found).override_failure_message(
				"%s: actor %s sin interactuable" % [ruta, id]
			).is_true()
			actores += 1
		zone.queue_free()
		await get_tree().process_frame
	assert_int(revisadas).is_equal(24)
	assert_int(actores).is_greater(20)
