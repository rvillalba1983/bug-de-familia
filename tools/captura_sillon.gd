extends SceneTree
## Capturas de una batalla vista desde el sillón (ADR 0118). Necesita pantalla o xvfb-run, y --fixed-fps 60.
## ZONA, SALIDA, HORA (12), SEGUNDOS entre capturas (4) y CUANTAS (4). Usa su propio guardado.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	SaveSystem.path = "user://captura_sillon_%s.json" % _env("ZONA", "despliegue_cero")
	SaveSystem.delete_all()
	Sandbox.session_started = true
	Sandbox.forced_seed = 77
	ViewGags.auto_play = false
	WorldCalendar.forced_local_unix = 1798329600 + int(_env("HORA", "12")) * 3600
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var manager: ZoneManager = ZoneManager.new()
	manager.setup(host)
	root.add_child(manager)
	manager.start(_env("ZONA", "despliegue_cero"))
	await create_timer(1.5).timeout
	var zone: ZoneBase = manager.current_zone
	paused = false
	print("empieza: ", zone.battles.begin())
	zone.battles.choose(2)
	for index: int in range(int(_env("CUANTAS", "4"))):
		## Solo se dibuja lo que se guarda: necesita --fixed-fps 60 para que el tiempo cuadre.
		RenderingServer.render_loop_enabled = false
		await create_timer(float(_env("SEGUNDOS", "4"))).timeout
		RenderingServer.render_loop_enabled = true
		for frame: int in range(5):
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%d.png" % [_env("SALIDA", "."), zone.zone_definition().id, index])
	SaveSystem.delete_all()
	quit()


func _env(key: String, fallback: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else fallback
