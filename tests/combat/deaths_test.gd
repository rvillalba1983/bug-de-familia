extends GdUnitTestSuite
## Muertes bestiales (P-27): catálogo, reparto por semilla y efectos sin romper la partida.

const SEED: int = 1234

var _runner: GdUnitSceneRunner
var _sandbox: Sandbox


func before_test() -> void:
	TestSupport.reset_session()
	_runner = scene_runner("res://scenes/sandbox/sandbox.tscn")
	_sandbox = _runner.scene()
	_sandbox.set_enemies_active(false)


func after_test() -> void:
	get_tree().paused = false


func test_catalog_has_all_deaths_with_required_fields() -> void:
	var expected: Array[String] = [
		"caida", "trozos", "cohete", "confeti", "congelado", "estatua", "muelle",
		"apagon", "oxidacion", "origami", "burbujas", "prensa", "dispersion",
	]
	for id: String in expected:
		var death: Dictionary = DeathCatalog.entry(id)
		assert_str(str(death["animation"])).is_equal("caer")
		assert_str(str(death["effect"])).is_not_empty()
		assert_float(float(death["corpse_time"])).is_greater(0.0)
		assert_float(float(death["effect_duration"])).is_greater_equal(0.0)


func test_pick_is_reproducible_with_seed() -> void:
	var ids: Array = ["trozos", "cohete", "confeti", "congelado", "estatua", "muelle", "apagon"]
	var rng_a: RandomNumberGenerator = RandomNumberGenerator.new()
	var rng_b: RandomNumberGenerator = RandomNumberGenerator.new()
	rng_a.seed = SEED
	rng_b.seed = SEED
	for i: int in range(20):
		var a: Dictionary = DeathCatalog.pick(ids, rng_a)
		var b: Dictionary = DeathCatalog.pick(ids, rng_b)
		assert_str(str(a["effect"])).is_equal(str(b["effect"]))


func test_pick_consumes_rng_only_when_several_options() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	var before: int = rng.state
	DeathCatalog.pick(["caida"], rng)
	assert_int(rng.state).is_equal(before)
	DeathCatalog.pick(["trozos", "cohete"], rng)
	assert_int(rng.state).is_not_equal(before)


func test_each_species_has_generic_and_own_death() -> void:
	var own: Dictionary = {
		"jubilado": "apagon",
		"mohocrata": "oxidacion",
		"plegado": "origami",
		"eco": "burbujas",
		"grux": "prensa",
		"manada": "dispersion",
	}
	var generics: Array[String] = ["trozos", "cohete", "confeti", "congelado", "estatua", "muelle"]
	for species: String in own:
		var deaths: Array = SpeciesCatalog.deaths(species)
		for g: String in generics:
			assert_bool(deaths.has(g)).is_true()
		assert_bool(deaths.has(own[species])).is_true()


## El guardia del banco de pruebas es un círculo: se le pone el dibujo de una raza.
func _dressed(id: String) -> Guard:
	var guard: Guard = _sandbox.guard
	guard.visual.art_views = GuardVisual.load_views("res://art/shared/", "grux")
	guard.death = DeathCatalog.entry(id)
	return guard


func _strange_ids() -> Array[String]:
	var ids: Array[String] = DeathCatalog.ids()
	ids.erase(DeathCatalog.DEFAULT_ID)
	return ids


func test_every_strange_death_has_its_moves_and_leaves_remains() -> void:
	var frame: Rect2 = Rect2(-20.0, -37.0, 40.0, 40.0)
	for id: String in _strange_ids():
		var death: Dictionary = DeathCatalog.entry(id)
		assert_bool(DeathMoves.has(str(death["effect"]))).is_true()
		assert_str(str(death["cry"])).is_not_empty()
		var shapes: DeathShapes = DeathShapes.new(frame, false)
		var moves: DeathMoves = DeathMoves.new(shapes, id, Color.WHITE, Color.RED, SEED)
		var duration: float = float(death["effect_duration"])
		var time: float = 0.0
		while time <= duration:
			shapes.clear()
			moves.paint(time)
			assert_int(shapes.points.size()).override_failure_message("%s a los %.2f s" % [id, time]).is_greater(0)
			assert_int(shapes.points.size() % 3).is_equal(0)
			assert_int(shapes.uvs.size()).is_equal(shapes.points.size())
			for at: Vector2 in shapes.points:
				if not at.is_finite():
					fail("%s: punto no válido a los %.2f s" % [id, time])
					return
			time += 0.05
		shapes.clear()
		moves.paint(duration)
		## Los restos quedan junto a donde cayó, que es donde se convierten.
		var near: bool = false
		for at: Vector2 in shapes.points:
			near = near or at.length() < frame.size.y
		assert_bool(near).override_failure_message("%s no deja restos" % id).is_true()


func test_strange_death_replaces_the_body_without_moving_the_guard() -> void:
	for id: String in ["cohete", "muelle", "origami", "prensa"]:
		var guard: Guard = _dressed(id)
		guard.state = Guard.State.PATROL
		var at: Vector2 = guard.global_position
		guard.die_quietly()
		assert_object(guard.visual.strange).is_not_null()
		await get_tree().create_timer(0.5).timeout
		assert_vector(guard.global_position).is_equal(at)
		assert_vector(guard.scale).is_equal(Vector2.ONE)
		assert_bool(guard.can_be_converted()).is_true()
		guard.visual.strange.queue_free()
		guard.visual.strange = null


func test_strange_death_stops_working_when_it_ends() -> void:
	var guard: Guard = _dressed("apagon")
	guard.die_quietly()
	var strange: StrangeDeath = guard.visual.strange
	strange._process(60.0)
	assert_bool(strange.is_over()).is_true()
	assert_bool(strange.is_processing()).is_false()


func test_falling_keeps_corpse_time() -> void:
	var guard: Guard = _dressed("confeti")
	guard.die_quietly()
	assert_int(guard.state).is_equal(Guard.State.DOWN)
	assert_float(guard._corpse_time).is_equal(float(guard.death["corpse_time"]))


func test_plain_fall_and_characters_without_art_keep_their_body() -> void:
	var guard: Guard = _dressed(DeathCatalog.DEFAULT_ID)
	assert_bool(StrangeDeath.can_play(guard.death, guard)).is_false()
	guard.visual.art_views = []
	assert_bool(StrangeDeath.can_play(DeathCatalog.entry("cohete"), guard)).is_false()
