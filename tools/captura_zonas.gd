extends SceneTree
## Captura y mide zonas ya montadas, de día y de noche. Con ventana:
## ZONAS=paso,taller SALIDA=/tmp/cap xvfb-run -s "-screen 0 1920x1080x24" godot --rendering-driver opengl3 --fixed-fps 60 --path . -s tools/captura_zonas.gd
## Sin ZONAS recorre las 24. HORAS=12,23 elige las horas y PUNTO=x,y, el sitio.
## Con gráfica por software solo valen las proporciones entre versiones.

const DAY_START: int = 1798329600
const SAMPLES: int = 60

var _out: String = "/tmp/cap"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	SaveSystem.path = "user://captura_zonas.json"
	SaveSystem.delete_all()
	Sandbox.session_started = true
	Sandbox.forced_seed = 5
	BattleDirector.auto_start = false
	if OS.has_environment("SALIDA"):
		_out = OS.get_environment("SALIDA")
	DirAccess.make_dir_recursive_absolute(_out)
	var ids: PackedStringArray = OS.get_environment("ZONAS").split(",", false)
	if ids.is_empty():
		for file: String in DirAccess.get_files_at("res://data/zones"):
			ids.append(file.get_basename())
	var hours: PackedStringArray = OS.get_environment("HORAS").split(",", false)
	if hours.is_empty():
		hours = PackedStringArray(["12", "23"])
	for id: String in ids:
		for hour: String in hours:
			await _capture(id, int(hour))
	SaveSystem.delete_all()
	quit()


func _capture(id: String, hour: int) -> void:
	RenderingServer.render_loop_enabled = false
	WorldCalendar.forced_local_unix = DAY_START + hour * 3600
	DespliegueCeroZone.forced_hour = hour
	var own: String = "res://scenes/%s/%s_zone.tscn" % [id, id]
	var scene: String = own if ResourceLoader.exists(own) else "res://scenes/zones/zone.tscn"
	var started: int = Time.get_ticks_usec()
	var zone: ZoneBase = (load(scene) as PackedScene).instantiate()
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	root.add_child(zone)
	var mounted: float = float(Time.get_ticks_usec() - started) / 1000.0
	await create_timer(0.5).timeout
	for enemy: Guard in zone.hostile_actors():
		enemy.set_passive(true)
	if OS.has_environment("PUNTO"):
		var spot: PackedStringArray = OS.get_environment("PUNTO").split(",")
		zone.player.global_position = Vector2(float(spot[0]), float(spot[1]))
	await create_timer(0.7).timeout
	RenderingServer.render_loop_enabled = true
	for _index: int in range(5):
		await RenderingServer.frame_post_draw
	var calls: float = 0.0
	var from: int = Time.get_ticks_usec()
	for _index: int in range(SAMPLES):
		await RenderingServer.frame_post_draw
		calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	print("ZONA %-16s hora=%2d montar=%6.0f ms fotograma=%6.1f ms llamadas=%4.0f" % [
		id, hour, mounted, float(Time.get_ticks_usec() - from) / 1000.0 / SAMPLES, calls / SAMPLES,
	])
	root.get_texture().get_image().save_png("%s/%s_%02d.png" % [_out, id, hour])
	zone.queue_free()
	await process_frame
