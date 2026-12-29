class_name StrangeDeath
extends Node2D
## Muerte extraña de un habitante (P-27): al caer, este nodo dibuja el cuerpo en su lugar y lo
## rompe, lo congela o lo manda a la luna. Al acabar deja los restos hasta que se retira el
## cadáver. Solo es dibujo: no cambia reglas, colisiones ni tiempos.

const SHADER: Shader = preload("res://combat/death.gdshader")

var texture: Texture2D
var shapes: DeathShapes
## Sube cada vez que cambia el dibujo, para que la tercera persona sepa cuándo rehacerlo.
var version: int = 0

var _moves: DeathMoves
var _time: float = 0.0
var _duration: float = 0.0


## Hace falta el dibujo entero del personaje. Quien no lo tiene cae de la forma corriente.
static func can_play(death: Dictionary, guard: Guard) -> bool:
	var effect: String = str(death["effect"])
	return DeathMoves.has(effect) and _art_of(guard) != null


static func _art_of(guard: Guard) -> Texture2D:
	var views: Array[Texture2D] = guard.visual.art_views
	if views.is_empty():
		return null
	var facing: Vector2 = Vector2.from_angle(guard.detector.facing_angle)
	return views[mini(GuardVisual.view_for(facing), views.size() - 1)]


func play(death: Dictionary, guard: Guard) -> void:
	texture = _art_of(guard)
	var facing: Vector2 = Vector2.from_angle(guard.detector.facing_angle)
	var height: float = guard.visual.art_height()
	var size: Vector2 = Vector2(height * texture.get_size().aspect(), height)
	var frame: Rect2 = Rect2(Vector2(-size.x * 0.5, -height * GuardVisual.ART_FEET), size)
	shapes = DeathShapes.new(frame, GuardVisual.is_mirrored(facing))
	var look: ShaderMaterial = ShaderMaterial.new()
	look.shader = SHADER
	material = look
	_duration = float(death["effect_duration"])
	var blood: Color = guard.visual.body_color if guard.visual.body_color.a > 0.0 else GuardVisual.COLOR_BODY
	## Semilla propia: el dibujo no gasta números de la partida.
	var own_seed: int = hash(str(death["effect"])) + int(guard.global_position.x + guard.global_position.y * 10.0)
	_moves = DeathMoves.new(shapes, str(death["effect"]), Color(str(death["effect_color"])), blood, own_seed)
	_shout(str(death["cry"]), float(death["cry_at"]), height)
	_refresh()


func is_over() -> bool:
	return _time >= _duration


func _process(delta: float) -> void:
	_time = minf(_time + delta, _duration)
	_refresh()
	if is_over():
		set_process(false)


func _refresh() -> void:
	shapes.clear()
	_moves.paint(_time)
	version += 1
	queue_redraw()


func _draw() -> void:
	if shapes == null or shapes.points.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(
		get_canvas_item(), PackedInt32Array(range(shapes.points.size())), shapes.points,
		shapes.colors, shapes.uvs, PackedInt32Array(), PackedFloat32Array(), texture.get_rid()
	)


## El grito de tebeo cuelga del personaje, como un bocadillo, para verse en las dos vistas.
func _shout(text: String, at: float, height: float) -> void:
	var cry: DeathCry = DeathCry.new()
	cry.position = Vector2(0.0, -height * 1.35)
	cry.setup(text, at, height)
	get_parent().add_child(cry)
