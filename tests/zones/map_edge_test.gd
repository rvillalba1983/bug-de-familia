extends GdUnitTestSuite
## Los bordes del mapa no enseñan el vacío y se ven hasta el final (ADR 0066).

const AREA: Rect2 = Rect2(100.0, 100.0, 3800.0, 3800.0)


func test_strips_surround_the_floor_without_covering_it() -> void:
	var around: Rect2 = AREA.grow(MapEdge.MARGIN)
	var total: float = 0.0
	for strip: Rect2 in MapEdge.strips(AREA):
		assert_bool(strip.intersects(AREA)).is_false()
		assert_bool(around.encloses(strip)).is_true()
		total += strip.get_area()
	assert_float(total).is_equal_approx(around.get_area() - AREA.get_area(), 1.0)


func test_margin_covers_everything_the_camera_can_show() -> void:
	## Lo que se sale por la izquierda más la franja de Despliegue Cero sin suelo.
	var shift: float = IrcChat.AREA.end.x * 0.5 / CameraZoom.MIN_ZOOM
	assert_float(MapEdge.MARGIN).is_greater(shift + AREA.position.x)


func test_camera_reaches_the_right_end_of_the_map() -> void:
	var camera: CameraZoom = auto_free(CameraZoom.new())
	camera.limit_right = 4000
	camera.screen_shift = 245.0
	add_child(camera)
	for value: float in [CameraZoom.MIN_ZOOM, CameraZoom.START_ZOOM, CameraZoom.MAX_ZOOM]:
		camera.zoom = Vector2(value, value)
		camera._process(0.0)
		assert_float(camera.limit_right + camera.offset.x).is_equal_approx(4000.0, 1.0)


func test_rain_follows_the_screen_and_not_the_player() -> void:
	var camera: Camera2D = auto_free(Camera2D.new())
	camera.position = Vector2(900.0, 700.0)
	add_child(camera)
	camera.make_current()
	camera.force_update_scroll()
	var rain: RainView = auto_free(RainView.new())
	rain.follow = auto_free(Node2D.new())
	add_child(rain)
	rain.emitting = true
	rain._process(0.0)
	assert_vector(rain.global_position).is_equal_approx(
		camera.get_screen_center_position() + Vector2(RainView.DRIFT, -RainView.AHEAD), Vector2.ONE
	)
