extends GdUnitTestSuite

const AREA: Rect2 = Rect2(100.0, 100.0, 200.0, 90.0)
const BASE_Y: float = 190.0
const HEIGHT: float = 60.0


func test_character_behind_wall_is_hidden() -> void:
	assert_bool(Wall.hides_character(AREA, BASE_Y, Vector2(200.0, 170.0), HEIGHT)).is_true()


func test_character_with_only_legs_covered_is_hidden() -> void:
	assert_bool(Wall.hides_character(AREA, BASE_Y, Vector2(200.0, 105.0), HEIGHT)).is_true()


func test_character_in_front_is_not_hidden() -> void:
	assert_bool(Wall.hides_character(AREA, BASE_Y, Vector2(200.0, 200.0), HEIGHT)).is_false()


func test_character_beside_wall_is_not_hidden() -> void:
	assert_bool(Wall.hides_character(AREA, BASE_Y, Vector2(400.0, 170.0), HEIGHT)).is_false()


## Un muro normal se atenúa cuando tapa a un personaje.
func test_solid_wall_fades_when_it_hides_the_character() -> void:
	var wall: Wall = _wall(Wall.Kind.SOLID)
	wall.update_occlusion(Vector2(200.0, 110.0), HEIGHT)
	assert_float(wall.modulate.a).is_equal_approx(Wall.FADED_ALPHA, 0.001)


func _wall(kind: Wall.Kind) -> Wall:
	var wall: Wall = auto_free(Wall.new())
	wall.setup(Rect2(100.0, 100.0, 200.0, 16.0), 64.0, kind)
	add_child(wall)
	return wall
