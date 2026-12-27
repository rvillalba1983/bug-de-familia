extends GdUnitTestSuite


func _hud() -> BodyHud:
	var hud: BodyHud = auto_free(BodyHud.new())
	hud.body = ModularBody.new()
	add_child(hud)
	return hud


func test_wear_color_goes_from_green_to_red() -> void:
	assert_object(ProtagonistArt.wear_color(1.0)).is_equal(Palette.ACIDO)
	assert_object(ProtagonistArt.wear_color(0.5)).is_equal(Palette.OBRA)
	assert_object(ProtagonistArt.wear_color(0.0)).is_equal(Palette.ROSA)


func test_sudden_damage_marks_only_that_piece() -> void:
	var hud: BodyHud = _hud()
	var arm: BodyPiece = hud.body.equipped(ModularBody.Slot.ARM_MAIN_LEFT)
	arm.durability -= 30.0
	hud.body.changed.emit()
	assert_bool(hud.was_just_hit(ModularBody.Slot.ARM_MAIN_LEFT)).is_true()
	assert_bool(hud.was_just_hit(ModularBody.Slot.HEAD)).is_false()


func test_slow_wear_does_not_look_like_a_hit() -> void:
	var hud: BodyHud = _hud()
	hud.body.equipped(ModularBody.Slot.LEG_LEFT).durability -= 0.5
	hud.body.changed.emit()
	assert_bool(hud.was_just_hit(ModularBody.Slot.LEG_LEFT)).is_false()


func test_hit_mark_expires() -> void:
	var hud: BodyHud = _hud()
	hud.body.equipped(ModularBody.Slot.HEAD).durability -= 30.0
	hud.body.changed.emit()
	hud._process(BodyHud.HIT_TIME + 0.1)
	assert_bool(hud.was_just_hit(ModularBody.Slot.HEAD)).is_false()


## Cuántas veces se redibuja mientras `change` avisa de un cambio por fotograma.
func _redraws(hud: BodyHud, frames: int, change: Callable) -> int:
	await get_tree().process_frame
	await get_tree().process_frame
	var count: Array[int] = [0]
	var counter: Callable = func() -> void: count[0] += 1
	hud.draw.connect(counter)
	for _frame: int in range(frames):
		change.call()
		hud.body.changed.emit()
		await get_tree().process_frame
	await get_tree().process_frame
	hud.draw.disconnect(counter)
	return count[0]


## Andar gasta las piernas en cada paso: redibujar cada vez costaba más que el resto del juego.
func test_walking_wear_does_not_redraw_every_frame() -> void:
	var hud: BodyHud = _hud()
	var leg: BodyPiece = hud.body.equipped(ModularBody.Slot.LEG_LEFT)
	var count: int = await _redraws(hud, 30, func() -> void: leg.durability -= 0.01)
	assert_int(count).is_less_equal(1)


func test_visible_wear_and_new_spares_redraw() -> void:
	var hud: BodyHud = _hud()
	var leg: BodyPiece = hud.body.equipped(ModularBody.Slot.LEG_LEFT)
	assert_int(await _redraws(hud, 1, func() -> void: leg.durability -= 1.9)).is_equal(1)
	hud.body.spares(ModularBody.Slot.HEAD).clear()
	hud.body.changed.emit()
	var spare: BodyPiece = BodyPiece.from_dict(hud.body.equipped(ModularBody.Slot.HEAD).to_dict())
	assert_int(await _redraws(hud, 1, func() -> void:
		hud.body.spares(ModularBody.Slot.HEAD).append(spare)
	)).is_equal(1)


func test_changing_body_listens_only_to_the_new_one() -> void:
	var hud: BodyHud = _hud()
	var old: ModularBody = hud.body
	hud.body = ModularBody.new()
	assert_bool(old.changed.is_connected(hud._on_body_changed)).is_false()
	assert_bool(hud.body.changed.is_connected(hud._on_body_changed)).is_true()


func test_el_lateral_tiene_un_solo_ancho() -> void:
	assert_float(BodyHud.PLATE.size.x).is_equal(IrcChat.AREA.size.x)
	assert_float(ControlsWindow.AREA.size.x).is_equal(IrcChat.AREA.size.x)
	assert_float(BodyHud.PLATE.position.x).is_equal(IrcChat.AREA.position.x)


func test_la_informacion_cubre_todas_las_zonas() -> void:
	assert_int(BodyHud.ROWS.size()).is_equal(ModularBody.Slot.size())
