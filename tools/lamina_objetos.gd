extends SceneTree
## Lámina con todos los objetos sueltos a su tamaño real, entre vecinos y con el protagonista,
## para revisar de un vistazo dibujo y proporciones. Con ventana:
## SALIDA=/tmp/lamina.png xvfb-run -s "-screen 0 1920x1080x24" godot --rendering-driver opengl3 --path . -s tools/lamina_objetos.gd

const COLUMNS: int = 16
const CELL: Vector2 = Vector2(66.0, 80.0)
const GROUND: Texture2D = preload("res://art/shared/suelo_ciudad.png")
const ZOOM: float = 1.75


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var sheet: Node2D = Node2D.new()
	sheet.scale = Vector2.ONE * ZOOM
	root.add_child(sheet)
	var names: Array[String] = []
	for file: String in DirAccess.get_files_at(PropArt.FOLDER):
		if file.ends_with(".svg.import"):
			names.append(file.trim_suffix(".svg.import"))
	sheet.draw.connect(_paint.bind(sheet, names))
	sheet.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("SALIDA"))
	quit()


func _paint(sheet: Node2D, names: Array[String]) -> void:
	sheet.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sheet.draw_texture_rect(GROUND, Rect2(0.0, 0.0, 1200.0, 700.0), true)
	var cell: int = 0
	for index: int in range(names.size()):
		if index % 7 == 0:
			var race: String = PropArt.CHARACTER_ART[(index / 7) % PropArt.CHARACTER_ART.size()]
			_put(sheet, cell, [race, 77.0, 77.0])
			cell += 1
		_put(sheet, cell, [names[index], 42.0, 37.2])
		cell += 1


func _put(sheet: Node2D, cell: int, entry: Array) -> void:
	sheet.draw_set_transform(Vector2(float(cell % COLUMNS) + 0.5, float(cell / COLUMNS) + 0.95) * CELL)
	PropArt.draw_entry(sheet, entry)
