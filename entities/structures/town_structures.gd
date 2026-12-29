class_name TownStructures
extends StructureKit
## Estructuras de las zonas de calle: casas de cada raza, puestos, naves y chatarra (ADR 0108).

const GOODS: Array[Color] = [Color("#d8412f"), Color("#7fb53a"), Color("#e99a2c"), Color("#8c4fa8"), Color("#e8d04a")]
const TIN: Array[Color] = [Color("#7fa3c4"), Color("#c98b52"), Color("#8fb39a"), Color("#b98cb0")]
const SCRAP: Array[Color] = [Color("#a8482a"), Color("#8894b5"), Color("#c9822e"), Color("#5f7fa8"), Color("#b5a13a"), Color("#7a5a8c")]
const RACES: Array[StringName] = [&"eco", &"grux", &"jubilado", &"plegado"]


## La Encrucijada: cuatro barrios, uno por camino, cada uno construido a la manera de su raza.
func _encrucijada() -> void:
	_quarter(RACES[index % RACES.size()])


## El Gran Cruce: los mismos vecinos, con tiendas a la avenida y medianas con jardín.
func _gran_cruce() -> void:
	if minf(size.x, size.y) < 200.0:
		_median()
		return
	_quarter(RACES[(index + 1) % RACES.size()])


func _median() -> void:
	_box(0.0, 0.0, size.x, size.y, 0.0, 12.0, Color("#b9b3a4"), LEAF.lightened(0.08))
	var long: float = maxf(size.x, size.y)
	var number: int = 0
	for part: Vector2 in _split(long, 70.0, 100.0):
		var middle: float = part.x + part.y * 0.5
		var at: Vector2 = Vector2(middle, size.y * 0.5 + 12.0) if size.x > size.y else Vector2(size.x * 0.5, middle + 14.0)
		if number % 4 == 1:
			_lamp(at.x, at.y, 74.0, Palette.OBRA, 12.0)
		elif number % 4 == 3:
			_box(at.x - 26.0, at.y - 8.0, 52.0, 22.0, 12.0, 15.0, WOOD)
			_box(at.x - 26.0, at.y - 12.0, 52.0, 6.0, 27.0, 17.0, WOOD.lightened(0.08))
		else:
			_bush(at.x, at.y, _r(24.0, 33.0), LEAF, 12.0)
		number += 1


## Un barrio entero: hileras de casas con patios entre medias.
func _quarter(race: StringName) -> void:
	var ground: Dictionary = {&"eco": Color("#7a93a8"), &"grux": Color("#b08a72"), &"jubilado": Color("#a69a80"), &"plegado": Color("#cfc6b4")}
	_pad(ground[race], 8.0)
	var rows: int = maxi(1, int(size.y / 215.0))
	var deep: float = (size.y - 20.0) / float(rows)
	for row: int in range(rows):
		var top: float = 22.0 + deep * float(row)
		for part: Vector2 in _split(size.x - 20.0, 150.0, 230.0):
			var x: float = 10.0 + part.x
			if row > 0 and row < rows - 1 and rng.randf() < 0.22:
				_yard(race, Rect2(x + 10.0, top, part.y - 20.0, deep - 26.0))
			else:
				var depth: float = deep - _r(58.0, 74.0)
				call("_house_" + race, Rect2(x + 9.0, top + 22.0, part.y - 18.0, depth), _r(62.0, 78.0) if row == 0 else _r(76.0, 112.0))


func _yard(race: StringName, area: Rect2) -> void:
	var at: Vector2 = area.get_center()
	model.add_decal(_rough(area, 60.0, 14.0), 8.0, LEAF.darkened(0.05))
	_bush(area.position.x + 26.0, area.position.y + 34.0, 24.0, LEAF, 8.0)
	match race:
		&"eco":
			_speaker(at.x - 24.0, at.y, 48.0, 72.0, 8.0)
		&"grux":
			_tooth(at.x - 34.0, at.y - 20.0, 68.0, 46.0, 84.0, Palette.HUESO, 8.0)
		&"jubilado":
			_gear(at.x, at.y, 46.0, 36.0, Palette.OXIDO)
		_:
			model.add_prism(SolidModel.corners(Rect2(at.x - 44.0, at.y - 30.0, 88.0, 60.0)), 8.0, 62.0, PAPER, PAPER, Vector2(0.04, 0.04))
	_bush(area.end.x - 26.0, area.end.y - 14.0, 20.0, LEAF, 8.0)


func _door(x: float, z: float, y: float, color: Color) -> void:
	_panel(x - 13.0, z, 26.0, 40.0, y, color, 0.0, true)
	model.add_disc(Vector3(x + 7.0, z + 19.0, y + 1.0), Vector2(2.6, 2.6), Palette.OBRA, 0.0, false, 6)


## Ecos: torres redondas con bocinas y cúpula.
func _house_eco(area: Rect2, high: float) -> void:
	var wall: Color = _pick([Color("#6fb2c4"), Color("#8e9ed0"), Color("#79c0a8")])
	_box(area.position.x, area.position.y, area.size.x, area.size.y, 8.0, high, wall, wall.lightened(0.14))
	_windows(area.position.x + 26.0, area.size.x - 30.0, 8.0 + high * 0.56, 22.0, area.end.y, area.position.y, wall.darkened(0.4))
	_door(area.position.x + 24.0, 8.0, area.end.y, wall.darkened(0.45))
	var at: Vector2 = area.get_center()
	model.add_dome(at, Vector2(minf(area.size.x, area.size.y) * 0.42, area.size.y * 0.32), 8.0 + high, 36.0, wall.lightened(0.1))
	_horn(area.end.x - 24.0, area.end.y - 12.0, 8.0 + high)


func _horn(x: float, y: float, z: float) -> void:
	model.add_rod(Vector3(x, z, y), Vector3(x, z + 26.0, y), 5.0, Palette.HIERRO_OSCURO)
	model.add_disc(Vector3(x, z + 32.0, y), Vector2(16.0, 14.0), Palette.OBRA)
	model.add_disc(Vector3(x, z + 32.0, y + 0.6), Vector2(7.0, 6.0), Palette.INK, 0.0, false)


## Grux: muralla de encía y almenas de diente.
func _house_grux(area: Rect2, high: float) -> void:
	var wall: Color = _pick([Color("#c4685c"), Color("#b5566e"), Color("#cc8156")])
	_box(area.position.x, area.position.y, area.size.x, area.size.y, 8.0, high, wall, wall.darkened(0.12))
	_windows(area.position.x + 34.0, area.size.x - 38.0, 8.0 + high * 0.5, 20.0, area.end.y, area.position.y, Palette.HUESO)
	_door(area.position.x + 24.0, 8.0, area.end.y, Palette.OXIDO_OSCURO)
	var count: int = maxi(3, int(area.size.x / 30.0))
	var step: float = area.size.x / float(count)
	for edge: float in [area.position.y + 7.0, area.end.y - 7.0]:
		for number: int in range(count):
			var spot: PackedVector2Array = SolidModel.oval(Vector2(area.position.x + step * (float(number) + 0.5), edge), Vector2(step * 0.44, 8.0), 6)
			model.add_prism(spot, 8.0 + high, 22.0, Palette.HUESO, Color.WHITE, Vector2(0.35, 0.4))


	# En la azotea, la muela de presumir o la lengua tendida al sol.
	var roof: Vector2 = area.get_center()
	if rng.randf() < 0.5:
		_tooth(roof.x - 22.0, roof.y - 26.0, 44.0, 32.0, 36.0, Color("#eab22f") if rng.randf() < 0.3 else Palette.HUESO, 8.0 + high)
	else:
		var tongue: Rect2 = Rect2(roof.x - 16.0, roof.y - 34.0, 32.0, 52.0)
		model.add_decal(SolidModel.oval(tongue.get_center(), tongue.size * 0.54, 11), 8.0 + high, Color("#e4657c"), 0.0, true)
		model.add_decal(SolidModel.corners(Rect2(roof.x - 1.5, tongue.position.y + 8.0, 3.0, 34.0)), 9.5 + high, Color("#a83c55"))


## Jubilados: casetas de chapa remendada con chimenea y antena.
func _house_jubilado(area: Rect2, high: float) -> void:
	var wall: Color = _pick(TIN)
	_box(area.position.x, area.position.y, area.size.x, area.size.y, 8.0, high * 0.86, wall)
	var x: float = area.position.x + 14.0
	while x < area.end.x - 6.0:
		_panel(x, 8.0, 3.0, high * 0.86, area.end.y, wall.darkened(0.22))
		x += 17.0
	_windows(area.position.x + 34.0, area.size.x - 38.0, 8.0 + high * 0.42, 20.0, area.end.y, area.position.y, Palette.OXIDO_OSCURO)
	_door(area.position.x + 24.0, 8.0, area.end.y, Palette.OXIDO)
	var roof: Rect2 = area.grow(5.0)
	model.add_prism(SolidModel.corners(roof), 8.0 + high * 0.86, 24.0, Palette.OXIDO, Color("#b8623c"), Vector2(0.96, 0.36))
	var stack: float = area.end.x - 30.0
	_tube(stack, area.get_center().y, 8.0, 14.0 + high * 0.86, 44.0, Palette.HIERRO, 0.9, 8)
	_tube(stack, area.get_center().y, 11.0, 58.0 + high * 0.86, 7.0, Palette.HIERRO_OSCURO, 1.0, 8)
	if rng.randf() < 0.5:
		_robot_head(area.position.x + 20.0, area.end.y - 22.0, 24.0, 8.0 + high * 0.9, _pick(SCRAP))


## Plegados: casas de papel con el tejado doblado.
func _house_plegado(area: Rect2, high: float) -> void:
	var wall: Color = _pick([PAPER, Color("#dfe6f2"), Color("#f0d9cf")])
	var roof: Color = _pick(CLOTHS)
	_box(area.position.x, area.position.y, area.size.x, area.size.y, 8.0, high * 0.7, wall)
	_windows(area.position.x + 34.0, area.size.x - 38.0, 8.0 + high * 0.3, 20.0, area.end.y, area.position.y, roof.darkened(0.3))
	_door(area.position.x + 24.0, 8.0, area.end.y, roof)
	var half: float = area.size.x * 0.5
	for side: int in range(2):
		var part: Rect2 = Rect2(area.position.x + half * float(side) - 3.0, area.position.y - 4.0, half + 6.0, area.size.y + 8.0)
		var tone: Color = roof if side == 0 else roof.lightened(0.14)
		model.add_prism(SolidModel.corners(part), 8.0 + high * 0.7, 40.0, tone, tone, Vector2(0.03, 0.72))


## Gran Mercado: puestos con toldo, género a la vista y balanza.
func _gran_mercado() -> void:
	var cloth: Color = CLOTHS[index % CLOTHS.size()]
	_pad(WOOD.darkened(0.25), 6.0)
	_box(14.0, 48.0, size.x - 28.0, 26.0, 6.0, 66.0, WOOD.darkened(0.12))
	for post: float in [16.0, size.x - 24.0]:
		_box(post, 116.0, 8.0, 8.0, 6.0, 62.0, WOOD.darkened(0.3))
	_box(14.0, 92.0, size.x - 28.0, 46.0, 6.0, 28.0, WOOD, WOOD.lightened(0.12))
	var goods: int = maxi(3, int((size.x - 40.0) / 62.0))
	var step: float = (size.x - 40.0) / float(goods)
	for number: int in range(goods):
		var x: float = 20.0 + step * float(number)
		if number == goods - 1:
			_scales(x + step * 0.5, 118.0, 34.0)
			continue
		_box(x + 4.0, 100.0, step - 8.0, 34.0, 34.0, 9.0, WOOD.darkened(0.1), Palette.OXIDO_OSCURO)
		var good: Color = _pick(GOODS)
		for row: int in range(2):
			for column: int in range(3):
				var at: Vector2 = Vector2(x + 13.0 + (step - 26.0) * float(column) * 0.5, 110.0 + 14.0 * float(row))
				model.add_dome(at, Vector2(9.0, 7.5), 41.0, 11.0, good, 7)
	_awning(4.0, 44.0, size.x - 8.0, 62.0, 80.0, 18.0, cloth)
	for basket: int in range(rng.randi_range(2, 4)):
		var spot: Vector2 = Vector2(_r(30.0, size.x - 40.0), size.y - 14.0)
		_tube(spot.x, spot.y, 15.0, 0.0, 17.0, Color("#c79a55"), 1.12, 9)
		model.add_dome(spot, Vector2(13.0, 9.0), 16.0, 10.0, GOODS[(basket + index) % GOODS.size()], 8)


func _scales(x: float, y: float, z: float) -> void:
	_box(x - 12.0, y - 7.0, 24.0, 14.0, z, 7.0, Palette.OXIDO)
	model.add_rod(Vector3(x, z + 7.0, y), Vector3(x, z + 36.0, y), 4.0, Palette.OBRA)
	model.add_rod(Vector3(x - 18.0, z + 32.0, y), Vector3(x + 18.0, z + 38.0, y), 4.0, Palette.OBRA)
	for side: float in [-18.0, 18.0]:
		_tube(x + side, y, 8.0, z + 19.0 + (3.0 if side > 0.0 else 0.0), 4.0, Palette.OBRA, 1.2, 8)


## Polígono de Reparto: naves con muelles de carga, camiones y montañas de paquetes.
func _poligono() -> void:
	_pad(Color("#8c93a0"), 6.0)
	if size.x < 330.0:
		_parcel_heap(Rect2(14.0, 34.0, size.x - 28.0, size.y - 50.0))
		return
	var wall: Color = [Color("#d2813b"), Color("#5b93b8"), Color("#6fa06a"), Color("#c0a04a")][index % 4]
	var hall: Rect2 = Rect2(12.0, 40.0, size.x - 24.0, size.y - 150.0)
	_box(hall.position.x, hall.position.y, hall.size.x, hall.size.y, 6.0, 72.0, wall, Color("#a9b2bd"))
	# Tejado en dientes de sierra, con los cristales mirando al sur.
	var teeth: int = maxi(2, int(hall.size.y / 120.0))
	var deep: float = (hall.size.y - 20.0) / float(teeth)
	for tooth: int in range(teeth):
		var y: float = hall.position.y + 16.0 + deep * float(tooth)
		var left: float = hall.position.x + 12.0
		var right: float = hall.end.x - 12.0
		var base: PackedVector3Array = PackedVector3Array([Vector3(left, 78.0, y), Vector3(right, 78.0, y), Vector3(right, 78.0, y + deep - 12.0), Vector3(left, 78.0, y + deep - 12.0)])
		var top: PackedVector3Array = PackedVector3Array([Vector3(left, 80.0, y), Vector3(right, 80.0, y), Vector3(right, 112.0, y + deep - 12.0), Vector3(left, 112.0, y + deep - 12.0)])
		model.add_loft(base, top, Color("#c3ccd6"), wall.lightened(0.2) if tooth % 2 == 0 else Color("#b4bec9"))
		for pane: Vector2 in _split(right - left - 20.0, 60.0, 80.0):
			_panel(left + 12.0 + pane.x, 86.0, pane.y - 8.0, 20.0, y + deep - 12.0, Color("#bfe9f2"), 0.4)
	for bay: Vector2 in _split(hall.size.x - 20.0, 150.0, 200.0):
		var x: float = hall.position.x + 10.0 + bay.x
		var gate: float = minf(bay.y - 36.0, 104.0)
		_panel(x + 14.0, 6.0, gate, 52.0, hall.end.y, Color("#3f4a60"), 0.0, true)
		for slat: int in range(4):
			_panel(x + 18.0, 14.0 + 11.0 * float(slat), gate - 8.0, 3.0, hall.end.y + 0.8, Color("#7787a3"))
		_panel(x + 14.0, 60.0, gate, 7.0, hall.end.y, Palette.OBRA)
		if rng.randf() < 0.5:
			_truck(x + 16.0, hall.end.y + 6.0, _pick(CLOTHS))
		else:
			_parcel_heap(Rect2(x + 8.0, hall.end.y + 18.0, gate + 12.0, 62.0))


func _parcel_heap(area: Rect2) -> void:
	var step: float = 44.0
	for row: int in range(maxi(1, int(area.size.y / 36.0))):
		var y: float = area.position.y + 36.0 * float(row)
		for column: int in range(maxi(1, int(area.size.x / step))):
			var z: float = 6.0
			var pile: int = rng.randi_range(1, 3)
			for _level: int in range(pile):
				var high: float = _r(20.0, 30.0)
				if z + high > y + OVERHANG:
					break
				_parcel(area.position.x + step * float(column) + _r(0.0, 6.0), y, _r(30.0, 39.0), high, z)
				z += high


## Camión aparcado de culo contra el muelle.
func _truck(x: float, y: float, color: Color) -> void:
	_box(x, y, 78.0, 62.0, 14.0, 54.0, PAPER, Color.WHITE)
	_box(x + 6.0, y + 62.0, 66.0, 26.0, 12.0, 38.0, color)
	_panel(x + 13.0, 30.0, 52.0, 15.0, y + 88.0, Color("#bfe9f2"), 0.0, true)
	for lamp: float in [12.0, 56.0]:
		_panel(x + lamp, 17.0, 10.0, 7.0, y + 88.0, Palette.OBRA, 0.9)
		_panel(x + lamp - 2.0, 1.0, 16.0, 12.0, y + 87.0, Palette.INK)


## Desguace de las Nueve: montones de robots en trozos, ruedas y bolas de petanca.
func _desguace() -> void:
	model.add_prism(_rough(Rect2(Vector2.ZERO, size), 60.0, 14.0), 0.0, 10.0, Color("#6f4a30"), Color("#8c6340"))
	_mountain(Rect2(size.x * 0.05, size.y * 0.16, size.x * 0.9, size.y * 0.74), _heap_height(), Palette.OXIDO_OSCURO.lightened(0.12), Palette.OXIDO, 8.0)
	_scatter(Rect2(16.0, 34.0, size.x - 32.0, size.y - 56.0), 50.0, _scrap)
	if rng.randf() < 0.5:
		for ball: int in range(3):
			model.add_dome(Vector2(size.x * 0.3 + 24.0 * float(ball), size.y - 9.0), Vector2(9.0, 7.0), 2.0, 14.0, STEEL.lightened(0.1), 8)


## Cuanto más grande el montón, más alta la montaña de basura.
func _heap_height() -> float:
	return clampf(minf(size.x, size.y) * 0.42, 50.0, 130.0)


func _scrap(at: Vector2) -> void:
	var middle: Vector2 = size * 0.5
	var near: float = 1.0 - minf(((at - middle) / middle).length(), 1.0)
	var z: float = minf(8.0 + _heap_height() * 0.8 * near, at.y + 6.0)
	var color: Color = _pick(SCRAP)
	match rng.randi_range(0, 7):
		0, 1:
			_robot_head(at.x - 20.0, at.y - 12.0, _r(30.0, 44.0), z, color, rng.randf() < 0.18)
		2:
			_gear(at.x, at.y, z + 20.0, _r(20.0, 28.0), color)
		3:
			_robot_arm(Vector3(at.x - 16.0, z, at.y), Vector3(at.x + _r(6.0, 28.0), z + _r(24.0, 42.0), at.y), 12.0, color)
		4:
			_tube(at.x, at.y, 21.0, z, 13.0, Color("#3b3448"), 1.0, 11)
			model.add_decal(SolidModel.oval(at, Vector2(10.0, 8.0), 9), z + 13.0, Palette.INK)
		5:
			_box(at.x - 24.0, at.y - 16.0, 48.0, 32.0, z, _r(18.0, 32.0), color)
			_panel(at.x - 16.0, z + 6.0, 20.0, 8.0, at.y + 16.0, color.darkened(0.35))
		6:
			_tube(at.x, at.y, 15.0, z, 36.0, color, 1.0, 9)
			_tube(at.x, at.y, 15.4, z + 14.0, 7.0, Palette.OBRA, 1.0, 9)
		_:
			model.add_rod(Vector3(at.x - 28.0, z, at.y + 6.0), Vector3(at.x + 24.0, z + 30.0, at.y - 6.0), 8.0, STEEL)


## La Última Ruta: gasolinera, motel y almacén de carretera, y medianas con neumáticos.
func _ultima_ruta() -> void:
	if size.x < 150.0:
		_guard_rail()
		return
	_pad(Color("#a08872"), 6.0)
	match index % 3:
		0:
			_gas_station()
		1:
			_motel()
		_:
			_road_store()


func _guard_rail() -> void:
	_pad(Color("#c0a688"), 7.0, true)
	for part: Vector2 in _split(size.y, 62.0, 84.0):
		var y: float = part.x + 28.0
		if rng.randf() < 0.55:
			for tyre: int in range(rng.randi_range(2, 4)):
				_tube(size.x * 0.5 + _r(-3.0, 3.0), y + 6.0, 27.0, 6.0 + 13.0 * float(tyre), 13.0, Color("#40384e") if tyre % 2 == 0 else Palette.HUESO, 1.0, 11)
		elif rng.randf() < 0.5:
			_sign(12.0, y + 14.0, 64.0, 30.0, 34.0, [Palette.OBRA, Color("#3f8f6a"), Palette.HUESO][rng.randi_range(0, 2)])
		else:
			_box(10.0, y - 4.0, size.x - 20.0, 26.0, 6.0, 30.0, Palette.HUESO)
			for band: int in range(2):
				_panel(16.0 + 30.0 * float(band), 6.0, 15.0, 30.0, y + 22.0, Color("#d8412f"))


func _gas_station() -> void:
	var shop: Rect2 = Rect2(24.0, 44.0, size.x - 48.0, 170.0)
	_box(shop.position.x, shop.position.y, shop.size.x, shop.size.y, 6.0, 74.0, Palette.HUESO, Color("#d8c8a8"))
	_box(shop.position.x - 6.0, shop.end.y - 12.0, shop.size.x + 12.0, 18.0, 66.0, 24.0, Color("#d8412f"))
	_windows(shop.position.x + 60.0, shop.size.x - 80.0, 22.0, 30.0, shop.end.y, shop.position.y, Color("#d8412f"))
	_door(shop.position.x + 34.0, 6.0, shop.end.y, Palette.AZUL)
	for x: float in [70.0, size.x - 84.0]:
		_box(x, 300.0, 14.0, 14.0, 6.0, 92.0, STEEL)
		_box(x, size.y - 100.0, 14.0, 14.0, 6.0, 92.0, STEEL)
	for pump: float in [0.32, 0.5, 0.68]:
		var x: float = size.x * pump - 17.0
		_box(x, 396.0, 34.0, 24.0, 6.0, 56.0, Color("#d8412f"))
		_panel(x + 6.0, 38.0, 22.0, 15.0, 420.0, Palette.CIAN, 0.9, true)
		model.add_rod(Vector3(x + 34.0, 46.0, 412.0), Vector3(x + 44.0, 16.0, 418.0), 5.0, Palette.INK, false)
	_box(44.0, 270.0, size.x - 88.0, 92.0, 98.0, 16.0, Color("#d8412f"), Palette.HUESO)
	_panel(60.0, 102.0, size.x - 120.0, 5.0, 362.0, Palette.OBRA, 1.0)
	model.add_light(Vector3(size.x * 0.5, 96.0, 366.0), 170.0, Palette.OBRA)
	_sign(size.x - 122.0, size.y - 18.0, 84.0, 48.0, 40.0, Palette.OBRA)
	_tyre_pile(70.0, size.y - 40.0)


func _tyre_pile(x: float, y: float) -> void:
	for tyre: int in range(4):
		_tube(x + _r(-3.0, 3.0), y, 26.0, 6.0 + 13.0 * float(tyre), 13.0, Color("#40384e"), 1.0, 11)


func _motel() -> void:
	var wall: Color = Color("#5fa7a0")
	for floor_level: int in range(2):
		var top: float = 46.0 + 210.0 * float(floor_level)
		var wing: Rect2 = Rect2(20.0, top, size.x - 40.0, 140.0)
		_box(wing.position.x, wing.position.y, wing.size.x, wing.size.y, 6.0, 72.0, wall if floor_level == 0 else Color("#d9875f"), Color("#b9ad98"))
		var rooms: int = maxi(3, int(wing.size.x / 105.0))
		var step: float = wing.size.x / float(rooms)
		for room: int in range(rooms):
			_door(wing.position.x + step * float(room) + 26.0, 6.0, wing.end.y, _pick(CLOTHS))
			_windows(wing.position.x + step * float(room) + 42.0, 44.0, 24.0, 22.0, wing.end.y, wing.position.y, Palette.HUESO)
		_box(wing.position.x - 4.0, wing.end.y - 4.0, wing.size.x + 8.0, 22.0, 70.0, 9.0, Color("#8a4a3a"))
	_sign(34.0, size.y - 22.0, 104.0, 56.0, 46.0, Palette.ROSA, 3)
	model.add_light(Vector3(86.0, 80.0, size.y - 22.0), 130.0, Palette.ROSA)
	for bush: float in [0.45, 0.6, 0.78]:
		_cactus_pot(size.x * bush, size.y - 40.0)


func _cactus_pot(x: float, y: float) -> void:
	_tube(x, y, 17.0, 6.0, 20.0, Color("#c0683c"), 1.14, 9)
	_tube(x, y, 10.0, 26.0, 42.0, LEAF, 0.85, 8)


func _road_store() -> void:
	var hall: Rect2 = Rect2(22.0, 46.0, size.x - 44.0, 250.0)
	_box(hall.position.x, hall.position.y, hall.size.x, hall.size.y, 6.0, 66.0, Color("#b9713d"))
	model.add_prism(SolidModel.corners(hall.grow(6.0)), 72.0, 52.0, Color("#8894b5"), Color("#a5b0cc"), Vector2(1.0, 0.22))
	_panel(size.x * 0.5 - 60.0, 6.0, 120.0, 58.0, hall.end.y, Palette.OXIDO_OSCURO, 0.0, true)
	for beam: float in [0.0, 1.0]:
		model.add_sheet(PackedVector3Array([
			Vector3(size.x * 0.5 - 56.0 + 60.0 * beam, 10.0, hall.end.y + 2.0), Vector3(size.x * 0.5 - 48.0 + 60.0 * beam, 10.0, hall.end.y + 2.0),
			Vector3(size.x * 0.5 - 4.0 + 60.0 * beam, 60.0, hall.end.y + 2.0), Vector3(size.x * 0.5 - 12.0 + 60.0 * beam, 60.0, hall.end.y + 2.0),
		]), WOOD, 0.0, false)
	_parcel_heap(Rect2(34.0, hall.end.y + 40.0, size.x * 0.36, 160.0))
	_truck(size.x - 130.0, hall.end.y + 26.0, Color("#3f8fc0"))
	_truck(size.x - 240.0, hall.end.y + 60.0, Color("#d8412f"))
	_tyre_pile(size.x - 60.0, size.y - 36.0)


func _speaker(x: float, y: float, w: float, h: float, z: float) -> void:
	_box(x, y, w, w * 0.6, z, h, Color("#4c4a78"), Color("#6a68a0"))
	var front: float = y + w * 0.6
	model.add_disc(Vector3(x + w * 0.5, z + h * 0.32, front), Vector2(w, w) * 0.34, Palette.CIAN)
	model.add_disc(Vector3(x + w * 0.5, z + h * 0.32, front + 0.6), Vector2(w, w) * 0.2, Palette.INK, 0.0, false)
	model.add_disc(Vector3(x + w * 0.5, z + h * 0.78, front), Vector2(w, w) * 0.18, Palette.HUESO)
