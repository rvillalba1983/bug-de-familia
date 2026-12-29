class_name Figure3D
extends RefCounted
## Esqueletos de un vecino para la tercera persona, uno por lado desde el que se le ve.
## Copian la animación del vecino de la partida; aquí no se decide nada.

const BUILDS_PER_FRAME: int = 3

static var _frame: int = -1
static var _built: int = 0

## Dibujo entero de quien no tiene esqueleto.
var flat: MeshInstance3D
## Lo que lleva en la cabeza.
var load_card: MeshInstance3D
var load_art: String = ""
## Muerte extraña del vecino, que sustituye a su cuerpo.
var strange: StrangeDeath3D

var _guard: Guard
var _stash: Node2D
var _rigs: Array[EnemyRig] = [null, null, null, null, null]
var _sprites: Array[Array] = [[], [], [], [], []]
var _shown: int = -1
var _height: float = 0.0


func _init(guard: Guard, stash: Node2D) -> void:
	_guard = guard
	_stash = stash


static func has_rig(guard: Guard) -> bool:
	return guard.visual.rig_folder != "" and EnemyRigData.VIEWS.has(guard.visual.rig_folder.get_file())


static func draws_itself(guard: Guard) -> bool:
	return guard is BodyDouble or guard is ScrapMonster or (not has_rig(guard) and guard.visual.art_views.is_empty())


## Piezas de la vista pedida, ya animadas. Vacío mientras espera turno para montarse.
func pieces(view: int, mirrored: bool) -> Array:
	## Un vecino que crece se monta de nuevo.
	if not is_equal_approx(_height, _guard.visual.art_height()):
		free_rigs()
		_height = _guard.visual.art_height()
	## Caído, se queda como cayó.
	if _guard.is_down() and _shown >= 0:
		view = _shown
	elif _rigs[view] == null and not _build(view):
		if _shown < 0:
			return []
		view = _shown
	var rig: EnemyRig = _rigs[view]
	if _shown != view:
		if _shown >= 0:
			rig.continue_from(_rigs[_shown])
			_rigs[_shown].player.active = false
		rig.player.active = true
		_shown = view
	if not _guard.is_down():
		rig.scale.x = absf(rig.scale.x) * (-1.0 if mirrored else 1.0)
	rig.rhythm = _guard.rhythm()
	rig.show_animation(_animation())
	return _sprites[view]


func _animation() -> StringName:
	if _guard.is_down():
		return StringName(str(_guard.death["animation"]))
	var own: EnemyRig = _guard.visual.rig
	if own != null and own.player.active and own.current() == EnemyRig.ALERT:
		return EnemyRig.ALERT
	return GuardVisual.calm_animation(_guard)


func _build(view: int) -> bool:
	if Engine.get_process_frames() != _frame:
		_frame = Engine.get_process_frames()
		_built = 0
	_built += 1
	if _built > BUILDS_PER_FRAME:
		return false
	var rig: EnemyRig = EnemyRig.new()
	_stash.add_child(rig)
	rig.build(_guard.visual.rig_folder + GuardVisual.VIEW_SUFFIX[view], _height, GuardVisual.ART_FEET)
	_rigs[view] = rig
	_collect(rig, _sprites[view])
	return true


static func _collect(node: Node, into: Array) -> void:
	for child: Node in node.get_children():
		if child is Sprite2D and (child as Sprite2D).region_enabled:
			into.append(child)
		_collect(child, into)


func show_strange(host: Node3D, face: Basis) -> void:
	if strange == null:
		free_rigs()
		if flat != null:
			flat.visible = false
		if load_card != null:
			load_card.visible = false
		strange = StrangeDeath3D.new()
		strange.setup(_guard)
		host.add_child(strange)
	strange.visible = true
	strange.follow(face)


## Fuera de la vista no se anima.
func rest() -> void:
	if strange != null:
		strange.visible = false
	if flat != null:
		flat.visible = false
	if load_card != null:
		load_card.visible = false
	if _shown >= 0:
		_rigs[_shown].player.active = false


func wake() -> void:
	if _shown >= 0:
		_rigs[_shown].player.active = true


func free_rigs() -> void:
	for index: int in range(_rigs.size()):
		if _rigs[index] != null:
			_rigs[index].queue_free()
			_rigs[index] = null
			_sprites[index] = []
	_shown = -1


func free_all() -> void:
	free_rigs()
	if strange != null:
		strange.queue_free()
	if flat != null:
		flat.queue_free()
	if load_card != null:
		load_card.queue_free()
