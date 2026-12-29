class_name BattleSeat
extends CanvasLayer
## La batalla en 3D, vista por el protagonista desde un sillón, con palomitas y a gritos (ADR 0118).
## Esc o V lo levantan; 1, 2 y 3 dan x1, x2 y x4. M sienta a quien se había unido a un bando.
## Solo mira: ni mueve a nadie ni cambia el resultado.

const SPEEDS: Array[float] = [1.0, 2.0, 4.0]
const HELP_FORMAT: String = "x%d   ·   1: x1   2: x2   3: x4   ·   Esc: levantarse"
## Todo lo que sigue es provisional. Distancias en unidades de la zona, salvo las que dicen metros.
const ENGAGED: float = 135.0
const CLUSTER: float = 260.0
## Si aún están más lejos unos de otros, se mira a los que llegan y no al hueco del medio.
const APART: float = 260.0
const FOLLOW: float = 1.8
const NEAREST: float = 5.8
const FARTHEST: float = 10.0
const EYE: float = 2.5
const LOOK_HEIGHT: float = 30.0
## La pelea queda a la derecha y el sillón delante, a la izquierda. En metros.
const ASIDE: float = 1.3
const CHAIR_AHEAD: float = 3.5
const CHAIR_LEFT: float = 1.35
const CHAIR_TURN: float = 0.12
## Si una pared tapa la pelea se corta a otro lado, como en la tele.
const ANGLES: int = 16
const BLOCKED: float = 0.8
## Hueco que necesita el sillón, en unidades.
const CHAIR_ROOM: float = 36.0
const CUT_REST: float = 3.0
const CHEER_EVERY: float = 5.0
const CHEER_TIME: float = 2.2
const JUMP_TIME: float = 1.8
const ENDING_TIME: float = 4.0
const CRY_TIME: float = 2.4
const CRY_REST: float = 1.4
const CRY_SCALE: float = 1.6
const CRY_COLOR: Color = Color("#ff9a3c")
const BONK_TIME: float = 0.7
const BONK_CHANCE: float = 0.35
const BONK_MAX: int = 3
const BONK_SIZE: float = 36.0
## Separación entre gritos, en metros, para que no se pisen.
const BONK_GAP: float = 1.4
## Lo que se aparta el bocadillo para no tapar la pelea, en píxeles.
const CRY_ASIDE: float = 120.0
const BONK_COLOR: Color = Color("#ffe14a")
const FONT: int = 28

var director: BattleDirector
var is_open: bool = false
var chair: Armchair3D

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _canvas: Control
var _mouth: Node2D
var _bubble: SpeechBubble
var _voice: BlablaVoice
var _shot: CameraShot
var _focus: Vector2 = Vector2.ZERO
var _distance: float = NEAREST
var _yaw: float = 0.0
var _since_cut: float = 0.0
var _mood_left: float = 0.0
var _cheer_left: float = CHEER_EVERY
var _cry_rest: float = 0.0
var _ending_left: float = 0.0
var _bonks: Array[Dictionary] = []
var _covered: Array[CanvasLayer] = []


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 9
	visible = false


func _ready() -> void:
	_rng.randomize()
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_paint)
	add_child(_canvas)
	_mouth = Node2D.new()
	_mouth.scale = Vector2.ONE * CRY_SCALE
	add_child(_mouth)
	_bubble = SpeechBubble.new()
	_mouth.add_child(_bubble)
	## Este bocadillo lo coloca el sillón, no los avisos de la tercera persona.
	_bubble.remove_from_group(Overlay3D.FLOATING)
	_bubble.visible = false
	_voice = BlablaVoice.new()
	add_child(_voice)
	director.struck.connect(_on_struck)


func _exit_tree() -> void:
	if is_open:
		OrbitCamera.shot = null


func open() -> void:
	if is_open:
		return
	var level: ZoneBase = director.level
	is_open = true
	visible = true
	_ending_left = 0.0
	_bonks.clear()
	level.gags.stop()
	level.views.force(true)
	if not level.views.taken_back.is_connected(director.close_view):
		level.views.taken_back.connect(director.close_view)
	chair = Armchair3D.new()
	level.views.view.sit(chair)
	_shot = CameraShot.new(level.player)
	_shot.is_fixed = true
	_shot.height = LOOK_HEIGHT
	OrbitCamera.shot = _shot
	_hide_panels()
	level.player.controls_locked = true
	_focus = level.battle_front()
	_find_fight(1.0)
	_yaw = OrbitCamera.yaw
	_since_cut = CUT_REST
	_aim(0.0)
	_cheer("cheer")


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	_bubble.clear()
	_voice.stop()
	director.level.views.view.stand_up()
	director.level.views.let_go()
	chair = null
	for panel: CanvasLayer in _covered:
		if is_instance_valid(panel):
			panel.visible = true
	_covered.clear()
	director.level.player.controls_locked = false


## Ha terminado: lo celebra o se enfurruña unos segundos antes de levantarse.
func finish(winner: String) -> void:
	if not is_open:
		return
	_ending_left = ENDING_TIME
	var joined: String = director.joined
	var lost: bool = not joined.is_empty() and winner != joined
	_set_mood(Armchair3D.Mood.SULK if lost else Armchair3D.Mood.JUMP, ENDING_TIME)
	if not lost:
		chair.throw_popcorn()
	_cry_rest = 0.0
	_cry("cheer_lost" if lost else "cheer_end")


static func help_text(speed: float) -> String:
	return HELP_FORMAT % roundi(speed)


## Los paneles estorban y no hacen falta: aquí solo se mira.
func _hide_panels() -> void:
	_covered.clear()
	for child: Node in director.level.get_children():
		if child is CanvasLayer and (child as CanvasLayer).visible:
			_covered.append(child)
			(child as CanvasLayer).visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not is_open:
		if event.is_action_pressed(&"map") and director.phase == BattleDirector.Phase.RUNNING:
			open()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"close_panel"):
		director.close_view()
		get_viewport().set_input_as_handled()
		return
	for index: int in range(SPEEDS.size()):
		if event.is_action_pressed(StringName("action_%d" % (index + 1))):
			if _ending_left <= 0.0:
				director.set_speed(SPEEDS[index])
			get_viewport().set_input_as_handled()
			return


func _process(delta: float) -> void:
	if not is_open:
		return
	## El sillón va en tiempo real aunque la batalla vaya a x4.
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	if director.level.fight.phase != FightDirector.Phase.CALM or _is_over(real):
		director.close_view()
		return
	_find_fight(clampf(real * FOLLOW, 0.0, 1.0))
	_aim(real)
	_live(real)
	chair.advance(real)
	for bonk: Dictionary in _bonks:
		bonk["age"] += real
	_bonks = _bonks.filter(func(bonk: Dictionary) -> bool: return bonk["age"] < BONK_TIME)
	var camera: OrbitCamera = director.level.views.view.camera
	_mouth.position = camera.unproject_position(chair.head()) - Vector2(CRY_ASIDE, 0.0)
	_canvas.queue_redraw()


func _is_over(real: float) -> bool:
	if director.phase == BattleDirector.Phase.RUNNING:
		return false
	_ending_left -= real
	return _ending_left <= 0.0 or get_tree().paused


## Busca el corrillo que se está pegando más cerca de donde ya se miraba.
func _find_fight(blend: float) -> void:
	var front: Array[Guard] = director.alive_in(director.species[0])
	var back: Array[Guard] = director.alive_in(director.species[1])
	if front.is_empty() or back.is_empty():
		return
	var fighting: Array[Vector2] = []
	var closest: float = INF
	var middle: Vector2 = _focus
	for guard: Guard in front:
		for foe: Guard in back:
			var gap: float = guard.global_position.distance_to(foe.global_position)
			var between: Vector2 = guard.global_position.lerp(foe.global_position, 0.5)
			if gap <= ENGAGED:
				fighting.append(between)
			if gap < closest:
				closest = gap
				middle = between if gap <= APART else guard.global_position
	var spread: float = closest * 0.5 if closest <= APART else 0.0
	if not fighting.is_empty():
		var anchor: Vector2 = fighting[0]
		for spot: Vector2 in fighting:
			if spot.distance_to(_focus) < anchor.distance_to(_focus):
				anchor = spot
		var near: Array[Vector2] = fighting.filter(func(spot: Vector2) -> bool: return spot.distance_to(anchor) <= CLUSTER)
		middle = Vector2.ZERO
		for spot: Vector2 in near:
			middle += spot / float(near.size())
		spread = 0.0
		for spot: Vector2 in near:
			spread = maxf(spread, spot.distance_to(middle))
	_focus = _focus.lerp(middle, blend)
	_distance = lerpf(_distance, clampf(NEAREST + spread * WorldView.SCALE, NEAREST, FARTHEST), blend)


func _aim(real: float) -> void:
	_since_cut += real
	var camera: OrbitCamera = director.level.views.view.camera
	var wanted: float = _distance / WorldView.SCALE
	var reach: float = _room(camera, _yaw, wanted)
	if reach < wanted * BLOCKED and _since_cut >= CUT_REST:
		_since_cut = 0.0
		for step: int in range(1, ANGLES):
			## Primero los lados más parecidos al de ahora.
			var side: float = float((step + 1) / 2) * (1.0 if step % 2 == 0 else -1.0)
			var yaw: float = wrapf(_yaw + side * TAU / float(ANGLES), -PI, PI)
			var room: float = _room(camera, yaw, wanted)
			if room > reach + 1.0:
				reach = room
				_yaw = yaw
	var behind: Vector2 = Vector2.DOWN.rotated(_yaw)
	var right: Vector2 = Vector2.RIGHT.rotated(_yaw)
	var looked: Vector2 = _focus - right * ASIDE / WorldView.SCALE
	var eye: Vector2 = looked + behind * reach
	_shot.offset = looked - _shot.target.global_position
	_shot.spot = WorldView.to_3d(eye) + Vector3.UP * EYE
	var place: Vector2 = _chair_place(behind, right, reach)
	chair.transform = Transform3D(Basis(Vector3.UP, -_yaw + CHAIR_TURN), WorldView.to_3d(place))


## Sitio libre hacia ese lado, contando con el hueco del sillón.
func _room(camera: OrbitCamera, yaw: float, wanted: float) -> float:
	var behind: Vector2 = Vector2.DOWN.rotated(yaw)
	var right: Vector2 = Vector2.RIGHT.rotated(yaw)
	var middle: float = camera.free_reach(_focus, behind, wanted)
	var reach: float = middle
	## El sillón no se mete en ninguna casa: se acerca a la pelea hasta caber.
	while reach > wanted * 0.5 and not _fits(_chair_place(behind, right, reach)):
		reach -= CHAIR_ROOM * 0.5
	return reach if _fits(_chair_place(behind, right, reach)) else reach * 0.5


func _chair_place(behind: Vector2, right: Vector2, reach: float) -> Vector2:
	var eye: Vector2 = _focus - right * ASIDE / WorldView.SCALE + behind * reach
	return eye - (behind * CHAIR_AHEAD + right * CHAIR_LEFT) / WorldView.SCALE


func _fits(place: Vector2) -> bool:
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = CHAIR_ROOM
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, place)
	query.collision_mask = PhysicsLayers.WALLS | PhysicsLayers.LOW_COVER
	if not director.level.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
		return false
	## Ni queda al otro lado de una pared.
	var way: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(_focus, place, PhysicsLayers.WALLS)
	return director.level.get_world_2d().direct_space_state.intersect_ray(way).is_empty()


func _live(real: float) -> void:
	_cry_rest -= real
	_mood_left -= real
	if _mood_left <= 0.0 and chair.mood != Armchair3D.Mood.EAT:
		chair.mood = Armchair3D.Mood.EAT
	if _ending_left > 0.0:
		return
	_cheer_left -= real
	if _cheer_left <= 0.0:
		_cheer("cheer")


func _cheer(key: String) -> void:
	_cheer_left = CHEER_EVERY * _rng.randf_range(0.8, 1.4)
	_set_mood(Armchair3D.Mood.CHEER, CHEER_TIME)
	_cry(key)


func _set_mood(mood: Armchair3D.Mood, seconds: float) -> void:
	chair.mood = mood
	_mood_left = seconds


func _cry(key: String) -> void:
	if _cry_rest > 0.0:
		return
	_cry_rest = CRY_REST + CRY_TIME
	var lines: Array = director.data[key]
	var side: String = director.joined
	if side.is_empty():
		side = director.species[_rng.randi_range(0, 1)]
	var text: String = str(lines[_rng.randi_range(0, lines.size() - 1)])
	_bubble.say(text.format({"bando": director.data["names"][side]}), CRY_COLOR, CRY_TIME)
	_voice.speak(1.0, AiChatter.PROTAGONIST)


func _on_struck(foe: Guard, fell: bool) -> void:
	if not is_open:
		return
	## Las caídas ya traen su propio grito.
	if not fell and _bonks.size() < BONK_MAX and _rng.randf() < BONK_CHANCE:
		_add_bonk(foe)
	if fell and director.phase == BattleDirector.Phase.RUNNING:
		_set_mood(Armchair3D.Mood.JUMP, JUMP_TIME)
		chair.throw_popcorn()
		_cry("cheer_fall")


func _add_bonk(foe: Guard) -> void:
	var at: Vector3 = WorldView.to_3d(foe.global_position, foe.visual.art_height())
	for bonk: Dictionary in _bonks:
		if at.distance_to(bonk["at"]) < BONK_GAP:
			return
	var words: Array = director.data["bonks"]
	_bonks.append({"at": at, "word": str(words[_rng.randi_range(0, words.size() - 1)]), "age": 0.0})


func _paint() -> void:
	_paint_bonks()
	var font: Font = ThemeDB.fallback_font
	var line: float = 48.0
	var right: float = _canvas.size.x - 32.0
	for species: String in director.species:
		var text: String = "%s: %d" % [director.data["names"][species], director.alive_in(species).size()]
		var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x
		_write(font, Vector2(right - width, line), text, FONT, SpeciesCatalog.map_color(species))
		line += 40.0
	_write(font, Vector2(32.0, 48.0), help_text(director.speed), 24, Color.WHITE)


func _paint_bonks() -> void:
	var camera: OrbitCamera = director.level.views.view.camera
	var font: Font = ThemeDB.fallback_font
	for bonk: Dictionary in _bonks:
		var age: float = float(bonk["age"]) / BONK_TIME
		var at: Vector3 = bonk["at"] + Vector3.UP * age * 0.7
		if camera.is_position_behind(at):
			continue
		var size: int = roundi(BONK_SIZE * minf(0.5 + age * 4.0, 1.0))
		var width: float = font.get_string_size(bonk["word"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		_write(font, camera.unproject_position(at) - Vector2(width * 0.5, 0.0), bonk["word"], size, BONK_COLOR)


func _write(font: Font, at: Vector2, text: String, size: int, color: Color) -> void:
	_canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 9, Palette.INK)
	_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
