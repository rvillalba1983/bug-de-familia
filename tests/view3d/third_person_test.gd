extends GdUnitTestSuite
## Tercera persona (ADR 0084): cambia cómo se mira la partida, nunca lo que pasa en ella.

const OPTIONS: String = "user://opciones_vista_prueba.cfg"
const STEPS: int = 150


func before_test() -> void:
	TestSupport.reset_session()
	InputBindings.install()
	GameSettings.path = OPTIONS
	Sandbox.pending_save = {}
	OrbitCamera.yaw = 0.0
	OrbitCamera.pitch = 0.3


func after_test() -> void:
	DirAccess.remove_absolute(OPTIONS)
	GameSettings.path = GameSettings.PATH
	GameSettings.reset()
	WorldCalendar.forced_local_unix = -1
	OrbitCamera.yaw = 0.0
	OrbitCamera.pitch = 0.3
	Input.action_release(&"move_up")
	get_tree().paused = false


func _mount(id: String) -> ZoneBase:
	var zone: ZoneBase = _build(id)
	await get_tree().process_frame
	return zone


func _build(id: String) -> ZoneBase:
	var own: String = "res://scenes/%s/%s_zone.tscn" % [id, id]
	var scene: String = own if ResourceLoader.exists(own) else "res://scenes/zones/zone.tscn"
	var zone: ZoneBase = (load(scene) as PackedScene).instantiate()
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	for enemy: Guard in zone.guards():
		enemy.set_passive(true)
	return zone


func _click(at: Vector2, pressed: bool) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.position = at
	event.pressed = pressed
	return event


func test_v_changes_the_view_and_remembers_it() -> void:
	var zone: ZoneBase = await _mount("poligono")
	assert_object(zone.views.view).is_null()
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_V
	key.pressed = true
	zone.views._unhandled_input(key)
	assert_bool(zone.views.view.is_on).is_true()
	assert_object(WorldView.third).is_same(zone.views.view)
	GameSettings.reset()
	GameSettings._loaded = false
	GameSettings.ensure_loaded()
	assert_bool(GameSettings.third_person).is_true()
	zone.views.toggle()
	assert_object(WorldView.third).is_null()
	assert_int(get_viewport().canvas_cull_mask).is_equal(ThirdPersonView.LAYER_ALL)
	zone.free()


func test_leaving_the_zone_gives_the_screen_back() -> void:
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	assert_int(get_viewport().canvas_cull_mask).is_equal(ThirdPersonView.LAYER_PANELS)
	zone.free()
	assert_object(WorldView.third).is_null()
	assert_int(get_viewport().canvas_cull_mask).is_equal(ThirdPersonView.LAYER_ALL)
	assert_bool(get_viewport().disable_3d).is_false()
	var next: ZoneBase = await _mount("taller")
	assert_bool(next.views.view.is_on).is_true()
	next.free()


func test_forward_goes_away_from_the_camera() -> void:
	assert_vector(WorldView.steer(Vector2.UP)).is_equal(Vector2.UP)
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	OrbitCamera.yaw = PI * 0.5
	assert_vector(WorldView.steer(Vector2.UP)).is_equal_approx(Vector2.RIGHT, Vector2.ONE * 0.001)
	zone.views.view.camera.follow(0.1)
	var ahead: Vector3 = -zone.views.view.camera.global_basis.z
	assert_float(Vector2(ahead.x, ahead.z).normalized().dot(Vector2.RIGHT)).is_greater(0.99)
	zone.free()


func test_the_mouse_points_at_the_ground_it_shows() -> void:
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	var view: ThirdPersonView = zone.views.view
	view.camera.follow(0.1)
	var goal: Vector2 = zone.player.global_position + Vector2(130.0, -170.0)
	var screen: Vector2 = WorldView.to_screen(get_viewport(), goal)
	var hit: Vector3 = Plane(Vector3.UP, 0.0).intersects_ray(view.camera.global_position, view.camera.ray_through(screen))
	assert_vector(Vector2(hit.x, hit.z) / WorldView.SCALE).is_equal_approx(goal, Vector2.ONE)
	## Lo que queda detrás de la cámara nunca parece estar en pantalla.
	var behind: Vector2 = WorldView.to_screen(get_viewport(), zone.player.global_position + Vector2(0.0, 900.0))
	assert_bool(get_viewport().get_visible_rect().has_point(behind)).is_false()
	zone.free()


func test_pointing_at_a_body_means_that_character() -> void:
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	var view: ThirdPersonView = zone.views.view
	var target: Guard = zone.guards()[0]
	target.global_position = zone.player.global_position + Vector2(60.0, -140.0)
	view.camera.follow(0.1)
	var chest: Vector3 = WorldView.to_3d(target.global_position, target.visual.art_height() * 0.6)
	var at: Vector2 = view.point_at(view.camera.unproject_position(chest))
	assert_vector(at).is_equal_approx(target.global_position, Vector2.ONE)
	assert_object(zone.orders.enemy_at(at)).is_same(target)
	zone.free()


func test_right_click_orders_and_right_drag_turns() -> void:
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	var camera: OrbitCamera = zone.views.view.camera
	var orders: Array[Vector2] = []
	camera.ordered.connect(func(screen: Vector2) -> void: orders.append(screen))
	camera.handle(_click(Vector2(1200.0, 700.0), true))
	camera.handle(_click(Vector2(1200.0, 700.0), false))
	assert_array(orders).is_equal([Vector2(1200.0, 700.0)] as Array[Vector2])
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.position = Vector2(1300.0, 700.0)
	motion.relative = Vector2(100.0, 0.0)
	camera.handle(_click(Vector2(1200.0, 700.0), true))
	camera.handle(motion)
	camera.handle(_click(Vector2(1300.0, 700.0), false))
	assert_int(orders.size()).is_equal(1)
	assert_float(OrbitCamera.yaw).is_greater(0.1)
	zone.free()


func test_the_camera_stays_on_this_side_of_walls() -> void:
	var zone: ZoneBase = await _mount("poligono")
	var wall: Wall = Wall.new()
	wall.setup(Rect2(zone.player.global_position + Vector2(-300.0, 90.0), Vector2(600.0, 60.0)), 48.0)
	zone.actors.add_child(wall)
	await get_tree().physics_frame
	await get_tree().physics_frame
	zone.views.toggle()
	var camera: OrbitCamera = zone.views.view.camera
	camera.follow(0.1)
	assert_float(camera.position.z / WorldView.SCALE).is_less(zone.player.global_position.y + 90.0)
	zone.free()


func test_newcomers_and_departures() -> void:
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	var view: ThirdPersonView = zone.views.view
	var baby: CritterFigure = CritterFigure.new()
	zone.actors.add_child(baby)
	await get_tree().process_frame
	assert_bool(view._moving.has(baby)).is_true()
	var crowded: int = view._moving.count()
	baby.free()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_int(view._moving.count()).is_equal(crowded - 1)
	assert_int(view.crowd.drawn()).is_greater_equal(0)
	zone.free()


func test_plants_do_not_touch_chance_or_lights() -> void:
	var zone: ZoneBase = await _mount("paso")
	var state: int = zone.decor._rng.state
	var lights: int = zone.decor.lights.size()
	assert_int(zone.decor.standing_plants().size()).is_greater(20)
	assert_int(zone.decor._rng.state).is_equal(state)
	assert_int(zone.decor.lights.size()).is_equal(lights)
	zone.free()


func _play(third: bool) -> Array:
	TestSupport.reset_session()
	GameSettings.third_person = third
	WorldCalendar.forced_local_unix = 1798329600 + 12 * 3600
	seed(77)
	## Los vecinos lejanos se turnan según el número de fotograma: se empieza siempre en el mismo.
	## Se espera siempre al menos un paso: montar la zona fuera de él le quita uno a la partida.
	await get_tree().physics_frame
	while Engine.get_physics_frames() % 60 != 0:
		await get_tree().physics_frame
	Guard._next_turn = 0
	var zone: ZoneBase = _build("poligono")
	Input.action_press(&"move_up")
	for _step: int in range(STEPS):
		await get_tree().physics_frame
	Input.action_release(&"move_up")
	var trace: Array = [zone.rng.state, zone.player.global_position.round()]
	for enemy: Guard in zone.guards():
		trace.append([enemy.global_position.round(), enemy.state, enemy.health])
	zone.free()
	return trace


func test_the_game_is_the_same_in_both_views() -> void:
	var flat: Array = await _play(false)
	var third: Array = await _play(true)
	assert_array(third).is_equal(flat)


func test_strange_deaths_are_seen_in_third_person() -> void:
	var zone: ZoneBase = await _mount("poligono")
	zone.views.toggle()
	var guard: Guard = null
	for enemy: Guard in zone.guards():
		if not enemy.visual.art_views.is_empty():
			guard = enemy
			break
	guard.global_position = zone.player.global_position + Vector2(60.0, 0.0)
	guard.death = DeathCatalog.entry("trozos")
	guard.die_quietly()
	zone.views.view._process(0.016)
	var figure: Figure3D = zone.views.view.crowd._figures[guard]
	assert_object(figure.strange).is_not_null()
	assert_bool(figure.strange.visible).is_true()
	assert_int(figure.strange.mesh.get_surface_count()).is_equal(1)
	zone.free()
