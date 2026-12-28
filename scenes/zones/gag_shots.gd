class_name GagShots
extends RefCounted
## Planos de cada situación que se queda con la cámara (ADR 0086). Valores provisionales.

const BOSS_SKY: float = 330.0
## Alto de la cámara, en metros, cuando se tira al suelo.
const FLOOR: float = 0.3
const BOSS_SEARCH: float = 1.2
const FALL_SECONDS: float = 0.7
const PHOTO_TURN: float = 0.35


## `focus` es quien da pie a la situación. Vacío si la situación no pide plano.
static func make(id: StringName, player: Player, focus: Node2D) -> CameraShot:
	match id:
		&"cotilla":
			return _face(player, 5.0)
		&"doble":
			return _behind(focus as Guard)
		&"sombra":
			return _shadow(player)
		&"bichito":
			return _critter(focus, player)
		&"mutacion":
			return _run_away(focus, player)
		&"culto":
			return _headless(player, focus)
		&"foto":
			return _photo(player)
		&"huelga":
			return _fall(player)
	return null


## De frente, para verle la cara.
static func _face(player: Player, distance: float) -> CameraShot:
	var shot: CameraShot = CameraShot.new(player)
	shot.yaw = CameraShot.yaw_behind(-player.facing)
	shot.pitch = 0.12
	shot.distance = distance
	return shot


## Desde el suelo y por el lado del jugador. A los bajitos los busca primero en el cielo.
static func boss(fighter: Guard, player: Player, is_short: bool) -> CameraShot:
	var tall: float = fighter.visual.art_height()
	var shot: CameraShot = CameraShot.new(fighter)
	shot.yaw = CameraShot.yaw_behind(player.global_position.direction_to(fighter.global_position))
	shot.distance = tall * WorldView.SCALE * 1.15
	shot.height = tall * 0.6
	var look_up: float = -asin(clampf((shot.height * WorldView.SCALE - FLOOR) / shot.distance, 0.0, 0.9))
	shot.pitch = look_up
	if is_short:
		shot.evolve = func(age: float) -> void:
			var found: float = smoothstep(BOSS_SEARCH, BOSS_SEARCH + 0.5, age)
			shot.height = lerpf(BOSS_SKY, tall * 0.5, found)
			shot.pitch = lerpf(-0.9, 0.1, found)
			shot.distance = tall * WorldView.SCALE * lerpf(1.15, 2.2, found)
	return shot


static func _behind(double: Guard) -> CameraShot:
	var shot: CameraShot = CameraShot.new(double)
	shot.yaw = CameraShot.yaw_behind(Vector2.from_angle(double.detector.facing_angle))
	shot.pitch = OrbitCamera.pitch
	shot.distance = OrbitCamera.distance
	return shot


## Clavada donde está la cámara ahora, viendo cómo se va.
static func left_behind(player: Player, camera: Camera3D) -> CameraShot:
	var shot: CameraShot = CameraShot.new(player)
	shot.is_fixed = true
	shot.spot = camera.position
	shot.yaw = OrbitCamera.yaw
	return shot


static func _shadow(player: Player) -> CameraShot:
	var shot: CameraShot = CameraShot.new(player)
	shot.offset = RogueShadow.LEAN * RogueShadow.LENGTH * 0.8
	shot.height = 0.0
	shot.yaw = CameraShot.yaw_behind(-RogueShadow.LEAN)
	shot.pitch = 0.75
	shot.distance = 5.0
	return shot


## Lo que ve él: la cámara va justo delante de su cara y te mira a los tobillos.
static func _critter(critter: Node2D, player: Player) -> CameraShot:
	var shot: CameraShot = CameraShot.new(critter)
	shot.height = 13.0
	shot.pitch = 0.0
	shot.distance = 0.9
	shot.evolve = func(_age: float) -> void:
		var way: Vector2 = player.global_position - critter.global_position
		if way.length() > 10.0:
			shot.offset = way.normalized() * 40.0
			shot.yaw = CameraShot.yaw_behind(way)
	return shot


static func _run_away(monster: Node2D, player: Player) -> CameraShot:
	var shot: CameraShot = CameraShot.new(monster)
	shot.yaw = CameraShot.yaw_behind(player.global_position.direction_to(monster.global_position))
	shot.distance = 3.5
	shot.evolve = func(age: float) -> void:
		var gone: float = smoothstep(0.7, 2.2, age)
		shot.distance = lerpf(3.5, OrbitCamera.DISTANCE_MAX, gone)
		shot.pitch = lerpf(0.1, 0.5, gone)
	return shot


## El altar al fondo y tú delante, cortado por el cuello.
static func _headless(player: Player, altar: Node2D) -> CameraShot:
	var shot: CameraShot = CameraShot.new(player)
	shot.yaw = CameraShot.yaw_behind(player.global_position.direction_to(altar.global_position))
	shot.height = 9.0
	shot.pitch = 0.0
	shot.distance = 1.5
	return shot


static func _photo(player: Player) -> CameraShot:
	var shot: CameraShot = _face(player, 4.2)
	var front: float = shot.yaw
	var start: float = OrbitCamera.yaw
	shot.yaw = start
	shot.evolve = func(age: float) -> void:
		shot.yaw = lerp_angle(start, front, smoothstep(0.0, PHOTO_TURN, age))
	return shot


static func _fall(player: Player) -> CameraShot:
	var shot: CameraShot = CameraShot.new(player)
	shot.yaw = OrbitCamera.yaw
	shot.pitch = OrbitCamera.pitch
	shot.distance = 5.0
	var start: float = OrbitCamera.pitch
	var tilt: float = 0.0 if GameSettings.reduce_motion else 1.15
	shot.evolve = func(age: float) -> void:
		var down: float = ease(clampf(age / FALL_SECONDS, 0.0, 1.0), 2.5)
		shot.pitch = lerpf(start, 0.0, down)
		shot.height = lerpf(OrbitCamera.FOCUS_HEIGHT, 7.0, down)
		shot.roll = tilt * down
	return shot
