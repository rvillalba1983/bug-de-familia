class_name BodyPose
extends RefCounted
## Movimiento de los vecinos sin esqueleto: su dibujo entero se estira, se inclina y salta
## según lo que hacen (ADR 0091). El origen son los pies.

const FRAME: float = 1.0 / 60.0
const STEP_RATE: float = 9.0
const STEP_HOP: float = 1.6
const STEP_TILT: float = 0.07

## Por gesto: velocidad, salto, inclinación y estirón. Valores provisionales.
const MOVES: Dictionary = {
	&"hablar": [7.0, 0.6, 0.05, 0.05],
	&"escuchar": [2.6, 0.0, 0.03, 0.025],
	&"votar": [6.0, 3.0, 0.04, 0.12],
	&"lanzar": [5.0, 1.5, 0.22, 0.06],
	&"golpear": [7.0, 1.0, 0.16, 0.08],
	&"bailar": [6.0, 3.0, 0.2, 0.06],
	&"aplaudir": [15.0, 1.2, 0.03, 0.05],
	&"reir": [22.0, 0.8, 0.04, 0.06],
	&"triste": [1.8, 0.0, 0.04, -0.09],
	&"cantar": [3.5, 0.0, 0.05, 0.14],
	&"calentarse": [4.0, 0.0, 0.03, 0.02],
	&"mirar": [2.0, 0.0, 0.08, 0.02],
	&"saludar": [8.0, 2.4, 0.12, 0.05],
}


static func is_moving(guard: Guard) -> bool:
	return guard.velocity.length_squared() > 1.0 or not guard.gesture().is_empty()


static func of(guard: Guard) -> Transform2D:
	if guard.is_down():
		return Transform2D.IDENTITY
	var time: float = Engine.get_physics_frames() * FRAME + guard.rhythm() * TAU
	if guard.velocity.length_squared() > 1.0:
		var stride: float = sin(time * STEP_RATE)
		return Transform2D(stride * STEP_TILT, Vector2(0.0, -absf(stride) * STEP_HOP))
	if not MOVES.has(guard.gesture()):
		return Transform2D.IDENTITY
	var move: Array = MOVES[guard.gesture()]
	var wave: float = sin(time * float(move[0]))
	var stretch: float = float(move[3]) * (0.5 + 0.5 * wave)
	return Transform2D(
		wave * float(move[2]), Vector2(1.0 - stretch * 0.6, 1.0 + stretch), 0.0,
		Vector2(0.0, -absf(wave) * float(move[1]))
	)
