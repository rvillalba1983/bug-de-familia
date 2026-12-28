extends GdUnitTestSuite
## Piezas abandonadas: se dibujan con las formas del protagonista (ADR 0085).

const ARM_SLOTS: Array[ModularBody.Slot] = [ModularBody.Slot.ARM_MAIN_LEFT, ModularBody.Slot.ARM_MAIN_RIGHT]


func _pickup(id: String, kind: Interactable.Kind, at: Vector2) -> Interactable:
	var item: Interactable = auto_free(Interactable.new())
	item.setup(id, kind, at)
	return item


func test_every_look_has_a_drawing() -> void:
	for kind: int in BodyPiece.VISUAL_VARIANTS:
		for variant: int in range(int(BodyPiece.VISUAL_VARIANTS[kind])):
			for upright: bool in [false, true]:
				var mesh: ArrayMesh = LoosePiece._mesh(kind as BodyPiece.Kind, variant, upright)
				assert_int(mesh.get_surface_count()).is_equal(1)
				var size: Vector3 = mesh.get_aabb().size
				assert_float(maxf(size.x, size.y)).is_between(LoosePiece.LENGTH * 0.6, LoosePiece.LENGTH * 1.6)


func test_look_depends_on_the_place_and_repeats() -> void:
	var first: Interactable = _pickup("pickup_arm_1", Interactable.Kind.PICKUP_ARM, Vector2(2800.0, 1600.0))
	var again: Interactable = _pickup("pickup_arm_1", Interactable.Kind.PICKUP_ARM, Vector2(2800.0, 1600.0))
	assert_int(first.piece_variant).is_greater(0)
	assert_int(first.piece_variant).is_equal(again.piece_variant)
	var looks: Dictionary = {}
	for index: int in range(24):
		var other: Interactable = _pickup("pickup_arm_1", Interactable.Kind.PICKUP_ARM, Vector2(400.0 * index, 900.0))
		looks[other.piece_variant] = true
	assert_int(looks.size()).is_greater(6)


func test_you_keep_the_look_you_saw() -> void:
	TestSupport.reset_session()
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/sandbox/sandbox.tscn")
	var sandbox: Sandbox = runner.scene()
	sandbox.set_enemies_active(false)
	var item: Interactable = sandbox.items[Sandbox.ID_PICKUP_ARM]
	item.activate()
	var looks: Array = []
	for slot: ModularBody.Slot in ARM_SLOTS:
		for spare: BodyPiece in sandbox.player.body.spares(slot):
			looks.append(spare.visual_variant)
	assert_array(looks).contains([item.piece_variant])
	get_tree().paused = false


func test_every_rare_piece_on_the_ground_has_its_own_drawing() -> void:
	for id: String in RarePieces.load_all():
		if not RarePieces.is_boss(id):
			assert_bool(ResourceLoader.exists(PropArt.FOLDER + RarePieces.ITEM_PREFIX + id + ".svg")).is_true()
