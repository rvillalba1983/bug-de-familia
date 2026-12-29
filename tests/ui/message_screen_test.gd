extends GdUnitTestSuite
## Con las 24 zonas conocidas, el menú de viaje rápido se salía de la pantalla.


func test_a_long_list_fits_on_the_screen() -> void:
	for count: int in [3, 24]:
		var screen: MessageScreen = auto_free(MessageScreen.new())
		add_child(screen)
		var entries: Array = []
		for index: int in range(count):
			entries.append(["Zona con un nombre largo %d" % index, func() -> void: pass])
		screen.setup("UI_FAST_TRAVEL_BACK", entries)
		await get_tree().process_frame
		await get_tree().process_frame
		var view: Rect2 = Rect2(0.0, 0.0, 1920.0, 1080.0)
		assert_int(screen.options.size()).is_equal(count)
		for button: Button in screen.options:
			assert_bool(view.encloses(button.get_global_rect())).is_true()
