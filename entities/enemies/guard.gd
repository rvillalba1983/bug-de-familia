class_name Guard
extends CharacterBody2D
## Guardia con patrulla, investigación de ruidos y persecución.

signal attacked
## Uno de sus golpes o disparos ha llegado al jugador.
signal struck
signal alert_started
signal alert_ended
signal fell(guard: Guard)
signal corpse_expired(guard: Guard)

enum State { PATROL, WAIT, INVESTIGATE, LOOK_AROUND, ALERT, STUNNED, DOWN }

## Valores provisionales, a ajustar al probar.
const PATROL_SPEED: float = 110.0
const INVESTIGATE_SPEED: float = 150.0
const CHASE_SPEED: float = 240.0
const WAIT_TIME: float = 1.5
const LOOK_TIME: float = 2.0
const LOSE_TIME: float = 4.0
const VIEW_RANGE: float = 320.0
const VIEW_HALF_ANGLE: float = 35.0
const REPATH_TIME: float = 0.4
const RADIUS: float = 18.0
const SCREEN_MARGIN: float = 120.0
const SHOT_SEEN: float = 500.0
## Quien se queda en un sitio lo hace hasta que le digan otra cosa.
const FOREVER: float = INF
## Quien no vigila no enseña cono: basta con lo que ocupan el personaje y su sombra.
const PASSIVE_MARGIN: float = 200.0
## Un habitante lejos de la cámara se mueve una de cada tantas veces, con el tiempo junto.
const FAR_STEPS: int = 6
## Más lejos de su sitio que esto, vuelve por la rejilla y no en línea recta.
const RETURN_REACH: float = 120.0
## Provisionales. Quedan dentro de HIT_RANGE, y el ángulo reparte bien a cualquier número.
const FIGHT_SPREAD: float = 34.0
const FIGHT_ANGLE_STEP: float = 2.4
const BODY_HEIGHT: float = 60.0
const WAYPOINT_TOLERANCE: float = 6.0
## Provisional: avanzando menos de esta parte del paso durante este tiempo, está atascado.
const STUCK_SHARE: float = 0.25
const STUCK_TIME: float = 0.5
const FLEE_DISTANCE: float = 260.0
const BRAWL_GESTURE: StringName = &"golpear"
const BRAWL_TIME: float = 1.0
const MAX_HEALTH: float = 100.0
## Quien solo gira a la derecha da la vuelta entera si lo suyo queda más a la izquierda que esto.
const LEFT_ALLOWED: float = 0.9
const TURN_SPEED: float = 9.0

var state: State = State.PATROL
var detector: Detector = Detector.new(VIEW_RANGE, VIEW_HALF_ANGLE, true)
var target: Player
var nav: NavGrid
var rng: RandomNumberGenerator

var _patrol: Array[Vector2] = []
var _patrol_index: int = 0
var _stuck_time: float = 0.0
## Va al punto de su paseo por la rejilla, porque en línea recta hay algo en medio.
var _detour: bool = false
var _timer: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()
var _path_index: int = 0
## Va de paseo, a su paso, y al llegar se queda esperando en vez de ponerse a buscar.
var _strolling: bool = false
var _pace: float = PATROL_SPEED
var _gesture: StringName = &""
var _last_known: Vector2 = Vector2.ZERO
var _lost_time: float = 0.0
var _repath: float = 0.0
## Hueco alrededor del jugador en una pelea, para que un grupo no se apile en un punto.
var _fight_spot: Vector2 = Vector2.ZERO
static var _next_fight_angle: float = 0.0
## Zona visible de la cámara, calculada una vez por tick para todos los guardias.
static var _visible_frame: int = -1
static var _visible_rect: Rect2 = Rect2()
var _view: VisionConeView
var health: float = MAX_HEALTH
## Los jefes y tu doble aguantan más o menos que un vecino corriente.
var full_health: float = MAX_HEALTH
## Qué parte de los golpes y de los aturdimientos le llega.
var damage_factor: float = 1.0
var stun_factor: float = 1.0
## Un guardia pasivo no vigila ni acude a ruidos; solo responde si le atacan.
var passive: bool = false
## Si es cierto, huye y no devuelve golpes (usado de noche para los Jubilados).
var no_attack: bool = false
var _passive_by_day: bool = false
var knockback: Knockback = Knockback.new()
## Lo que frena el suelo que pisa, por ejemplo una zona inundada.
var ground_factor: float = 1.0
## Rasgos de su raza (ADR 0101). Los pone y los cambia `ZoneTraits`.
var hearing: float = 1.0
var wall_hearing: float = 0.5
var trait_speed: float = 1.0
var trait_hurt: float = 1.0
## Lo que le hace un fenómeno extraordinario (ADR 0105).
var odd_speed: float = 1.0
var only_right: bool = false
var can_strike: bool = true
## Alerta pero quieto, por ejemplo mientras vota.
var hold_time: float = 0.0
var _turning: bool = false
var visual: GuardVisual
var attack: GuardAttack
var impacts: GuardImpacts
var death: Dictionary = DeathCatalog.entry(DeathCatalog.DEFAULT_ID)
var _corpse_time: float = 0.0
## Tiempo que aún no ha vivido por estar lejos de la cámara (ADR 0067).
var _pending: float = 0.0
## Fotograma que le toca a cada uno, para que no se muevan todos en el mismo.
var _turn: int = 0
static var _next_turn: int = 0
var _footsteps: AudioStreamPlayer2D


func _init() -> void:
	_turn = _next_turn
	_next_turn = (_next_turn + 1) % FAR_STEPS
	visual = GuardVisual.new(self)
	attack = GuardAttack.new(self)
	impacts = GuardImpacts.new(self)


func setup(points: Array[Vector2], ground: Node2D) -> void:
	_patrol = points
	position = points[0]
	collision_layer = PhysicsLayers.ENEMIES
	collision_mask = PhysicsLayers.WALLS | PhysicsLayers.LOW_COVER
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)
	_view = Sentinel.add_cone(self, ground, detector)
	detector.detected.connect(_on_detected)
	_footsteps = load("res://audio/footstep_audio.gd").new()
	## P-29: el paso del guardia se oye tapado si hay una pared con el jugador.
	_footsteps.listener = target
	_footsteps.occludable = true
	add_child(_footsteps)


func _physics_process(delta: float) -> void:
	var seen: bool = _near_screen()
	_pending += delta
	if not seen and _can_wait() and (Engine.get_physics_frames() + _turn) % FAR_STEPS != 0:
		visual.set_seen(false)
		return
	delta = _pending
	_pending = 0.0
	attack.tick(delta)
	if state >= State.ALERT:
		visual.carry("")
	if seen or visual.rig == null:
		visual.update_rig()
	visual.set_seen(seen)
	if state == State.DOWN:
		_corpse_time -= delta
		if _footsteps != null:
			_footsteps.tick(delta, 0.0, false, false)
		if _corpse_time <= 0.0:
			corpse_expired.emit(self)
		return
	if knockback.is_active():
		velocity = knockback.tick(delta)
		move_and_slide()
		if _footsteps != null:
			_footsteps.tick(delta, 0.0, false, false)
		if seen:
			queue_redraw()
		return
	if state == State.STUNNED:
		_tick_stun(delta)
		if _footsteps != null:
			_footsteps.tick(delta, 0.0, false, false)
		return
	if not passive:
		if seen:
			detector.update(global_position, get_world_2d(), target, delta)
	match state:
		State.PATROL:
			if _detour:
				_follow_path(PATROL_SPEED, delta, _on_patrol_point)
			else:
				_move_toward_point(_patrol[_patrol_index], PATROL_SPEED, delta, _on_patrol_point)
		State.WAIT:
			_tick_wait(delta)
		State.INVESTIGATE:
			_follow_path(_pace if _strolling else INVESTIGATE_SPEED, delta, _on_investigate_done)
		State.LOOK_AROUND:
			_tick_look(delta)
		State.ALERT:
			_tick_alert(delta)
	if _footsteps != null:
		var running: bool = state == State.ALERT or (state == State.INVESTIGATE and velocity.length() > PATROL_SPEED + 1.0)
		_footsteps.tick(delta, velocity.length(), running, false)
	if seen:
		if _view.visible:
			_view.refresh(global_position, get_world_2d())
		if visual.needs_redraw():
			queue_redraw()


## Fuera de pantalla no se anima ni se calcula el dibujo del cono. Las reglas siguen igual.
func _near_screen() -> bool:
	if Engine.get_physics_frames() != _visible_frame:
		_visible_frame = Engine.get_physics_frames()
		_visible_rect = get_canvas_transform().affine_inverse() * get_viewport_rect()
		## Un plano prestado puede estar mirando lejos del jugador.
		if WorldView.third != null and OrbitCamera.shot != null and OrbitCamera.shot.is_valid():
			_visible_rect = _visible_rect.merge(Rect2(OrbitCamera.shot.center(), Vector2.ZERO).grow(SHOT_SEEN))
	var margin: float = PASSIVE_MARGIN if passive else detector.view_range + SCREEN_MARGIN
	return _visible_rect.grow(margin).has_point(global_position)


## Solo esperan los habitantes que van a lo suyo: una pelea o un golpe se viven enteros.
func _can_wait() -> bool:
	return passive and state <= State.LOOK_AROUND and not knockback.is_active()


func _draw() -> void:
	visual.draw()


## Convierte a este guardia en tirador. Llamar antes de setup.
func make_ranged(host: Sandbox, weapon_id: String = WeaponCatalog.ENEMY_RANGED) -> void:
	attack.make_ranged(host, weapon_id)
	var weapon: Dictionary = attack.weapon
	detector = Detector.new(float(weapon["view_range"]), float(weapon["view_half_angle"]), true)


func take_damage(amount: float) -> void:
	if state == State.DOWN:
		return
	health = maxf(health - amount * damage_factor, 0.0)
	attacked.emit()
	impacts.on_hit()
	if health <= 0.0:
		_fall()
	else:
		_push_away_from_target()
		if state != State.ALERT and state != State.STUNNED:
			_on_detected(target.global_position)


func _push_away_from_target() -> void:
	if is_instance_valid(target):
		knockback.start(global_position - target.global_position)


## Se une a una pelea que ya ha empezado cerca.
func join_fight() -> void:
	if state != State.ALERT and state != State.STUNNED and state != State.DOWN:
		_on_detected(target.global_position)


## Golpe de otro combatiente en una batalla: no alerta contra el jugador ni agita la pantalla.
func take_battle_hit(amount: float) -> void:
	if state == State.DOWN:
		return
	health = maxf(health - amount, 0.0)
	if health <= 0.0:
		impacts.quiet = true
		_fall()
	else:
		impacts.on_battle_hit()


## Muere por un suceso del mundo, sin efectos de pantalla.
func die_quietly() -> void:
	if state == State.DOWN:
		return
	impacts.quiet = true
	health = 0.0
	_fall()


## Sustituye la ronda, por ejemplo cuando un conflicto mueve a los bandos.
func set_patrol(points: Array[Vector2]) -> void:
	_detour = false
	_patrol = points
	_patrol_index = 0
	if nav != null:
		investigate(points[0])


func set_passive(value: bool) -> void:
	passive = value
	if _view != null:
		_view.visible = not value and state != State.STUNNED


## Apagón nocturno de los Jubilados: ni vigilan ni pegan. De día cada cual vuelve a lo suyo.
func set_night_rest(resting: bool) -> void:
	if resting == no_attack:
		return
	no_attack = resting
	if resting:
		_passive_by_day = passive
		set_passive(true)
		if is_alert():
			flee_to(global_position)
	else:
		set_passive(_passive_by_day)


## Cambia el sitio de la ronda sin mandarlo todavía allí.
func settle_at(points: Array[Vector2]) -> void:
	_detour = false
	_patrol = points
	_patrol_index = 0


## Anda por ese camino a su paso, sin buscar nada (ADR 0091).
func stroll(path: PackedVector2Array, pace: float) -> void:
	if state >= State.ALERT or path.is_empty():
		return
	settle_at([path[-1]] as Array[Vector2])
	_path = path
	_path_index = 0
	_pace = pace
	_strolling = true
	_gesture = &""
	state = State.INVESTIGATE


func is_strolling() -> bool:
	return _strolling and state == State.INVESTIGATE


## Se queda donde está, mirando hacia ese punto y con ese gesto.
func stand(toward: Vector2, gesture: StringName = &"") -> void:
	if state >= State.ALERT:
		return
	settle_at([global_position] as Array[Vector2])
	velocity = Vector2.ZERO
	if not toward.is_equal_approx(global_position):
		detector.facing_angle = global_position.angle_to_point(toward)
	_strolling = false
	_gesture = gesture
	_timer = FOREVER
	state = State.WAIT


## Se pega un momento con quien tiene delante, en una batalla. Luego sigue con su ronda.
func brawl(toward: Vector2) -> void:
	if state >= State.ALERT:
		return
	velocity = Vector2.ZERO
	if not toward.is_equal_approx(global_position):
		detector.facing_angle = global_position.angle_to_point(toward)
	_strolling = false
	_gesture = BRAWL_GESTURE
	_timer = BRAWL_TIME
	state = State.WAIT


## Lo que está haciendo quien se ha quedado en un sitio; vacío si no hace nada especial.
func gesture() -> StringName:
	return _gesture if state == State.WAIT else &""


## Para que dos vecinos con el mismo gesto no se muevan a la vez.
func rhythm() -> float:
	return float(_turn) / float(FAR_STEPS)


## Solo se puede convertir a quien está inmovilizado o derrotado.
func can_be_converted() -> bool:
	return state == State.DOWN or state == State.STUNNED


func is_down() -> bool:
	return state == State.DOWN


## Restaura un caído conservado en escena (ADR 0043). No emite `fell`.
func restore_fallen() -> void:
	attack.cancel()
	state = State.DOWN
	health = 0.0
	_corpse_time = INF
	velocity = Vector2.ZERO
	detector.reset()
	if _view != null:
		_view.visible = false
	collision_layer = 0
	collision_mask = 0
	queue_redraw()


## Reacciona a un ruido si llega hasta aquí. Las paredes lo atenúan a la mitad.
func hear(origin: Vector2, radius: float) -> void:
	if passive or state == State.ALERT or state == State.STUNNED or state == State.DOWN:
		return
	var heard: float = radius * hearing
	var world: World2D = get_world_2d()
	if Detector.ray_end(global_position, origin, world, PhysicsLayers.WALLS) != origin:
		heard *= wall_hearing
	if global_position.distance_to(origin) <= heard:
		investigate(origin)


## Va a comprobar un punto, sin que empiece una pelea.
func investigate(point: Vector2) -> void:
	if state == State.ALERT or state == State.STUNNED or state == State.DOWN:
		return
	_set_path_to(point)
	state = State.INVESTIGATE


## Abandona lo que hacía, también una persecución, y va a mirar a ese punto.
func lure(point: Vector2) -> void:
	if state == State.ALERT:
		attack.cancel()
		detector.reset()
		state = State.PATROL
		alert_ended.emit()
	investigate(point)


## Deja al guardia fuera de combate un rato, sin matarlo.
func stun(duration: float) -> void:
	if state == State.DOWN:
		return
	attack.cancel()
	var was_alert: bool = state == State.ALERT
	state = State.STUNNED
	_timer = duration * stun_factor
	detector.reset()
	_view.visible = false
	velocity = Vector2.ZERO
	if was_alert:
		alert_ended.emit()


func _exit_tree() -> void:
	## El cono cuelga del suelo (ground), que puede liberarse antes que el
	## guardia: en ese caso `_view` ya no es válido y no debe liberarse de
	## nuevo (P-57).
	if is_instance_valid(_view):
		_view.queue_free()
	_view = null


func is_alert() -> bool:
	return state == State.ALERT


func _on_detected(at: Vector2) -> void:
	if no_attack:
		flee_to(global_position + at.direction_to(global_position) * FLEE_DISTANCE)
		return
	_last_known = at
	_lost_time = 0.0
	_repath = 0.0
	state = State.ALERT
	_fight_spot = Vector2.from_angle(_next_fight_angle) * FIGHT_SPREAD
	_next_fight_angle += FIGHT_ANGLE_STEP
	alert_started.emit()


func _tick_stun(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_view.visible = not passive
		_resume_patrol()


func _tick_wait(delta: float) -> void:
	velocity = Vector2.ZERO
	_timer -= delta
	if _timer <= 0.0:
		_patrol_index = (_patrol_index + 1) % _patrol.size()
		state = State.PATROL


func _tick_look(delta: float) -> void:
	velocity = Vector2.ZERO
	_timer -= delta
	detector.facing_angle += delta * 1.6
	if _timer <= 0.0:
		_resume_patrol()


## Vuelve andando recto si puede; si hay algo en medio, por la rejilla para no quedarse
## empujando un muro.
func _resume_patrol() -> void:
	state = State.PATROL
	var post: Vector2 = _patrol[_patrol_index]
	if global_position.distance_to(post) <= RETURN_REACH:
		return
	var mask: int = PhysicsLayers.WALLS | PhysicsLayers.LOW_COVER
	if passive or Detector.ray_end(global_position, post, get_world_2d(), mask) != post:
		investigate(post)


func _tick_alert(delta: float) -> void:
	var sees: bool = detector.can_see(global_position, get_world_2d(), target)
	if sees:
		_last_known = target.global_position
		_lost_time = 0.0
	else:
		_lost_time += delta
	if _lost_time >= LOSE_TIME:
		state = State.PATROL
		detector.reset()
		var point: Vector2 = _last_known
		alert_ended.emit()
		investigate(point)
		return
	if hold_time > 0.0:
		hold_time -= delta
		velocity = Vector2.ZERO
		return
	if attack.handle_windup(delta):
		return
	var distance: float = global_position.distance_to(target.global_position)
	if attack.try_aim(sees, distance):
		return
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		_set_path_to(_last_known + (Vector2.ZERO if attack.is_ranged() else _fight_spot))
	chase_step()
	attack.try_melee(distance)


## Huye hacia un punto sin devolver golpes.
func flee_to(point: Vector2) -> void:
	if state == State.DOWN or state == State.STUNNED:
		return
	attack.cancel()
	var was_alert: bool = state == State.ALERT
	state = State.INVESTIGATE
	_set_path_to(point)
	detector.reset()
	_view.visible = false
	if was_alert:
		alert_ended.emit()


## Un paso más de la persecución en curso.
func chase_step() -> void:
	_follow_path(CHASE_SPEED, get_physics_process_delta_time(), Callable())


func _fall() -> void:
	impacts.on_fall()
	var was_alert: bool = state == State.ALERT
	state = State.DOWN
	attack.cancel()
	_corpse_time = float(death["corpse_time"])
	velocity = Vector2.ZERO
	_view.visible = false
	collision_layer = 0
	collision_mask = 0
	queue_redraw()
	_spawn_death_effect()
	if was_alert:
		alert_ended.emit()
	fell.emit(self)


func _spawn_death_effect() -> void:
	visual.carry("")
	if not StrangeDeath.can_play(death, self):
		return
	visual.strange = StrangeDeath.new()
	add_child(visual.strange)
	visual.strange.play(death, self)
	visual.set_visible(false)


func _on_patrol_point() -> void:
	_detour = false
	_timer = WAIT_TIME
	state = State.WAIT


func _on_investigate_done() -> void:
	if _strolling:
		_strolling = false
		_timer = FOREVER
		state = State.WAIT
		return
	_timer = LOOK_TIME
	state = State.LOOK_AROUND


func _set_path_to(point: Vector2) -> void:
	_detour = false
	_path = nav.find_path(global_position, point)
	_path_index = 0
	_strolling = false
	_gesture = &""


func _follow_path(speed: float, delta: float, on_done: Callable) -> void:
	# Quien se mueve a saltos no se para en cada celda que ya deja atrás.
	var reach: float = maxf(WAYPOINT_TOLERANCE, speed * (delta - get_physics_process_delta_time()))
	while _path_index < _path.size():
		var point: Vector2 = _path[_path_index]
		if global_position.distance_to(point) > reach:
			_steer(point, speed, delta)
			return
		_path_index += 1
	velocity = Vector2.ZERO
	if on_done.is_valid():
		on_done.call()


func _move_toward_point(point: Vector2, speed: float, delta: float, on_arrive: Callable) -> void:
	if global_position.distance_to(point) <= WAYPOINT_TOLERANCE:
		velocity = Vector2.ZERO
		on_arrive.call()
		return
	var from: Vector2 = global_position
	_steer(point, speed, delta)
	# Camina recto: si una pared lo para, sigue por la rejilla en vez de empujarla sin fin.
	var advanced: bool = from.distance_to(global_position) > speed * ground_factor * delta * STUCK_SHARE
	_stuck_time = 0.0 if advanced else _stuck_time + delta
	if _stuck_time >= STUCK_TIME:
		_stuck_time = 0.0
		_set_path_to(point)
		_detour = true


func _steer(point: Vector2, speed: float, delta: float) -> void:
	var direction: Vector2 = global_position.direction_to(point)
	if only_right and not _turn_right(direction.angle(), delta):
		velocity = Vector2.ZERO
		return
	velocity = direction * speed * ground_factor * trait_speed * odd_speed
	detector.facing_angle = direction.angle()
	var step: float = get_physics_process_delta_time()
	if delta <= step * 1.5:
		move_and_slide()
		return
	# Varios fotogramas de golpe, sin pasarse del punto. El resto del código lee `velocity`
	# como velocidad de marcha, así que se deja como estaba.
	var walking: Vector2 = velocity
	velocity = (walking * delta).limit_length(global_position.distance_to(point)) / step
	move_and_slide()
	velocity = walking


## La Manada no sabe girar a la izquierda: si le toca, da la vuelta por la derecha sin avanzar.
## Devuelve si ya mira hacia donde tiene que ir.
func _turn_right(goal: float, delta: float) -> bool:
	var gap: float = angle_difference(detector.facing_angle, goal)
	if not _turning and gap >= -LEFT_ALLOWED:
		return true
	_turning = true
	if absf(gap) <= maxf(TURN_SPEED * delta, 0.05):
		_turning = false
		return true
	detector.facing_angle = wrapf(detector.facing_angle + TURN_SPEED * delta, -PI, PI)
	return false
