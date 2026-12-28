extends GdUnitTestSuite
## Las casas grandes se ven enteras hasta que el jugador está cerca (ADR 0066).

const INSIDE: Rect2 = Rect2(100.0, 100.0, 400.0, 300.0)

var facade: BuildingFacade


func before_test() -> void:
	facade = auto_free(BuildingFacade.new())
	facade.position = Vector2(100.0, 440.0)
	facade.art_rect = Rect2(0.0, -460.0, 440.0, 460.0)
	facade.interior = INSIDE
	facade.player = auto_free(Player.new())


func _alpha_at(at: Vector2) -> float:
	facade.player.position = at
	facade.player.global_position = at
	facade._process(0.0)
	return facade.modulate.a


func test_facade_is_solid_from_a_distance() -> void:
	assert_float(_alpha_at(Vector2(540.0 + BuildingFacade.FADE_FAR + 1.0, 300.0))).is_equal(1.0)


func test_facade_fades_inside_and_behind() -> void:
	assert_float(_alpha_at(INSIDE.get_center())).is_equal_approx(BuildingFacade.MIN_ALPHA, 0.001)
	## Detrás del tejado, fuera del interior: también lo taparía.
	assert_float(_alpha_at(Vector2(300.0, 0.0))).is_equal_approx(BuildingFacade.MIN_ALPHA, 0.001)
