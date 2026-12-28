extends GdUnitTestSuite
## Piezas con opinión (ADR 0069).

var zone: ZoneBase
var opinions: PieceOpinions


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/taller.json"))
	zone.world_mode = true
	add_child(zone)
	get_tree().paused = false
	opinions = zone.opinions
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _wear(slot: ModularBody.Slot, race: String) -> BodyPiece:
	var piece: BodyPiece = BodyPiece.new(ModularBody.kind_of(slot))
	opinions.give(piece, race)
	zone.player.body._equipped[slot] = piece
	return piece


func _enemy_of(race: String) -> Guard:
	for enemy: Guard in zone.guards():
		if enemy.detector.faction == race:
			return enemy
	return null


func test_loyal_arms_only_refuse_their_own() -> void:
	for slot: ModularBody.Slot in PieceOpinions.ARMS:
		_wear(slot, "jubilado")
	assert_bool(opinions.refuses(_enemy_of("jubilado"))).is_true()
	assert_bool(opinions.refuses(_enemy_of("mohocrata"))).is_false()
	var enemy: Guard = _enemy_of("jubilado")
	var health: float = enemy.health
	assert_bool(zone.combat.strike(enemy)).is_false()
	assert_float(enemy.health).is_equal(health)


func test_loyal_arms_fool_their_own_race() -> void:
	var arm: BodyPiece = _wear(ModularBody.Slot.ARM_MAIN_LEFT, "jubilado")
	assert_str(arm.description).contains(SpeciesCatalog.plural("jubilado"))
	var player: Player = zone.player
	assert_float(player.stealth_factor_for("jubilado")).is_less(player.stealth_factor_for("mohocrata"))


func test_coward_legs_run_and_give_the_controls_back() -> void:
	_wear(ModularBody.Slot.LEG_LEFT, "mohocrata")
	opinions.flee()
	assert_bool(zone.player.controls_locked).is_true()
	assert_bool(zone.player.has_path()).is_true()
	opinions._physics_process(PieceOpinions.FLEE_TIME + 0.1)
	assert_bool(zone.player.controls_locked).is_false()


func test_the_snitch_warns_out_loud_once() -> void:
	_wear(ModularBody.Slot.HEAD, "jubilado")
	var enemy: Guard = zone.guards()[0]
	enemy.passive = false
	enemy.detector.meter = 0.6
	var heard: Array = []
	zone.noise_bus.noise_emitted.connect(func(_at: Vector2, radius: float) -> void: heard.append(radius))
	opinions._physics_process(1.0)
	opinions._physics_process(1.0)
	assert_array(heard).is_equal([PieceOpinions.SNITCH_NOISE])


func test_objects_have_no_opinion_and_it_is_saved() -> void:
	var piece: BodyPiece = BodyPiece.new(BodyPiece.Kind.ARM)
	for _i: int in range(30):
		opinions.maybe_give(piece, "")
	assert_str(piece.opinion).is_empty()
	opinions.give(piece, "jubilado")
	var copy: BodyPiece = BodyPiece.from_dict(piece.to_dict())
	assert_str(copy.opinion).is_equal(PieceOpinions.LOYAL)
	assert_str(copy.origin).is_equal("jubilado")
