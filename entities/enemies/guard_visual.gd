class_name GuardVisual
extends RefCounted
## Aspecto de un guardia: círculo provisional, imágenes por vista o esqueleto animado.

const COLOR_BODY: Color = Color("#3f7fd0")
const COLOR_SHOOTER: Color = Color("#3fb0a0")
const COLOR_DOWN: Color = Color("#505868")
const COLOR_WINDUP: Color = Color(1.0, 0.2, 0.15, 0.85)
const COLOR_ALERT: Color = Color("#e04040")
const COLOR_FALLEN: Color = Color(0.5, 0.5, 0.6)
const COLOR_ART_SHADOW: Color = Color(0.0, 0.0, 0.0, 0.4)
const ART_HEIGHT: float = 77.0
## Al llegar a un barrio lleno, los esqueletos se montan poco a poco. Quien espera se ve con
## su dibujo entero, sin animar.
const BUILDS_PER_FRAME: int = 3
## Altura de los pies dentro del dibujo, medida desde arriba.
const ART_FEET: float = 0.93
const LOAD_HEIGHT: float = 14.0
const LOAD_AT: float = 0.84
## Vistas dibujadas, en el orden de `VIEW_SUFFIX`. Las de poniente son espejos.
const VIEW_SOUTH: int = 0
const VIEW_SOUTHEAST: int = 1
const VIEW_EAST: int = 2
const VIEW_NORTHEAST: int = 3
const VIEW_NORTH: int = 4
const VIEW_SUFFIX: Array[String] = ["", "_se", "_e", "_ne", "_n"]
## Vista dibujada por octante de `octant_of`, en el orden de `Player.octant_of`:
## 0 este, 1 sureste, 2 sur, 3 suroeste, 4 oeste, 5 noroeste, 6 norte, 7 nordeste.
const VIEW_BY_OCTANT: Array[int] = [
	VIEW_EAST, VIEW_SOUTHEAST, VIEW_SOUTH, VIEW_SOUTHEAST,
	VIEW_EAST, VIEW_NORTHEAST, VIEW_NORTH, VIEW_NORTHEAST,
]

## Vistas sur, sureste, este, nordeste y norte, en ese orden. El oeste, el suroeste
## y el noroeste reflejan la lateral correspondiente.
## Si está vacío se dibuja el círculo de color.
var art_views: Array[Texture2D] = []
## Carpeta base de piezas con huesos; vacía si este personaje no las tiene.
var rig_folder: String = ""
var body_color: Color = Color.TRANSPARENT
## Escala visual individual (solo habitantes); no altera colisiones ni alcances.
var individual_scale: float = 1.0
## Deformación pasajera de quien no tiene esqueleto, por ejemplo al plegarse.
var bend: Vector2 = Vector2.ONE
## Esqueleto de la vista actual. Hay uno por vista y se crean al necesitarlos.
var rig: EnemyRig
## Fotograma de la acción actual para el atlas (P-25, provisional).
var frames: ActionFrame = ActionFrame.new()
## Padre de los esqueletos, en los pies: deforma y destella a todos a la vez.
var rig_root: Node2D
## Muerte extraña en marcha o sus restos: se ve en lugar del cuerpo.
var strange: StrangeDeath

## Lo que lleva en la cabeza de un sitio a otro; vacío si nada.
var carried: String = ""

var _load: Sprite2D
var _guard: Guard
var _rigs: Array[EnemyRig] = [null, null, null, null, null]
var _rig_view: int = VIEW_SOUTH
var _was_alert: bool = false
## Lo que se dibujó la última vez: mientras no cambie, no se vuelve a dibujar.
var _drawn_look: int = -1
var _drawn_health: float = -1.0
## Esqueletos montados en este fotograma, entre todos los personajes.
static var _build_frame: int = -1
static var _built: int = 0


func _init(guard: Guard) -> void:
	_guard = guard


## Lleva un objeto encima de la cabeza, que se ve desde cualquier lado. Vacío, lo suelta.
func carry(art: String) -> void:
	if art == carried:
		return
	carried = art
	if art.is_empty():
		_load.queue_free()
		_load = null
		return
	if _load == null:
		_load = Sprite2D.new()
		_guard.add_child(_load)
	_load.texture = PropArt.texture(art)
	_load.scale = Vector2.ONE * LOAD_HEIGHT / float(_load.texture.get_height())
	_load.position = Vector2(0.0, -load_height() - LOAD_HEIGHT * 0.5)


func load_height() -> float:
	return art_height() * LOAD_AT


## Octante de la dirección, con el mismo criterio que `Player.octant_of`.
static func octant_of(direction: Vector2) -> int:
	return posmod(roundi(direction.angle() / (TAU / 8.0)), 8)


## Vista dibujada para esa dirección: ocho octantes sobre cinco vistas.
static func view_for(direction: Vector2) -> int:
	return VIEW_BY_OCTANT[octant_of(direction)]


## Las tres vistas laterales también se dibujan espejadas hacia poniente.
static func is_side(view: int) -> bool:
	return view == VIEW_SOUTHEAST or view == VIEW_EAST or view == VIEW_NORTHEAST


## Cierto si esa dirección se dibuja con la vista lateral espejada.
static func is_mirrored(direction: Vector2) -> bool:
	return direction.x < 0.0 and is_side(view_for(direction))


## Carga las cinco vistas de `base` desde `folder`.
## Desde P-52 el arte dibuja las cinco: no hay respaldo entre vistas, así que un
## archivo que falte deja la textura nula y lo cazan las pruebas de `tests/art`.
static func load_views(folder: String, base: String) -> Array[Texture2D]:
	var views: Array[Texture2D] = []
	for view: int in VIEW_SUFFIX.size():
		var tex: Texture2D = _view_texture(folder, base, view)
		if tex != null:
			views.append(tex)
		else:
			views.append(null)
	return views


static func _view_texture(folder: String, base: String, view: int) -> Texture2D:
	var path: String = folder + base + VIEW_SUFFIX[view] + ".svg"
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func draw() -> void:
	_update_action_frame()
	if _guard.state == Guard.State.DOWN:
		_draw_down()
		return
	if not art_views.is_empty():
		_draw_art()
	else:
		_draw_placeholder()
	_draw_windup()
	_draw_health()
	_draw_action_frame()


## Con esqueleto, el cuerpo se mueve solo: aquí solo cambian la sombra, la vida y el icono.
func needs_redraw() -> bool:
	if _guard.attack.windup_left > 0.0:
		return true
	## Quien no tiene esqueleto se mueve deformando su dibujo, a la mitad de fotogramas.
	if rig == null and Engine.get_physics_frames() % 2 == 0 and BodyPose.is_moving(_guard):
		return true
	_update_action_frame()
	var look: int = int(_guard.state) * 64 + frames.current_index() * 2 + (1 if rig != null else 0)
	if rig == null and not art_views.is_empty():
		look = look * 8 + octant_of(Vector2.from_angle(_guard.detector.facing_angle))
	look = look * 4 + (2 if BodyPose.is_moving(_guard) else 0) + (1 if frames.action != ActionFrameCatalog.DEFAULT else 0)
	if look == _drawn_look and _guard.health == _drawn_health:
		return false
	_drawn_look = look
	_drawn_health = _guard.health
	return true


## Elige vista y animación según el estado. Caído, conserva la vista en la que cayó.
func update_rig() -> void:
	## Las especies sin esqueleto (solo vistas planas) no montan rig.
	if rig_folder == "" or not EnemyRigData.VIEWS.has(rig_folder.get_file()):
		return
	var state: Guard.State = _guard.state
	var facing: Vector2 = Vector2.from_angle(_guard.detector.facing_angle)
	if state != Guard.State.DOWN or rig == null:
		_show_view(view_for(facing))
	if rig == null:
		return
	if is_side(_rig_view):
		var flipped: bool = facing.x < 0.0 and state != Guard.State.DOWN
		rig.scale.x = absf(rig.scale.x) * (-1.0 if flipped else 1.0)
	rig.modulate = tint()
	if state == Guard.State.DOWN:
		rig.show_animation(StringName(str(_guard.death["animation"])))
	elif state == Guard.State.ALERT and not _was_alert:
		rig.show_animation(EnemyRig.ALERT)
	elif state != Guard.State.ALERT or not rig.player.is_playing():
		rig.rhythm = _guard.rhythm()
		rig.show_animation(calm_animation(_guard))
	_was_alert = state == Guard.State.ALERT


## Lo que hace quien no está en guardia: andar, su gesto o nada.
static func calm_animation(guard: Guard) -> StringName:
	if guard.velocity.length() > 1.0:
		return EnemyRig.WALK
	return EnemyRig.IDLE if guard.gesture().is_empty() else guard.gesture()


## Lo que se ve y se anima, según esté o no cerca de la cámara.
func set_seen(seen: bool) -> void:
	if rig != null:
		rig.player.active = seen
	set_visible(seen)


## Muestra u oculta de golpe el subárbol de esqueletos (P-30). No toca los flags
## `visible` de cada vista ni el estado del `AnimationPlayer`. Seguro sin `rig_root`
## (especies sin esqueleto o guardia que aún no ha montado ninguno): no crea nada.
func set_visible(value: bool) -> void:
	value = value and strange == null
	if rig_root == null or rig_root.visible == value:
		return
	rig_root.visible = value


## Acción según el estado del ataque (P-25). Provisional.
static func action_for(windup_left: float, hit_timer: float) -> String:
	if windup_left > 0.0:
		return "ataque"
	if hit_timer > 0.0:
		return "recarga"
	return ActionFrameCatalog.DEFAULT


func _update_action_frame() -> void:
	if _guard.attack == null:
		return
	frames.set_action(action_for(_guard.attack.windup_left, _guard.attack.hit_timer))


func _draw_action_frame() -> void:
	var key: String = frames.current_key()
	if key.is_empty() or not PieceAtlas.has_entry(key):
		return
	var lado: float = 26.0 * CharacterScale.value
	var caja: Rect2 = Rect2(10.0 * CharacterScale.value, -46.0 * CharacterScale.value, lado, lado)
	## Quien se voltea hacia poniente lo lleva en la otra mano, no flotando a su espalda.
	if rig == null and not art_views.is_empty() and is_mirrored(Vector2.from_angle(_guard.detector.facing_angle)):
		caja.position.x = -caja.end.x
	_guard.draw_texture_rect_region(
		PieceAtlas.texture(), caja, PieceAtlas.region(key), Color.WHITE, false
	)


func tint() -> Color:
	if _guard.state == Guard.State.DOWN:
		return COLOR_FALLEN
	return COLOR_ALERT.lightened(0.5) if _guard.state == Guard.State.ALERT else Color.WHITE


func _draw_windup() -> void:
	var attack: GuardAttack = _guard.attack
	if attack.windup_left <= 0.0:
		return
	if attack.is_ranged():
		var aim: Vector2 = attack.aim_point - _guard.global_position
		_guard.draw_line(Vector2(0.0, -30.0 * CharacterScale.value), aim, COLOR_WINDUP, 2.0)
	else:
		_guard.draw_arc(Vector2(0.0, -30.0 * CharacterScale.value), float(attack.weapon["range"]), 0.0, TAU, 32, COLOR_WINDUP, 3.0)


func _draw_health() -> void:
	if _guard.health >= _guard.full_health:
		return
	var bar: Rect2 = Rect2(-24.0, -Guard.BODY_HEIGHT * CharacterScale.value * individual_scale - 16.0, 48.0, 6.0)
	_guard.draw_rect(bar, Color(0.0, 0.0, 0.0, 0.6))
	bar.size.x *= _guard.health / _guard.full_health
	_guard.draw_rect(bar, COLOR_ALERT)


func _draw_down() -> void:
	if strange != null:
		return
	if art_views.is_empty():
		CircleDot.draw(_guard, Vector2.ZERO, Guard.BODY_HEIGHT * 0.42 * CharacterScale.value, COLOR_DOWN)
		return
	if rig != null:
		_draw_shadow()
		return
	var art: Texture2D = art_views[VIEW_SOUTH]
	if art == null:
		CircleDot.draw(_guard, Vector2.ZERO, Guard.BODY_HEIGHT * 0.42 * CharacterScale.value, COLOR_DOWN)
		return
	var height: float = art_height()
	var half: float = height * 0.5
	_guard.draw_set_transform(Vector2(-height * 0.45, -14.0 * CharacterScale.value), PI * 0.5)
	_guard.draw_texture_rect(art, Rect2(-half, -half, height, height), false, COLOR_FALLEN)
	_guard.draw_set_transform(Vector2.ZERO)


## Sombra aplastada: un disco entero parecía un agujero bajo los pies.
func _draw_shadow() -> void:
	var radius: float = 22.0 * CharacterScale.value
	_guard.draw_set_transform_matrix(LongShadow.blob(radius))
	if PieceAtlas.has_entry(PieceAtlas.SHADOW):
		var side: Vector2 = Vector2(radius, radius)
		var area: Rect2 = Rect2(-side, side * 2.0)
		_guard.draw_texture_rect_region(PieceAtlas.texture(), area, PieceAtlas.region(PieceAtlas.SHADOW), COLOR_ART_SHADOW)
	else:
		CircleDot.draw(_guard, Vector2.ZERO, radius, COLOR_ART_SHADOW)
	_guard.draw_set_transform(Vector2.ZERO)


func _draw_art() -> void:
	if rig != null:
		_draw_shadow()
		return
	var direction: Vector2 = Vector2.from_angle(_guard.detector.facing_angle)
	var view: int = view_for(direction)
	## Respaldo: un juego de vistas corto (datos viejos) no debe reventar el dibujo.
	var art: Texture2D = art_views[mini(view, art_views.size() - 1)]
	if art == null:
		_draw_placeholder()
		return
	var height: float = art_height()
	var size: Vector2 = Vector2(height * art.get_size().aspect(), height) * bend
	_draw_shadow()
	_guard.draw_set_transform_matrix(BodyPose.of(_guard))
	_guard.draw_texture_rect(art, art_rect(size, is_mirrored(direction)), false, tint())
	_guard.draw_set_transform(Vector2.ZERO)


## El dibujo centrado sobre los pies. Godot voltea con el ancho negativo, pero no mueve la
## esquina: si se le cambia también el signo, el cuerpo aparece al lado de su sombra.
static func art_rect(size: Vector2, mirrored: bool) -> Rect2:
	var corner: Vector2 = Vector2(-size.x * 0.5, -size.y * ART_FEET)
	return Rect2(corner, Vector2(-size.x if mirrored else size.x, size.y))


func _draw_placeholder() -> void:
	var color: Color = COLOR_SHOOTER if _guard.attack.is_ranged() else COLOR_BODY
	if body_color.a > 0.0:
		color = body_color
	if _guard.state == Guard.State.ALERT:
		color = COLOR_ALERT
	var body_height: float = Guard.BODY_HEIGHT * CharacterScale.value * individual_scale
	CircleDot.draw(_guard, Vector2(0.0, -body_height * 0.5), body_height * 0.42, color)


func art_height() -> float:
	return ART_HEIGHT * CharacterScale.value * individual_scale


func _ensure_rig_root() -> Node2D:
	if rig_root == null:
		rig_root = Node2D.new()
		rig_root.name = "esqueletos"
		_guard.add_child(rig_root)
	return rig_root


## Quita los esqueletos para montarlos de nuevo, por ejemplo cuando un habitante crece.
func reset_rigs() -> void:
	if rig_root != null:
		rig_root.queue_free()
		rig_root = null
	rig = null
	_rigs.fill(null)


static func _can_build() -> bool:
	if Engine.get_physics_frames() != _build_frame:
		_build_frame = Engine.get_physics_frames()
		_built = 0
	_built += 1
	return _built <= BUILDS_PER_FRAME


func _show_view(view: int) -> void:
	if rig != null and view == _rig_view:
		return
	var previous: EnemyRig = rig
	if _rigs[view] == null:
		if _guard.passive and not art_views.is_empty() and not _can_build():
			return
		_rigs[view] = EnemyRig.new()
		_ensure_rig_root().add_child(_rigs[view])
		_rigs[view].build(rig_folder + VIEW_SUFFIX[view], art_height(), ART_FEET)
	rig = _rigs[view]
	_rig_view = view
	rig.visible = true
	if previous != null:
		rig.continue_from(previous)
		previous.visible = false
		previous.player.pause()
