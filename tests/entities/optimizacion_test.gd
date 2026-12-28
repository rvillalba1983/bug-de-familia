extends GdUnitTestSuite
## Lo que se optimizó en la ADR 0059 no cambia el resultado.

const RADIUS: float = 16.0


## La rejilla se rellena por rectángulos: cada celda debe quedar igual que mirándola una a una.
func test_nav_grid_matches_the_cell_by_cell_rule() -> void:
	var area: Rect2 = Rect2(0.0, 0.0, 800.0, 640.0)
	var door: Rect2 = Rect2(400.0, 60.0, 24.0, 200.0)
	var blockers: Array[Rect2] = [Rect2(96.0, 72.0, 160.0, 40.0), Rect2(-40.0, 300.0, 200.0, 33.5), door]
	var nav: NavGrid = NavGrid.new(area, blockers, RADIUS)
	_check_cells(nav, area, blockers)
	blockers.erase(door)
	nav.clear_rect(door, RADIUS, blockers)
	_check_cells(nav, area, blockers)


func _check_cells(nav: NavGrid, area: Rect2, blockers: Array[Rect2]) -> void:
	var wrong: int = 0
	var half: Vector2 = Vector2.ONE * NavGrid.CELL_SIZE * 0.5
	for x: int in int(area.size.x / NavGrid.CELL_SIZE):
		for y: int in int(area.size.y / NavGrid.CELL_SIZE):
			var point: Vector2 = Vector2(x, y) * NavGrid.CELL_SIZE + half
			var free: bool = area.grow(-RADIUS).has_point(point)
			for blocker: Rect2 in blockers:
				free = free and not blocker.grow(RADIUS).has_point(point)
			if nav.is_walkable(point) != free:
				wrong += 1
	assert_int(wrong).is_equal(0)


## Un grupo que arranca a la vez reparte sus pasos; el jugador pisa al momento.
func test_a_group_does_not_step_on_the_same_frame() -> void:
	var waits: Dictionary = {}
	for index: int in 12:
		var steps: FootstepAudio = _steps(true)
		steps.tick(0.016, 100.0, false, false)
		waits[steps._cooldown] = true
	assert_int(waits.size()).is_greater(6)
	var own: FootstepAudio = _steps(false)
	own.tick(0.016, 100.0, false, false)
	assert_float(own._cooldown).is_equal(FootstepAudio.WALK_INTERVAL)


func _steps(occludable: bool) -> FootstepAudio:
	var steps: FootstepAudio = FootstepAudio.new()
	steps.occludable = occludable
	add_child(steps)
	auto_free(steps)
	return steps


## Al crecer se quitan los cinco esqueletos, no solo tres: antes fallaba al mirar al norte.
func test_reset_rigs_keeps_a_slot_for_every_view() -> void:
	var guard: Guard = auto_free(Guard.new())
	guard.visual.reset_rigs()
	assert_int(guard.visual._rigs.size()).is_equal(GuardVisual.VIEW_SUFFIX.size())
	assert_object(guard.visual.rig).is_null()
