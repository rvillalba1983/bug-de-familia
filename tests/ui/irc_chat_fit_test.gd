extends GdUnitTestSuite
## El último mensaje del chat tiene que verse entero, por largos que sean los anteriores.


func test_the_newest_message_always_fits() -> void:
	for scale: float in GameSettings.TEXT_SCALES:
		GameSettings.text_scale = scale
		var chat: IrcChat = auto_free(IrcChat.new())
		chat.team = AiTeam.new()
		add_child(chat)
		for index: int in range(6):
			chat.add_message("siestaware", "Una frase larguísima de las que sueltan las cabezas cuando se aburren. ".repeat(2) + str(index))
		assert_int(chat.log_view.get_content_height()).is_less_equal(int(chat.log_view.size.y))
		assert_str(chat.lines()[-1]).contains("5")
	GameSettings.text_scale = 1.0
