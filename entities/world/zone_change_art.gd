class_name ZoneChangeArt
extends RefCounted
## Dibujo de los cambios permanentes de una zona (ADR 0060): un líquido que lo inunda todo
## y un paso hundido. Van en una sola malla cada uno y con semilla propia.

const POOL_SIDES: int = 40
const RIPPLES: int = 9
const LIQUID_ALPHA: float = 0.8
const RIM_STEP: float = 26.0
const RIM_JITTER: float = 14.0
const PLANK_STEP: float = 42.0
const COLOR_DEEP: Color = Color("#0b0714")
const COLOR_EARTH: Color = Color("#3b2a3a")
const COLOR_PLANK: Color = Color("#9a6a3c")


static func flood(pools: Array[Rect2], liquid: Color) -> MeshInstance2D:
	var rng: RandomNumberGenerator = _seeded(pools[0])
	var batch: PolyBatch = PolyBatch.new()
	for pool: Rect2 in pools:
		var center: Vector2 = pool.get_center()
		var edge: PackedVector2Array = _pool(pool, rng)
		batch.add_fan(center, _scaled(edge, center, 1.015), Palette.INK)
		batch.add_fan(center, edge, Color(liquid.darkened(0.35), LIQUID_ALPHA))
		batch.add_fan(center, _scaled(edge, center, 0.86), Color(liquid.darkened(0.15), LIQUID_ALPHA))
		for _index: int in range(RIPPLES):
			var at: Vector2 = center + Vector2.from_angle(rng.randf() * TAU) * pool.size * 0.36 * sqrt(rng.randf())
			var width: float = rng.randf_range(40.0, 110.0)
			batch.add_line(at, at + Vector2(width, 0.0), Color(liquid.lightened(0.55), 0.75), 3.0)
			batch.add_line(at + Vector2(14.0, 9.0), at + Vector2(width * 0.6, 9.0), Color(liquid.lightened(0.55), 0.5), 2.0)
	return _mounted(batch)


static func chasm(area: Rect2) -> MeshInstance2D:
	var rng: RandomNumberGenerator = _seeded(area)
	var batch: PolyBatch = PolyBatch.new()
	batch.add_fan(area.get_center(), _rim(area, rng), COLOR_EARTH)
	batch.add_fan(area.get_center(), _rim(area.grow(-RIM_JITTER), rng), COLOR_DEEP)
	var across: bool = area.size.x > area.size.y
	var planks: int = int(maxf(area.size.x, area.size.y) / PLANK_STEP)
	for index: int in range(planks):
		var share: float = (float(index) + 0.5) / float(planks)
		var first: Vector2 = area.position + area.size * (Vector2(share, 0.02) if across else Vector2(0.02, share))
		var last: Vector2 = area.position + area.size * (Vector2(share, 0.98) if across else Vector2(0.98, share))
		var reach: float = rng.randf_range(0.1, 0.32)
		_plank(batch, first, first.lerp(last, reach), rng)
		_plank(batch, last, last.lerp(first, 0.42 - reach), rng)
	return _mounted(batch)


static func _plank(batch: PolyBatch, from: Vector2, to: Vector2, rng: RandomNumberGenerator) -> void:
	var end: Vector2 = to + Vector2(rng.randf_range(-9.0, 9.0), rng.randf_range(-9.0, 9.0))
	batch.add_line(from, end, Palette.INK, 24.0)
	batch.add_line(from, end, COLOR_PLANK.darkened(rng.randf_range(0.0, 0.3)), 18.0)


static func _pool(pool: Rect2, rng: RandomNumberGenerator) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var shift: float = rng.randf() * TAU
	for index: int in range(POOL_SIDES):
		var angle: float = TAU * float(index) / float(POOL_SIDES)
		var reach: float = 0.97 + 0.04 * sin(angle * 3.0 + shift) + 0.03 * sin(angle * 7.0 + shift)
		points.append(pool.get_center() + Vector2.from_angle(angle) * pool.size * 0.5 * reach)
	return points


static func _rim(area: Rect2, rng: RandomNumberGenerator) -> PackedVector2Array:
	var corners: PackedVector2Array = PackedVector2Array([
		area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y),
	])
	var points: PackedVector2Array = PackedVector2Array()
	for side: int in range(4):
		var from: Vector2 = corners[side]
		var to: Vector2 = corners[(side + 1) % 4]
		var steps: int = maxi(int(from.distance_to(to) / RIM_STEP), 1)
		for step: int in range(steps):
			var at: Vector2 = from.lerp(to, float(step) / float(steps))
			points.append(at.move_toward(area.get_center(), rng.randf() * RIM_JITTER))
	return points


static func _scaled(points: PackedVector2Array, center: Vector2, factor: float) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		result.append(center + (point - center) * factor)
	return result


static func _seeded(area: Rect2) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(area)
	return rng


static func _mounted(batch: PolyBatch) -> MeshInstance2D:
	var node: MeshInstance2D = MeshInstance2D.new()
	node.mesh = batch.build()
	return node
