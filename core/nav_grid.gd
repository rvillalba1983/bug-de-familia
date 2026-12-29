class_name NavGrid
extends RefCounted
## Rutas sobre rejilla para el movimiento con clic.

const CELL_SIZE: float = 16.0
## Celdas que se intenta saltar de una vez al enderezar un paseo.
const WALK_STRIDE: int = 32

var _grid: AStarGrid2D = AStarGrid2D.new()
var _area: Rect2
## Centros de las columnas y de las filas, para saber qué celdas pisa un rectángulo.
var _xs: PackedFloat32Array = PackedFloat32Array()
var _ys: PackedFloat32Array = PackedFloat32Array()


## blockers son las huellas sobre el suelo; agent_radius evita rozar paredes.
func _init(area: Rect2, blockers: Array[Rect2], agent_radius: float) -> void:
	_area = area
	var cols: int = int(area.size.x / CELL_SIZE)
	var rows: int = int(area.size.y / CELL_SIZE)
	_grid.region = Rect2i(0, 0, cols, rows)
	_grid.cell_size = Vector2(CELL_SIZE, CELL_SIZE)
	_grid.offset = area.position + Vector2(CELL_SIZE, CELL_SIZE) * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for x: int in range(cols):
		_xs.append(_grid.get_point_position(Vector2i(x, 0)).x)
	for y: int in range(rows):
		_ys.append(_grid.get_point_position(Vector2i(0, y)).y)
	# Por rectángulos enteros: celda a celda contra cada obstáculo, montar una zona
	# hacía más de 60 000 comprobaciones (ADR 0059).
	_grid.fill_solid_region(_grid.region, true)
	_grid.fill_solid_region(_cells_in(area.grow(-agent_radius)), false)
	for blocker: Rect2 in blockers:
		_grid.fill_solid_region(_cells_in(blocker.grow(agent_radius)), true)


func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start: Vector2i = _nearest_free(_to_cell(from))
	var goal: Vector2i = _nearest_free(_to_cell(to))
	if start.x < 0 or goal.x < 0:
		return PackedVector2Array()
	return _grid.get_point_path(start, goal)


## Camino de paseo: el mismo, pero sin los quiebros de la rejilla.
func find_walk(from: Vector2, to: Vector2) -> PackedVector2Array:
	var path: PackedVector2Array = find_path(from, to)
	if path.size() < 3:
		return path
	var result: PackedVector2Array = [path[0]]
	var index: int = 0
	while index < path.size() - 1:
		var reach: int = mini(index + WALK_STRIDE, path.size() - 1)
		while reach > index + 1 and not is_clear(path[index], path[reach]):
			reach = index + maxi((reach - index) >> 1, 1)
		result.append(path[reach])
		index = reach
	return result


## Se puede ir en línea recta de un punto a otro sin pisar nada cerrado.
func is_clear(from: Vector2, to: Vector2) -> bool:
	var steps: int = maxi(ceili(from.distance_to(to) / (CELL_SIZE * 0.5)), 1)
	for step: int in range(steps + 1):
		if not is_walkable(from.lerp(to, float(step) / float(steps))):
			return false
	return true


## Libera las celdas de un obstáculo que ya no bloquea, como una puerta abierta.
func clear_rect(rect: Rect2, agent_radius: float, others: Array[Rect2]) -> void:
	var grown: Rect2 = rect.grow(agent_radius)
	var cells: Rect2i = _cells_in(grown)
	for x: int in range(cells.position.x, cells.end.x):
		for y: int in range(cells.position.y, cells.end.y):
			var id: Vector2i = Vector2i(x, y)
			if not _hits(_grid.get_point_position(id), others, agent_radius):
				_grid.set_point_solid(id, false)


func is_walkable(point: Vector2) -> bool:
	var cell: Vector2i = _to_cell(point)
	return _grid.region.has_point(cell) and not _grid.is_point_solid(cell)


## Cierra las celdas de un obstáculo nuevo, como un paso que se hunde.
func block_rect(rect: Rect2, agent_radius: float) -> void:
	_grid.fill_solid_region(_cells_in(rect.grow(agent_radius)), true)


## Celdas cuyo centro cae dentro del rectángulo, con el criterio de `Rect2.has_point`.
func _cells_in(rect: Rect2) -> Rect2i:
	var from: Vector2i = Vector2i(_xs.bsearch(rect.position.x), _ys.bsearch(rect.position.y))
	var to: Vector2i = Vector2i(_xs.bsearch(rect.end.x), _ys.bsearch(rect.end.y))
	return Rect2i(from, (to - from).max(Vector2i.ZERO))


func _hits(point: Vector2, blockers: Array[Rect2], agent_radius: float) -> bool:
	for blocker: Rect2 in blockers:
		if blocker.grow(agent_radius).has_point(point):
			return true
	return false


func _to_cell(point: Vector2) -> Vector2i:
	var local: Vector2 = (point - _area.position) / CELL_SIZE
	return Vector2i(
		clampi(int(local.x), 0, _grid.region.size.x - 1),
		clampi(int(local.y), 0, _grid.region.size.y - 1)
	)


func _nearest_free(cell: Vector2i) -> Vector2i:
	var limit: int = maxi(_grid.region.size.x, _grid.region.size.y)
	for radius: int in range(limit):
		for x: int in range(cell.x - radius, cell.x + radius + 1):
			for y: int in range(cell.y - radius, cell.y + radius + 1):
				var id: Vector2i = Vector2i(x, y)
				if _grid.region.has_point(id) and not _grid.is_point_solid(id):
					return id
	return Vector2i(-1, -1)
