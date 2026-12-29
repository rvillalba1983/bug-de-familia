class_name ZoneBase
extends Sandbox
## Zona genérica del mundo (ADR 0027). La escena es fija y la geometría, la
## población y los objetos se declaran en data/zones/<id>.json.
##
## La zona de despliegue cero conserva su escena propia (`DespliegueCeroZone
## extends ZoneBase`). Las zonas provisionales usan `scenes/zones/zone.tscn`, que
## monta el suelo, los bloques de forma, los corredores y los puntos de guardado
## del JSON.

signal transition_requested(to_zone: String)

const RARE_ART_SIZE: Vector2 = Vector2(42.0, 37.2)
const ART_FOLDER: String = "res://art/shared/"
const FAST_TRAVEL_LABEL: String = "UI_FAST_TRAVEL"
const FAST_TRAVEL_ITEM: String = "fast_travel_"
const PROGENITOR_ITEM_PREFIX: String = "progenitor_"
const SIGN_LABEL: String = "UI_ZONE_SIGN"
const SIGN_SHOW_TIME: float = 3.0
## Altura de los muros de corredor: por encima de las 48 u de las salas, para que
## el frente oculte el tramo siguiente en la proyección y el pasillo tenga identidad.
const CORRIDOR_WALL_HEIGHT: float = 200.0
## Profundidad de la lengüeta del fondo de las bocas sur: la justa para que su
## tejado no llegue a los pies de quien aparece en el pasillo.
const BACKDROP_LIP: float = 16.0
## Distancia de la señal de la boca hacia dentro de la sala.
const SIGN_LIFT: float = 150.0
## Catálogo de señales del director: `señal_01`..`señal_10`. Si el corredor no
## declara `sign`, se elige una por el destino (ADR 0034).
const SIGN_PREFIX: String = "señal_"
const SIGN_COUNT: int = 10
## Nombre de la zona destino que se superpone al cartel de la señal: tipografía
## grande con contorno de tinta y fondo semitransparente para que se lea encima.
const SIGN_NAME_SIZE: int = 26
const SIGN_NAME_OUTLINE: int = 6
## Desplazamiento del nombre respecto al ancla de la señal: 0 lo centra sobre el
## cartel (la señal mide 200 × 125 u con la proporción 512 × 320).
const SIGN_NAME_DROP: float = 0.0
## Fondo del nombre: tinta semitransparente para que el cartel se siga viendo
## detrás del texto, con el contorno de tinta del arte.
const SIGN_NAME_BG_ALPHA: float = 0.35
## Los textos de la boca van por encima de los muros; el nombre, sobre la señal.
const SIGN_SPRITE_Z: int = 1
const SIGN_NAME_Z: int = 2
## Fachadas genéricas de corredor (P-53), dibujadas por el agente `arte` el 17-nov
## (registro en `docs/36_pipeline_graficos.md`). Se alternan por orden de montaje.
## Son el **fallback** de seguridad: desde el 26-nov las 24 zonas tienen catálogo
## propio, pero se conserva para una zona todavía no registrada (ADR 0044).
const CORRIDOR_FACADE_ART_DEFAULT: Array[String] = [
	"res://art/shared/fachada_corredor_01.svg",
	"res://art/shared/fachada_corredor_02.svg",
	"res://art/shared/fachada_corredor_03.svg",
	"res://art/shared/fachada_corredor_04.svg",
]
## Fachadas propias por zona (P-56 y ADR 0044): las 24 zonas declaran aquí sus
## 4 SVGs. Si una zona no aparece, se usa `CORRIDOR_FACADE_ART_DEFAULT`.
## Único punto donde cambiar el juego de fachadas de un zona: no se toca ni datos
## (JSON) ni la lógica de montaje (`_build_corridor_facades`).
const CORRIDOR_FACADE_ART_BY_ZONE: Dictionary = {
	"cumbre": [
		"res://art/shared/fachada_corredor_cumbre_01.svg",
		"res://art/shared/fachada_corredor_cumbre_02.svg",
		"res://art/shared/fachada_corredor_cumbre_03.svg",
		"res://art/shared/fachada_corredor_cumbre_04.svg",
	],
	"desguace": [
		"res://art/shared/fachada_corredor_desguace_01.svg",
		"res://art/shared/fachada_corredor_desguace_02.svg",
		"res://art/shared/fachada_corredor_desguace_03.svg",
		"res://art/shared/fachada_corredor_desguace_04.svg",
	],
	"encrucijada": [
		"res://art/shared/fachada_corredor_encrucijada_01.svg",
		"res://art/shared/fachada_corredor_encrucijada_02.svg",
		"res://art/shared/fachada_corredor_encrucijada_03.svg",
		"res://art/shared/fachada_corredor_encrucijada_04.svg",
	],
	"gran_cruce": [
		"res://art/shared/fachada_corredor_gran_cruce_01.svg",
		"res://art/shared/fachada_corredor_gran_cruce_02.svg",
		"res://art/shared/fachada_corredor_gran_cruce_03.svg",
		"res://art/shared/fachada_corredor_gran_cruce_04.svg",
	],
	"gran_mercado": [
		"res://art/shared/fachada_corredor_gran_mercado_01.svg",
		"res://art/shared/fachada_corredor_gran_mercado_02.svg",
		"res://art/shared/fachada_corredor_gran_mercado_03.svg",
		"res://art/shared/fachada_corredor_gran_mercado_04.svg",
	],
	"paso": [
		"res://art/shared/fachada_corredor_paso_01.svg",
		"res://art/shared/fachada_corredor_paso_02.svg",
		"res://art/shared/fachada_corredor_paso_03.svg",
		"res://art/shared/fachada_corredor_paso_04.svg",
	],
	"poligono": [
		"res://art/shared/fachada_corredor_poligono_01.svg",
		"res://art/shared/fachada_corredor_poligono_02.svg",
		"res://art/shared/fachada_corredor_poligono_03.svg",
		"res://art/shared/fachada_corredor_poligono_04.svg",
	],
	"taller": [
		"res://art/shared/fachada_corredor_taller_01.svg",
		"res://art/shared/fachada_corredor_taller_02.svg",
		"res://art/shared/fachada_corredor_taller_03.svg",
		"res://art/shared/fachada_corredor_taller_04.svg",
	],
	"despliegue_cero": [
		"res://art/shared/fachada_corredor_despliegue_cero_01.svg",
		"res://art/shared/fachada_corredor_despliegue_cero_02.svg",
		"res://art/shared/fachada_corredor_despliegue_cero_03.svg",
		"res://art/shared/fachada_corredor_despliegue_cero_04.svg",
	],
	"antecamara": [
		"res://art/shared/fachada_corredor_antecamara_01.svg",
		"res://art/shared/fachada_corredor_antecamara_02.svg",
		"res://art/shared/fachada_corredor_antecamara_03.svg",
		"res://art/shared/fachada_corredor_antecamara_04.svg",
	],
	"archivo": [
		"res://art/shared/fachada_corredor_archivo_01.svg",
		"res://art/shared/fachada_corredor_archivo_02.svg",
		"res://art/shared/fachada_corredor_archivo_03.svg",
		"res://art/shared/fachada_corredor_archivo_04.svg",
	],
	"asamblea": [
		"res://art/shared/fachada_corredor_asamblea_01.svg",
		"res://art/shared/fachada_corredor_asamblea_02.svg",
		"res://art/shared/fachada_corredor_asamblea_03.svg",
		"res://art/shared/fachada_corredor_asamblea_04.svg",
	],
	"atajo": [
		"res://art/shared/fachada_corredor_atajo_01.svg",
		"res://art/shared/fachada_corredor_atajo_02.svg",
		"res://art/shared/fachada_corredor_atajo_03.svg",
		"res://art/shared/fachada_corredor_atajo_04.svg",
	],
	"camara": [
		"res://art/shared/fachada_corredor_camara_01.svg",
		"res://art/shared/fachada_corredor_camara_02.svg",
		"res://art/shared/fachada_corredor_camara_03.svg",
		"res://art/shared/fachada_corredor_camara_04.svg",
	],
	"camino": [
		"res://art/shared/fachada_corredor_camino_01.svg",
		"res://art/shared/fachada_corredor_camino_02.svg",
		"res://art/shared/fachada_corredor_camino_03.svg",
		"res://art/shared/fachada_corredor_camino_04.svg",
	],
	"canon": [
		"res://art/shared/fachada_corredor_canon_01.svg",
		"res://art/shared/fachada_corredor_canon_02.svg",
		"res://art/shared/fachada_corredor_canon_03.svg",
		"res://art/shared/fachada_corredor_canon_04.svg",
	],
	"cementerio": [
		"res://art/shared/fachada_corredor_cementerio_01.svg",
		"res://art/shared/fachada_corredor_cementerio_02.svg",
		"res://art/shared/fachada_corredor_cementerio_03.svg",
		"res://art/shared/fachada_corredor_cementerio_04.svg",
	],
	"colmena": [
		"res://art/shared/fachada_corredor_colmena_01.svg",
		"res://art/shared/fachada_corredor_colmena_02.svg",
		"res://art/shared/fachada_corredor_colmena_03.svg",
		"res://art/shared/fachada_corredor_colmena_04.svg",
	],
	"el_enchufe": [
		"res://art/shared/fachada_corredor_el_enchufe_01.svg",
		"res://art/shared/fachada_corredor_el_enchufe_02.svg",
		"res://art/shared/fachada_corredor_el_enchufe_03.svg",
		"res://art/shared/fachada_corredor_el_enchufe_04.svg",
	],
	"instalacion": [
		"res://art/shared/fachada_corredor_instalacion_01.svg",
		"res://art/shared/fachada_corredor_instalacion_02.svg",
		"res://art/shared/fachada_corredor_instalacion_03.svg",
		"res://art/shared/fachada_corredor_instalacion_04.svg",
	],
	"lonja": [
		"res://art/shared/fachada_corredor_lonja_01.svg",
		"res://art/shared/fachada_corredor_lonja_02.svg",
		"res://art/shared/fachada_corredor_lonja_03.svg",
		"res://art/shared/fachada_corredor_lonja_04.svg",
	],
	"sendero": [
		"res://art/shared/fachada_corredor_sendero_01.svg",
		"res://art/shared/fachada_corredor_sendero_02.svg",
		"res://art/shared/fachada_corredor_sendero_03.svg",
		"res://art/shared/fachada_corredor_sendero_04.svg",
	],
	"ultima_ruta": [
		"res://art/shared/fachada_corredor_ultima_ruta_01.svg",
		"res://art/shared/fachada_corredor_ultima_ruta_02.svg",
		"res://art/shared/fachada_corredor_ultima_ruta_03.svg",
		"res://art/shared/fachada_corredor_ultima_ruta_04.svg",
	],
	"valle": [
		"res://art/shared/fachada_corredor_valle_01.svg",
		"res://art/shared/fachada_corredor_valle_02.svg",
		"res://art/shared/fachada_corredor_valle_03.svg",
		"res://art/shared/fachada_corredor_valle_04.svg",
	],
}
## Suelos por lore (ADR 0044). Se reutilizan las tres texturas de la beta y se
## añaden cinco biomas horneados en local con `tools/art/ground_gen.py`. El tinte
## solo modula el dibujo: no cambia colisiones, alcances ni detección.
const FLOOR_TEXTURES: Dictionary = {
	"bosque": preload("res://art/shared/suelo_bosque.png"),
	"ciudad": preload("res://art/shared/suelo_ciudad.png"),
	"barro": preload("res://art/shared/suelo_barro.png"),
	"taller": preload("res://art/shared/suelo_taller.png"),
	"mercado": preload("res://art/shared/suelo_mercado.png"),
	"archivo": preload("res://art/shared/suelo_archivo.png"),
	"colmena": preload("res://art/shared/suelo_colmena.png"),
	"piedra": preload("res://art/shared/suelo_piedra.png"),
}
## Zona → [bioma, tinte]. `despliegue_cero` se pinta aparte en su propia escena,
## pero se registra para que las 24 zonas tengan identidad declarada.
const FLOOR_ART_BY_ZONE: Dictionary = {
	"despliegue_cero": ["bosque", Color(1.0, 1.0, 1.0)],
	"cumbre": ["ciudad", Color(0.86, 0.80, 0.98)],
	"desguace": ["barro", Color(1.0, 0.85, 0.72)],
	"encrucijada": ["ciudad", Color(0.75, 0.98, 1.0)],
	"gran_cruce": ["ciudad", Color(1.0, 0.95, 0.72)],
	"gran_mercado": ["mercado", Color(1.0, 0.92, 0.72)],
	"paso": ["bosque", Color(0.80, 1.0, 0.78)],
	"poligono": ["taller", Color(0.78, 0.90, 1.0)],
	"taller": ["taller", Color(1.0, 0.86, 0.70)],
	"antecamara": ["ciudad", Color(0.78, 0.90, 1.0)],
	"archivo": ["archivo", Color(1.0, 0.96, 0.86)],
	"asamblea": ["colmena", Color(0.82, 1.0, 0.72)],
	"atajo": ["bosque", Color(0.90, 0.92, 0.70)],
	"camara": ["taller", Color(0.70, 0.95, 1.0)],
	"camino": ["mercado", Color(1.0, 0.88, 0.66)],
	"canon": ["piedra", Color(1.0, 0.82, 0.68)],
	"cementerio": ["piedra", Color(0.95, 0.95, 0.92)],
	"colmena": ["colmena", Color(0.90, 1.0, 0.65)],
	"el_enchufe": ["taller", Color(0.78, 0.95, 1.0)],
	"instalacion": ["taller", Color(0.78, 0.95, 0.98)],
	"lonja": ["mercado", Color(1.0, 0.82, 0.90)],
	"sendero": ["bosque", Color(0.82, 1.0, 0.78)],
	"ultima_ruta": ["mercado", Color(1.0, 0.82, 0.66)],
	"valle": ["bosque", Color(0.78, 0.98, 0.92)],
}
## Umbrales de noche usados también por la música de las 24 zonas.
const NIGHT_START: int = 21
const NIGHT_PEACE_FRAMES: int = 10
const NIGHT_END: int = 8
const FACADE_GLOW: float = 130.0
const DECOR_MARGIN: float = 14.0
## Provisional: distancia a la que un grupo se mete en la pelea de los suyos.
## Calidad provisional de la pieza que se gana en una batalla, de 0 a 1.
const BATTLE_PRIZE_SCORE: float = 0.7
const CONSPI_MISTAKE: float = 0.35
const BURST_RADIUS: float = 170.0
const CHAINS_IN_SUMMARY: int = 3
const GROUP_REACT_RADIUS: float = 250.0
## Provisional: de un barrio lleno no se te echa encima todo el mundo a la vez.
const GROUP_REACT_MAX: int = 6

var definition: ZoneDefinition = null
var live_world: LiveWorld = null
var protagonist: ProtagonistVoice
var whispers: NeighbourWhispers
var battles: BattleDirector = null
var music: MusicDirector = null
## Solo en las zonas cuyo JSON declara `case` (ruta del caso con sus retos).
var zone_challenges: ZoneChallenges = null
## Solo en las zonas cuyo JSON declara `hazards`. La primera ciudad monta los suyos.
var zone_hazards: ZoneHazards = null
## Solo en las zonas cuyo JSON declara `climate`: desgastan piezas o callan a las IAs (ADR 0061).
var zone_climate: ZoneClimate = null
## Grupos errantes que están de paso (ADR 0062).
var zone_wanderers: ZoneWanderers = null
var zone_double: ZoneDouble = null
var zone_boss: ZoneBoss = null
var zone_pranks: ZonePranks = null
var zone_fame: ZoneFame = null
var zone_funeral: ZoneFuneral = null
var zone_reunion: ZoneReunion = null
var zone_memories: ZoneMemories = null
var zone_votes: ZoneVotes = null
var zone_press: ZonePress = null
## Rarezas de la partida (ADR 0080 a 0083).
var zone_shadow: ZoneShadow
var zone_cult: ZoneCult
var zone_knower: ZoneKnower
var zone_critter: ZoneCritter
var dares: AiDares
## Rasgos de cada raza y robos de los Grux (ADR 0101).
var zone_traits: ZoneTraits
var zone_grux: ZoneGrux
## Gravedad, tiempo y demás cosas que se estropean (ADR 0105).
var zone_phenomena: ZonePhenomena
## La IA que se sale de tu cabeza a pegarte (ADR 0103).
var zone_brawl: ZoneBrawl
var combos: PieceCombos
var opinions: PieceOpinions
var rare_pieces: RarePieces
## Guerras con las zonas vecinas; null sin gestor o sin caso.
var zone_front: ZoneFront = null
## Cambios permanentes de la zona (`changes` en su JSON, ADR 0060).
var zone_changes: ZoneChanges = null

## Aspecto de la zona: decoración del suelo, ambiente y filtro de pantalla (ADR 0058).
var decor: ZoneDecor
var atmosphere: ZoneAtmosphere
var screen_filter: ScreenFilter
## Vista de siempre o tercera persona (ADR 0084).
var views: ViewSwitcher
## Situaciones que se quedan con la cámara un momento (ADR 0086).
var gags: ViewGags

var _case_data: Dictionary = {}
## Reparto de esta partida (ADR 0063), que pone el gestor antes de montar la zona.
var layout: Dictionary = {}

var _zone_enemy_ids: Dictionary = {}
var _zone_materials: Dictionary = {}
## Progenitores guionados: id -> guardia, y id -> bocadillo para el diálogo.
var _zone_progenitors: Dictionary = {}
var _progenitor_bubbles: Dictionary = {}
var _corridor_areas: Array[Area2D] = []
## Edificios que delimitan los corredores (P-53). No van en `walls`: esa lista es
## la que se atenúa al tapar a un personaje y estas fachadas nunca se atenúan.
var corridor_facades: Array[CorridorFacade] = []
## Nombre de la zona destino de cada boca, por id de la zona destino.
var _zone_signs: Dictionary = {}


func zone_definition() -> ZoneDefinition:
	return definition


## Identificador de la zona para seleccionar la música. Cada zona puede
## superponerlo: despliegue_cero lo deriva de la posición del jugador.
func music_zone() -> String:
	return definition.id if definition != null else ""


## Las zonas genéricas solo suenan con sus propios cues de tensión.
func music_prefers_own_zone() -> bool:
	return true


func set_definition(zone: ZoneDefinition) -> void:
	definition = zone


func world_size() -> Vector2:
	return _definition().world_size()


func floor_rect() -> Rect2:
	return _definition().floor_rect()


func start_point() -> Vector2:
	return _definition().start()


func wall_rects() -> Array[Rect2]:
	if not _definition().has("walls"):
		return []
	return _definition().rects("walls")


func low_cover_rects() -> Array[Rect2]:
	if not _definition().has("low_covers"):
		return []
	return _definition().rects("low_covers")


func door_rects() -> Array[Rect2]:
	return ZoneChallenges.door_rects_of(case_data())


func save_point_positions() -> Array[Vector2]:
	if not _definition().has("save_points"):
		return [start_point()]
	return _definition().points("save_points")


func open_spots() -> Array[Vector2]:
	if not _definition().has("open_spots"):
		return [start_point()]
	return _definition().points("open_spots")


func shape_blocks() -> Array[Rect2]:
	return _definition().shape_blocks()


func corridor_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for corridor: Dictionary in _definition().corridors():
		result.append(corridor["rect"])
	return result


## Estado del mundo vivo, para que el gestor lo persista al salir de la zona.
func world_state() -> Dictionary:
	return live_world.to_dict() if live_world != null else {}


func population_counts() -> Dictionary:
	var counts: Dictionary = {}
	if live_world == null:
		return counts
	for id: String in live_world.sim.npc_ids:
		var npc: NpcState = live_world.sim.npcs[id]
		if npc.alive:
			counts[npc.species] = int(counts.get(npc.species, 0)) + 1
	return counts


## El gestor llama a esto después de montar la escena y aplicar el guardado.
func after_enter(from_zone: String) -> void:
	if not from_zone.is_empty():
		# Si el paso se ha hundido se llega de viaje rápido, y no se aparece en el hueco.
		var is_cut: bool = zone_changes.cut_to.has(from_zone)
		player.global_position = start_point() if is_cut else _definition().entry_point(from_zone)
	freeze_player(false)
	_build_wanderers()


## Hace falta saber dónde está el jugador y tener ya aplicada la partida guardada.
func _build_wanderers() -> void:
	if zone_manager == null or not investigation.enabled:
		return
	zone_wanderers = ZoneWanderers.new()
	zone_wanderers.level = self
	zone_wanderers.wanderers = zone_manager.wanderers
	add_child(zone_wanderers)
	zone_wanderers.build()
	zone_double = ZoneDouble.new()
	zone_double.level = self
	zone_double.pursuer = zone_manager.pursuer
	add_child(zone_double)
	if live_world != null:
		zone_pranks = ZonePranks.new()
		zone_pranks.level = self
		zone_pranks.deeds = zone_manager.deeds
		add_child(zone_pranks)
		zone_pranks.build()
	_build_boss()
	zone_front = ZoneFront.new()
	zone_front.level = self
	zone_front.wars = zone_manager.wars
	add_child(zone_front)
	zone_front.build()
	if live_world != null:
		zone_fame = ZoneFame.new()
		zone_fame.level = self
		zone_fame.deeds = zone_manager.deeds
		add_child(zone_fame)
		zone_fame.build()
		zone_funeral = ZoneFuneral.new()
		zone_funeral.level = self
		zone_funeral.deeds = zone_manager.deeds
		add_child(zone_funeral)
		zone_funeral.build()
		zone_reunion = ZoneReunion.new()
		zone_reunion.level = self
		zone_reunion.deeds = zone_manager.deeds
		add_child(zone_reunion)
		zone_memories = ZoneMemories.new()
		zone_memories.level = self
		zone_memories.manager = zone_manager
		add_child(zone_memories)
		zone_memories.build()
		zone_press = ZonePress.new()
		zone_press.level = self
		zone_press.manager = zone_manager
		add_child(zone_press)
		zone_press.build()
		zone_grux = ZoneGrux.new()
		zone_grux.level = self
		zone_grux.manager = zone_manager
		add_child(zone_grux)
		zone_grux.build()
		zone_shadow = ZoneShadow.new()
		zone_cult = ZoneCult.new()
		zone_knower = ZoneKnower.new()
		zone_critter = ZoneCritter.new()
		for oddity: Node in [zone_shadow, zone_cult, zone_knower, zone_critter]:
			oddity.set("level", self)
			oddity.set("manager", zone_manager)
			add_child(oddity)
			oddity.call("build")
	zone_brawl = ZoneBrawl.new()
	zone_brawl.level = self
	zone_brawl.manager = zone_manager
	add_child(zone_brawl)
	zone_brawl.build()
	zone_phenomena = ZonePhenomena.new()
	zone_phenomena.level = self
	zone_phenomena.manager = zone_manager
	add_child(zone_phenomena)
	zone_phenomena.build()
	zone_votes = ZoneVotes.new()
	zone_votes.level = self
	add_child(zone_votes)
	zone_votes.build()


func _ready() -> void:
	super()
	music = MusicDirector.new()
	music.level = self
	add_child(music)
	views = ViewSwitcher.new()
	views.zone = self
	add_child(views)
	zone_traits = ZoneTraits.new()
	zone_traits.level = self
	add_child(zone_traits)
	gags = ViewGags.new()
	gags.level = self
	add_child(gags)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_apply_night_peace()
	player.body.is_night = is_night()


func _connect_body() -> void:
	super()
	player.body.piece_burst.connect(_on_piece_burst)
	protagonist.connect_body(player.body)


func _connect_systems() -> void:
	super()
	protagonist.connect_world()


## Metralla y explosiones de piezas al romperse.
func _on_piece_burst(effects: Dictionary) -> void:
	if effects.has("burst_noise"):
		noise_bus.emit_noise(player.global_position, float(effects["burst_noise"]))
	if effects.has("burst_stun"):
		for enemy: Guard in guards():
			if not enemy.is_down() and enemy.global_position.distance_to(player.global_position) <= BURST_RADIUS:
				enemy.stun(float(effects["burst_stun"]))


## Al morir se cuenta hasta dónde llegó cada cadena de sucesos de la zona.
func _show_game_over() -> void:
	super()
	overlay.add_line(protagonist.pick_line("death"))
	for chain: String in live_world.sim.chain_summaries(CHAINS_IN_SUMMARY):
		overlay.add_line(chain)


func local_hour() -> int:
	return posmod(WorldCalendar.now_local() / 3600, 24)


func is_night() -> bool:
	var hour: int = local_hour()
	return hour >= NIGHT_START or hour < NIGHT_END


func _apply_night_peace() -> void:
	if Engine.get_physics_frames() % NIGHT_PEACE_FRAMES != 0:
		return
	var night: bool = is_night()
	for enemy: Guard in guards():
		# Un jefe despierto o tu doble no se acuestan a media pelea.
		if enemy.detector.faction == "jubilado" and not _never_sleeps(enemy):
			enemy.set_night_rest(night)


func _never_sleeps(enemy: Guard) -> bool:
	return (zone_boss != null and zone_boss.fighter == enemy) \
		or (zone_double != null and zone_double.node == enemy)


func freeze_player(frozen: bool) -> void:
	if not is_instance_valid(player):
		return
	player.set_physics_process(not frozen)
	player.set_process_unhandled_input(not frozen)


func is_in_combat() -> bool:
	return fight != null and fight.phase != FightDirector.Phase.CALM


func _build_world() -> void:
	super()
	_build_corridors()
	_build_fast_travel()
	_build_look()


## Decoración, sombras y luces. Va al final: necesita saber dónde está todo lo demás.
func _build_look() -> void:
	var biome: String = str(_floor_art()[0])
	decor = ZoneDecor.new()
	decor.scatter(definition.id if definition != null else "", biome, floor_rect(), _decor_keep_out(), decor_clear_points())
	var casters: Array[Dictionary] = []
	var lights: Array[Dictionary] = []
	for index: int in range(shape_blocks().size()):
		decor.add_block(shape_blocks()[index], Palette.NEONES[index % Palette.NEONES.size()])
	for node: Node in actors.get_children():
		if node is Wall:
			var wall: Wall = node
			if wall.kind != Wall.Kind.BACKDROP and wall.kind != Wall.Kind.DOOR and not wall.is_tree():
				casters.append({"footprint": wall.footprint, "height": wall.front_height})
			lights.append_array(wall.lit_windows())
	for index: int in range(corridor_facades.size()):
		var facade: CorridorFacade = corridor_facades[index]
		casters.append({"footprint": facade.footprint, "height": facade.front_height})
		lights.append({
			"at": Vector2(facade.footprint.get_center().x, facade.footprint.end.y - facade.front_height * 0.5),
			"radius": FACADE_GLOW, "color": Palette.NEONES[index % Palette.NEONES.size()],
		})
	decor.cast_shadows(casters)
	decor.finish()
	ground.add_child(decor)
	ground.move_child(decor, 0)
	if atmosphere == null:
		atmosphere = ZoneAtmosphere.new()
		atmosphere.hour_source = func() -> float: return float(posmod(WorldCalendar.now_local(), 86400)) / 3600.0
		atmosphere.grade = ZoneAtmosphere.GRADES[biome]
		add_child(atmosphere)
	atmosphere.add_lights(lights + decor.lights)
	atmosphere.add_eyes(guards)
	atmosphere.set_shadows(decor.shadows)


## Rectángulos donde no va decoración suelta.
func _decor_keep_out() -> Array[Rect2]:
	var result: Array[Rect2] = _all_blockers()
	result.append_array(door_rects())
	if zone_hazards != null:
		result.append_array(zone_hazards.awnings)
	for index: int in range(result.size()):
		result[index] = result[index].grow(DECOR_MARGIN)
	return result


## Todo lo que se usa, se recoge o explota, para que la decoración no lo tape ni lo imite.
func decor_clear_points() -> Array[Vector2]:
	var result: Array[Vector2] = [start_point()]
	result.append_array(save_point_positions())
	for node: Node in actors.get_children():
		if node is Node2D and not (node is Wall or node is CorridorFacade or node is Guard):
			result.append((node as Node2D).position)
	return result


func _build_boundaries() -> void:
	LevelBounds.build(self, floor_rect(), corridor_rects())


func _build_walls() -> void:
	for rect: Rect2 in wall_rects():
		_add_wall(rect, SandboxLayout.WALL_FRONT_HEIGHT, Wall.Kind.SOLID)
	for rect: Rect2 in low_cover_rects():
		_add_wall(rect, SandboxLayout.LOW_FRONT_HEIGHT, Wall.Kind.LOW)
	for rect: Rect2 in shape_blocks():
		_add_blocker(rect)
	var doors: Array[Rect2] = door_rects()
	# Las puertas de un caso las monta `ZoneChallenges`, que sabe abrirlas.
	if not doors.is_empty() and case_data().is_empty():
		door = _add_wall(doors[0], SandboxLayout.WALL_FRONT_HEIGHT, Wall.Kind.DOOR)
		door.label_key = "ITEM_DOOR"


## Los bloques de forma no se dibujan como muro: cierran el paso y oscurecen.
func _add_blocker(rect: Rect2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = PhysicsLayers.WALLS
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	collider.position = rect.get_center()
	body.add_child(collider)
	add_child(body)


func _build_corridors() -> void:
	for corridor: Dictionary in _definition().corridors():
		var area: Area2D = Area2D.new()
		area.collision_layer = 0
		area.collision_mask = PhysicsLayers.PLAYER
		area.monitoring = true
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = (corridor["rect"] as Rect2).size
		var collider: CollisionShape2D = CollisionShape2D.new()
		collider.shape = shape
		collider.position = (corridor["rect"] as Rect2).get_center()
		area.add_child(collider)
		area.body_entered.connect(_on_corridor_entered.bind(str(corridor["to"])))
		add_child(area)
		_corridor_areas.append(area)
		_build_corridor_walls(corridor)
		_build_corridor_facades(corridor)
		_build_corridor_backdrop(corridor)
		_build_zone_sign(corridor)


## Muros del pasillo físico: cierran el paso (blockers de NavGrid) y se dibujan
## como muro real (oclusión y y-sort), a diferencia de los shape_blocks.
## Es la forma legacy (ADR 0034); la forma normal desde P-53 son las fachadas.
func _build_corridor_walls(corridor: Dictionary) -> void:
	for wall_rect: Rect2 in corridor.get("walls", []):
		_add_wall(wall_rect, CORRIDOR_WALL_HEIGHT, Wall.Kind.SOLID)


## Delimitación por edificios (P-53): cada rect se monta como una fachada de
## corredor del alto de los muros. Igual que ellos, colisiona y entra en
## `_all_blockers()`, así que `NavGrid` la respeta; a diferencia de la fachada de
## un edificio transitable, nunca se atenúa: tiene que ocultar lo que hay más allá
## del pasillo. Las texturas son provisionales (ver `CORRIDOR_FACADE_ART`).
func _build_corridor_facades(corridor: Dictionary) -> void:
	for facade_rect: Rect2 in corridor.get("facades", []):
		var facade: CorridorFacade = CorridorFacade.new()
		facade.setup(facade_rect, CORRIDOR_WALL_HEIGHT, _corridor_facade_texture())
		actors.add_child(facade)
		corridor_facades.append(facade)


## Catálogo de fachadas que toca a esta zona: el propio si tiene identidad visual
## (P-56) y, si no, el fallback genérico (solo `despliegue_cero`).
func _corridor_facade_art() -> Array:
	var zone_id: String = ""
	if definition != null:
		zone_id = definition.id
	if CORRIDOR_FACADE_ART_BY_ZONE.has(zone_id):
		var value: Array = CORRIDOR_FACADE_ART_BY_ZONE[zone_id]
		return value
	return CORRIDOR_FACADE_ART_DEFAULT


## Textura de la fachada de corredor: se alternan los modelos del catálogo para
## que dos edificios seguidos no salgan iguales. Devuelve null si falta el SVG, y
## la fachada se dibuja igualmente (el error queda visible en el registro).
func _corridor_facade_texture() -> Texture2D:
	var art: Array = _corridor_facade_art()
	if art.is_empty():
		push_error("ZoneBase: catálogo de fachadas vacío para %s" % (definition.id if definition != null else "?"))
		return null
	var index: int = corridor_facades.size() % art.size()
	var path: String = art[index]
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		push_error("ZoneBase: no se encontro la fachada de corredor %s" % path)
	return texture


## Cierre visual de la boca en las salidas que la proyección no oculta.
##
## En esta proyección el frente de un muro se dibuja hacia el norte de su base
## (`entities/world/wall.gd`), así que los muros laterales del pasillo no tapan
## lo que queda al sur ni al este: por esas dos bocas se veía el pasillo cortado
## en el borde del mapa, sin nada que cerrara la vista.
##
## El fondo es un muro real (entra en `walls` para la oclusión y en `actors` para
## el y-sort) pero de tipo `BACKDROP`: no colisiona, porque el hueco del pasillo
## tiene que seguir abierto y la transición ya la dispara el Area2D del corredor.
## Su frente mide la dimensión Y del rect del corredor y arranca en el borde del
## mapa, así que queda justo sobre ese rect en pantalla y cierra la vista.
##
## No entra en `_all_blockers()` a propósito: el rect del corredor tiene que
## seguir siendo caminable en NavGrid (`test_corridor_walls_keep_gap_walkable`).
##
## Es opt-in: solo lo llevan los corredores que declaran algún delimitador
## (`walls` legacy o `facades`), así que las zonas sin pasillos físicos no cambian.
func _build_corridor_backdrop(corridor: Dictionary) -> void:
	var edge: String = str(corridor.get("edge", ""))
	if edge != "south" and edge != "east":
		return
	if (corridor.get("walls", []) as Array).is_empty() \
			and (corridor.get("facades", []) as Array).is_empty():
		return
	var rect: Rect2 = corridor["rect"] as Rect2
	var backdrop: Wall = _add_wall(
		_backdrop_footprint(rect, edge), rect.size.y, Wall.Kind.BACKDROP
	)
	# Su frente no cubre a nadie: atenuarlo descubriría justo el corte que tapa.
	backdrop.always_opaque = true


## Huella del fondo. La salida sur gasta una lengüeta corta porque el tejado del
## muro se dibuja hacia el norte, sobre el pasillo, y con la huella entera taparía
## los pies de quien aparece en la boca (el punto de entrada está 48 u dentro). En
## la salida este el tejado cae fuera del pasillo y puede ser el rect completo.
func _backdrop_footprint(rect: Rect2, edge: String) -> Rect2:
	if edge == "south":
		var lip: float = minf(BACKDROP_LIP, rect.size.y)
		return Rect2(rect.position.x, rect.end.y - lip, rect.size.x, lip)
	return rect


## Boca del pasillo: cartel SVG del director y, delante, el nombre de la zona
## destino. Sustituye al panel de texto viejo («Bienvenido a… / Seguir el camino»),
## que se retira (P-55). Toda boca lleva cartel, también las que no declaran `sign`
## (despliegue_cero): se elige por el destino con el fallback del ADR 0034.
func _build_zone_sign(corridor: Dictionary) -> void:
	var sign_id: String = _corridor_sign_id(corridor)
	_add_corridor_sign_sprite(sign_id, corridor)
	_add_corridor_sign_name(corridor)


## Señal de la boca: la que declara el corredor o, si falta, la que toca por el
## destino (`hash(to_zone) % 10 + 1`), para que ninguna boca quede sin cartel.
func _corridor_sign_id(corridor: Dictionary) -> String:
	var declared: String = str(corridor.get("sign", ""))
	if not declared.is_empty():
		return declared
	var index: int = posmod(hash(str(corridor["to"])), SIGN_COUNT) + 1
	return SIGN_PREFIX + "%02d" % index


func _add_corridor_sign_sprite(sign_id: String, corridor: Dictionary) -> void:
	var path: String = "res://art/shared/fuentes/%s.svg" % sign_id
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		push_warning("ZoneBase: no se encontro la senal %s en %s" % [sign_id, path])
		return
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	var target_width: float = 200.0
	sprite.scale = Vector2(target_width / texture.get_width(), target_width / texture.get_width())
	sprite.position = corridor_sign_position(corridor)
	# Por encima de los muros del pasillo y de su fondo: si no, en las salidas
	# norte y este queda tapada y la boca pierde su identidad.
	sprite.z_index = SIGN_SPRITE_Z
	actors.add_child(sprite)


## Nombre de la zona destino superpuesto al cartel de la señal: el SVG queda
## detrás y el texto delante (`z_index` mayor). Hijo de `actors` para el y-sort.
func _add_corridor_sign_name(corridor: Dictionary) -> void:
	var to_zone: String = str(corridor["to"])
	var label: Label = Label.new()
	var destination: String = _destination_name(to_zone)
	var distance: int = int(corridor.get("distance", 0))
	if distance > 0:
		label.text = "%s  →  %d m" % [destination, distance]
	else:
		label.text = destination
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override(&"font", UiStyle.FONT_LOUD)
	label.add_theme_font_size_override(&"font_size", SIGN_NAME_SIZE)
	label.add_theme_color_override(&"font_color", Palette.HUESO)
	label.add_theme_color_override(&"font_outline_color", Palette.INK)
	label.add_theme_constant_override(&"outline_size", SIGN_NAME_OUTLINE)
	label.add_theme_stylebox_override(&"normal", _sign_name_box())
	label.size = label.get_combined_minimum_size()
	label.position = corridor_sign_position(corridor) + Vector2(
		0.0, SIGN_NAME_DROP
	) - label.size * 0.5
	label.z_index = SIGN_NAME_Z
	label.add_to_group(Overlay3D.FLOATING)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actors.add_child(label)
	_zone_signs[to_zone] = label


## Fondo del nombre: tinta semitransparente (el cartel se sigue viendo detrás) con
## el contorno de tinta del arte.
func _sign_name_box() -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(Palette.INK.r, Palette.INK.g, Palette.INK.b, SIGN_NAME_BG_ALPHA)
	box.border_color = Color(Palette.INK.r, Palette.INK.g, Palette.INK.b, 0.85)
	box.set_border_width_all(3)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(6.0)
	box.content_margin_left = 12.0
	box.content_margin_right = 12.0
	box.content_margin_top = 2.0
	box.content_margin_bottom = 2.0
	return box


## Nombre de la zona destino: el del registro de zonas si la monta el gestor y, si
## no hay definición, el propio identificador.
func _destination_name(to_zone: String) -> String:
	var registry: ZoneRegistry = null
	if zone_manager != null:
		registry = zone_manager.get(&"registry") as ZoneRegistry
	if registry == null:
		return to_zone
	var zone: ZoneDefinition = registry.zone(to_zone)
	return zone.display_name if zone != null else to_zone


## Posición de la señal de la boca: `SIGN_LIFT` unidades hacia dentro de la sala.
## En las salidas norte el corredor está en el borde superior del mapa, así que el
## desplazamiento va hacia el sur; con el desplazamiento hacia el norte la señal
## caía fuera del límite de la cámara y no se veía nunca.
func corridor_sign_position(corridor: Dictionary) -> Vector2:
	var rect: Rect2 = corridor["rect"] as Rect2
	var offset: float = -SIGN_LIFT
	if str(corridor.get("edge", "")) == "north":
		offset = SIGN_LIFT
	return rect.get_center() + Vector2(0.0, offset)


func _on_corridor_entered(body: Node2D, to_zone: String) -> void:
	if body != player:
		return
	transition_requested.emit(to_zone)


func _build_fast_travel() -> void:
	for index: int in range(save_points.size()):
		var point: SavePoint = save_points[index]
		var item: Interactable = Interactable.new()
		item.setup(FAST_TRAVEL_ITEM + str(index), Interactable.Kind.TERMINAL, point.position + Vector2(36.0, 0.0))
		item.custom_label = tr(FAST_TRAVEL_LABEL)
		item.reusable = true
		item.activated.connect(_on_fast_travel)
		actors.add_child(item)


func _on_fast_travel(_item: Interactable) -> void:
	if zone_manager == null or not zone_manager.has_method("travel_destinations"):
		return
	var destinations: Array = zone_manager.travel_destinations()
	if destinations.is_empty():
		show_notice(tr("UI_FAST_TRAVEL_EMPTY"))
		return
	var screen: MessageScreen = MessageScreen.new()
	var entries: Array = []
	for entry: Dictionary in destinations:
		entries.append([str(entry["name"]), _travel_to.bind(str(entry["id"]), screen)])
	entries.append([tr("UI_FAST_TRAVEL_BACK"), _close_travel.bind(screen)])
	screen.setup(FAST_TRAVEL_LABEL, entries)
	pause.begin_modal()
	add_child(screen)


func _travel_to(zone_id: String, screen: MessageScreen) -> void:
	_close_travel(screen)
	if zone_manager != null and not zone_manager.fast_travel(zone_id):
		show_notice(tr("UI_FAST_TRAVEL_BLOCKED"))


func _close_travel(screen: MessageScreen) -> void:
	screen.queue_free()
	pause.end_modal()


func _build_enemies() -> void:
	for actor: Dictionary in _definition().list_optional("actors"):
		_spawn_actor(actor)


## Pone en escena a un personaje guionado de la zona (pasivo, con ruta fija).
func _spawn_actor(actor: Dictionary) -> void:
	var zone_def: ZoneDefinition = _definition()
	var id: String = str(actor.get("id", ""))
	var route_key: String = str(actor.get("route", ""))
	if id.is_empty() or route_key.is_empty():
		push_error("%s: actor sin id o sin ruta: %s" % [zone_def.path, actor])
		return
	var species: String = str(actor.get("species", ""))
	var weapon_id: String = str(actor.get("weapon", ""))
	if not zone_def.has(route_key):
		push_error("%s: el actor «%s» no tiene la ruta «%s»" % [zone_def.path, id, route_key])
		return
	var route: Array[Vector2] = zone_def.points(route_key)
	if route.is_empty():
		push_error("%s: la ruta «%s» del actor «%s» está vacía" % [
			zone_def.path, route_key, id
		])
		return
	var look: Dictionary = _look_of(actor)
	if look.is_empty():
		return
	var guard_node: Guard = _add_zone_guard(id, route, look, weapon_id)
	guard_node.visual.individual_scale = NpcState.stable_adult_scale(id)
	guard_node.set_passive(not actor.get("hostile", false))
	_add_convertible(id, guard_node, str(_zone_materials.get(guard_node, "")))
	var progenitor: String = str(actor.get("progenitor", ""))
	if not progenitor.is_empty():
		guard_node.visual.individual_scale = ProgenitorCatalog.VISUAL_SCALE
		_attach_progenitor(guard_node, progenitor)
	elif not species.is_empty() and not _talks_in_case(id):
		_attach_actor_talk(guard_node, id, species)
	# La caída la conecta el Sandbox en _connect_enemies, con el id del JSON.
	if not species.is_empty():
		guard_node.attacked.connect(_on_zone_citizen_attacked.bind(guard_node, species))


func guard_by_id(id: String) -> Guard:
	for enemy: Guard in guards():
		if id_of_guard(enemy) == id:
			return enemy
	return null


## Vigilantes guionados que atacan a quien ven (`hostile` en el JSON).
func hostile_actors() -> Array[Guard]:
	var result: Array[Guard] = []
	for actor: Dictionary in _definition().list_optional("actors"):
		var enemy: Guard = guard_by_id(str(actor["id"])) if actor.get("hostile", false) else null
		if enemy != null:
			result.append(enemy)
	return result


## Personajes con nombre que no vigilan: pasean cerca de su sitio (ADR 0091).
func strolling_actors() -> Dictionary:
	var result: Dictionary = {}
	for actor: Dictionary in _definition().list_optional("actors"):
		var walker: Guard = null if actor.get("hostile", false) else guard_by_id(str(actor["id"]))
		if walker != null:
			result[str(actor["id"])] = [walker, _definition().points(str(actor["route"]))]
	return result


## Quien tiene conversación en el caso no usa la conversación genérica.
func _talks_in_case(actor_id: String) -> bool:
	return case_data().get("npcs", []).any(
		func(npc: Dictionary) -> bool: return npc["id"] == actor_id and npc.get("actor", false)
	)


## Da al guardia de un progenitor un bocadillo y un objeto de conversación.
## No se usa `LiveWorld._show_citizen`: ese crearía un ciudadano duplicado.
func _attach_progenitor(guard: Guard, progenitor: String) -> void:
	if not ProgenitorDialogues.has(progenitor):
		push_error("%s: el progenitor %s no tiene diálogo" % [
			_definition().path, progenitor
		])
		return
	var bubble: SpeechBubble = SpeechBubble.new()
	bubble.position = Vector2(0.0, -120.0)
	bubble.visible = false
	guard.add_child(bubble)
	var item: Interactable = Interactable.new()
	item.setup(PROGENITOR_ITEM_PREFIX + progenitor, Interactable.Kind.NPC, Vector2.ZERO)
	item.custom_label = str(ProgenitorCatalog.entry(progenitor).get("name", progenitor))
	item.body_hidden = true
	item.reusable = true
	item.activated.connect(_on_progenitor_activated.bind(progenitor, guard, bubble))
	guard.add_child(item)
	_register_progenitor_actor(progenitor, guard, bubble)


## Hace interactuable a un actor guionado de zona para que pueda conversar.
func _attach_actor_talk(guard: Guard, actor_id: String, species: String) -> void:
	var bubble: SpeechBubble = SpeechBubble.new()
	bubble.position = Vector2(0.0, -120.0)
	bubble.visible = false
	guard.add_child(bubble)
	var item: Interactable = Interactable.new()
	item.setup(actor_id, Interactable.Kind.NPC, Vector2.ZERO)
	item.custom_label = _actor_display_name(actor_id, species)
	item.body_hidden = true
	item.reusable = true
	item.activated.connect(_on_actor_activated.bind(actor_id, species, guard, bubble))
	guard.add_child(item)


func _actor_display_name(actor_id: String, species: String) -> String:
	var base: String = species.replace("_", " ").capitalize()
	if SpeciesCatalog.has(species):
		base = SpeciesCatalog.plural(species)
	return "%s · %s" % [actor_id.replace("_", " ").capitalize(), base]


func _on_actor_activated(
	_item: Interactable, actor_id: String, species: String, guard: Guard, bubble: SpeechBubble
) -> void:
	if live_world == null or not is_instance_valid(guard) or guard.is_down():
		return
	var state: NpcState = NpcState.new()
	state.id = actor_id
	state.species = species
	state.name = _actor_display_name(actor_id, species)
	state.role = "vecino"
	state.pos = guard.global_position
	state.alive = true
	live_world.dialogue.open_external(state, guard, bubble)


func _register_progenitor_actor(
	progenitor: String, actor: Node2D, bubble: SpeechBubble
) -> void:
	_zone_progenitors[progenitor] = actor
	_progenitor_bubbles[progenitor] = bubble


func _on_progenitor_activated(
	item: Interactable, progenitor: String, actor: Node2D, bubble: SpeechBubble
) -> void:
	if live_world == null or not is_instance_valid(actor):
		return
	if _is_progenitor_dead(progenitor, actor):
		return
	player.gesture_for(item.kind, item.item_id)
	live_world.dialogue.open_progenitor(progenitor, actor, bubble)


func _is_progenitor_dead(progenitor: String, actor: Node2D) -> bool:
	if investigation.flags.get(PROGENITOR_ITEM_PREFIX + progenitor + "_muerto", false):
		return true
	return actor is Guard and (actor as Guard).is_down()


## Muerte de un progenitor que no es un guardia (El Contestador). Mantiene el
## cuerpo visible e inerte: la versión desaparece, la presencia no (ADR 0043).
func kill_progenitor(progenitor: String) -> void:
	_on_progenitor_fell(progenitor)


## Consecuencia de lore: si cae un progenitor, su versión muere con él, pero el
## cuerpo se queda en la zona. La bandera evita que vuelva a hablar o pelear.
func _on_progenitor_fell(progenitor: String) -> void:
	var flag: String = PROGENITOR_ITEM_PREFIX + progenitor + "_muerto"
	if investigation.flags.get(flag, false):
		return
	investigation.flags[flag] = true
	var actor: Node2D = _zone_progenitors.get(progenitor) as Node2D
	_disable_progenitor_interaction(actor)
	var line: String = ProgenitorDialogues.death_line(progenitor)
	if not line.is_empty():
		ai.say_custom(line)


func _disable_progenitor_interaction(actor: Node2D) -> void:
	if not is_instance_valid(actor):
		return
	if actor is Interactable:
		(actor as Interactable).mark_used()
	for child: Node in actor.get_children():
		if child is Interactable:
			(child as Interactable).mark_used()


## Aspecto de un actor: especie o progenitor, igual que en la zona de despliegue cero.
## Devuelve un diccionario vacío si el actor no se puede identificar.
func _look_of(actor: Dictionary) -> Dictionary:
	if actor.has("species"):
		return _species_look(str(actor["species"]))
	var progenitor: String = str(actor.get("progenitor", ""))
	if not ProgenitorCatalog.has(progenitor):
		push_error("%s: actor sin especie ni progenitor conocido: %s" % [
			_definition().path, actor
		])
		return {}
	var entry: Dictionary = ProgenitorCatalog.entry(progenitor)
	return {
		"species": "", "color": Color(str(entry["color"])), "art": entry["art"],
		"material": entry["material"], "deaths": entry["deaths"],
	}


func _build_investigation() -> void:
	ai = AiChatter.new()
	ai.level = self
	add_child(ai)
	investigation = InvestigationDirector.new()
	investigation.level = self
	investigation.layout = layout
	investigation.enabled = not case_data().is_empty()
	if investigation.enabled:
		investigation.case_path = case_path()
		investigation.actor_lookup = guard_by_id
	add_child(investigation)
	if investigation.enabled:
		zone_challenges = ZoneChallenges.new()
		zone_challenges.level = self
		zone_challenges.case_data = case_data()
		add_child(zone_challenges)
		zone_challenges.build()
		investigation.flags_changed.connect(zone_challenges.apply_flags)
	live_world = LiveWorld.new()
	live_world.level = self
	add_child(live_world)
	_build_voice()
	whispers = NeighbourWhispers.new()
	whispers.level = self
	add_child(whispers)
	_build_battles()
	_build_hazards()
	_build_climate()
	_build_changes()


## Los comentarios sueltos del protagonista, en todas las zonas.
func _build_voice() -> void:
	protagonist = ProtagonistVoice.new()
	protagonist.level = self
	add_child(protagonist)


## Lluvia ácida de la zona; null si aquí no llueve.
func acid_rain() -> AcidRain:
	return zone_hazards.rain if zone_hazards != null else null


func active_mines() -> Array:
	return zone_hazards.mines.values() if zone_hazards != null else []


func guards_of(species: String) -> Array[Guard]:
	return guards().filter(func(enemy: Guard) -> bool: return enemy.detector.faction == species)


func is_enemy_id(id: String) -> bool:
	return _zone_enemy_ids.values().has(id) or id == ID_DRONE or id == ID_CAMERA


## Necesitan el caso: sus marcas recuerdan lo que ya ha saltado.
func _build_hazards() -> void:
	var spec: Dictionary = _definition().data.get("hazards", {})
	if spec.is_empty() or not investigation.enabled:
		return
	zone_hazards = ZoneHazards.new()
	zone_hazards.level = self
	zone_hazards.spec = spec
	add_child(zone_hazards)
	zone_hazards.build()


## Va después de los peligros: sus toldos también protegen.
func _build_climate() -> void:
	if not _definition().data.has("climate"):
		return
	zone_climate = ZoneClimate.new()
	zone_climate.level = self
	zone_climate.spec = _definition().data["climate"]
	add_child(zone_climate)
	zone_climate.build()


func _build_changes() -> void:
	zone_changes = ZoneChanges.new()
	zone_changes.level = self
	zone_changes.spec = _definition().data.get("changes", [])
	add_child(zone_changes)


## Quita un peligro para siempre. La primera ciudad monta los suyos y tiene su versión.
func retire_hazard(part: String) -> void:
	zone_hazards.retire(part)


## Un paso a otra zona deja de poder cruzarse. Su nombre pasa a leerse en `edge`.
func close_passage(to_zone: String, area: Rect2, edge: Vector2) -> void:
	_add_blocker(area)
	nav.block_rect(area, Player.RADIUS)
	var label: Label = _zone_signs[to_zone]
	label.text += " (%s)" % tr("ZONE_PASSAGE_CUT")
	label.size = label.get_combined_minimum_size()
	label.position = edge - label.size * 0.5


func add_hazard_convertible(id: String, node: Node2D, material_id: String) -> void:
	_add_convertible(id, node, material_id)


## Interiores a cubierto de la lluvia: la sala del caso.
func indoor_rects() -> Array[Rect2]:
	return zone_challenges.indoor_rects() if zone_challenges != null else [] as Array[Rect2]


## Los peligros conectan sus propias alarmas, que solo atienden los vigilantes.
func alarm_listeners() -> Array[Guard]:
	return super() if zone_hazards == null else [] as Array[Guard]


## Habitantes en pie de una raza, del más cercano al más lejano.
func citizens_near(species: String, at: Vector2, radius: float) -> Array[Guard]:
	var result: Array[Guard] = []
	for id: String in live_world.citizens:
		var citizen: Guard = live_world.citizens[id]
		var npc: NpcState = live_world.sim.npcs.get(id) as NpcState
		if npc == null or npc.species != species or not is_instance_valid(citizen) or citizen.is_down():
			continue
		if battles != null and battles.is_fighter(id):
			continue
		if citizen.global_position.distance_to(at) <= radius:
			result.append(citizen)
	result.sort_custom(func(a: Guard, b: Guard) -> bool:
		return a.global_position.distance_squared_to(at) < b.global_position.distance_squared_to(at))
	return result


## Solo hay batallas donde conviven dos razas rivales.
func _build_battles() -> void:
	if BattleDirector.rival_pair(zone_definition().active_species()).is_empty():
		return
	battles = BattleDirector.new()
	battles.level = self
	add_child(battles)


## Una zona sin razas rivales también puede acabar en batalla si vienen de fuera.
func ensure_battles() -> BattleDirector:
	if battles == null:
		battles = BattleDirector.new()
		battles.level = self
		add_child(battles)
		conversion.converted.connect(battles.on_converted)
	return battles


## Deja sitio a una raza que llega de otra zona, sin que nadie más se mude todavía.
func host_guest_race(race: String) -> void:
	if zone_definition().active_species().has(race):
		return
	var limits: Dictionary = {race: {"start": 0, "target": 0, "max": 0}}
	adopt_population(zone_definition().with_population(limits))


## La zona pasa a tener otra población.
func adopt_population(zone: ZoneDefinition) -> void:
	set_definition(zone)
	live_world.adopt_population(zone_definition())
	if battles != null and battles.phase == BattleDirector.Phase.NONE:
		battles.refresh_locals()


func nearest_exit(from: Vector2) -> Vector2:
	var best: Vector2 = start_point()
	for corridor: Dictionary in _definition().corridors():
		var at: Vector2 = _definition().entry_point_of(corridor)
		if best == start_point() or at.distance_to(from) < best.distance_to(from):
			best = at
	return best


## Ruta del caso de la zona; vacía si la zona no tiene caso propio.
func case_path() -> String:
	return str(_definition().data.get("case", ""))


func case_data() -> Dictionary:
	if _case_data.is_empty() and not case_path().is_empty():
		_case_data = DataFile.load_dictionary(case_path())
		ZoneVariation.apply_to_case(_case_data, layout)
	return _case_data


func add_case_door(rect: Rect2, height: float) -> Wall:
	return _add_wall(rect, height, Wall.Kind.DOOR)


## El bando que peor te ve; Conspi-Ranoia acierta solo a veces.
func least_friendly_species() -> String:
	var sides: Array[String] = zone_definition().active_species()
	var standing: Dictionary = live_world.sim.player_standing
	var worst: String = sides[0]
	for side: String in sides:
		if float(standing.get(side, 0.0)) < float(standing.get(worst, 0.0)):
			worst = side
	if rng.randf() < CONSPI_MISTAKE:
		worst = sides[rng.randi_range(0, sides.size() - 1)]
	return SpeciesCatalog.plural(worst)


func closed_doors() -> Array[Rect2]:
	return super() if zone_challenges == null else zone_challenges.closed_doors()


## Forzar a distancia abre la puerta del caso más cercana, igual que su llave.
func open_door() -> void:
	if zone_challenges == null:
		super()
	else:
		zone_challenges.open_nearest_door(player.global_position)


func open_case_door(case_door: Wall, rect: Rect2) -> void:
	case_door.set_open(true)
	nav.clear_rect(rect, Player.RADIUS, _all_blockers())


func _register_convertibles() -> void:
	for entry: Dictionary in _definition().list("convertibles"):
		var id: String = str(entry["id"])
		if items.has(id):
			_add_convertible(id, items[id], str(entry["material"]))
	_build_props()


func _build_items() -> void:
	for entry: Dictionary in _definition().list("items"):
		var id: String = str(entry["id"])
		var at: Vector2 = _definition().point(str(entry["at"]))
		match str(entry["type"]):
			"named":
				_add_named(
					id,
					at,
					str(entry.get("label", id)),
					bool(entry.get("reusable", true)),
					str(entry.get("art", ""))
				)
			"crate":
				_add_item(id, Interactable.Kind.CRATE, at)
			"leg":
				_add_item(id, Interactable.Kind.PICKUP_LEG, at)
			"arm":
				_add_item(id, Interactable.Kind.PICKUP_ARM, at)
			_:
				push_error("%s: tipo de objeto desconocido en «%s»" % [_definition().path, id])


func _add_named(
	id: String, at: Vector2, label: String, reusable: bool, art: String = ""
) -> void:
	_add_item(id, Interactable.Kind.TERMINAL, at)
	var item: Interactable = items[id]
	item.custom_label = label
	item.reusable = reusable
	if not art.is_empty():
		item.art = load(art) as Texture2D


func _build_props() -> void:
	for entry: Dictionary in _definition().list("props"):
		var spots: Array[Vector2] = _definition().points(str(entry["at"]))
		var size: Vector2 = Vector2(float(entry["size"][0]), float(entry["size"][1]))
		for index: int in range(spots.size()):
			var prop: WorldProp = WorldProp.new()
			prop.setup(str(entry["prop"]), spots[index], size)
			actors.add_child(prop)
			_add_convertible("%s_%d" % [str(entry["id_prefix"]), index], prop, str(entry["material"]))


## Pone en escena a un habitante del mundo vivo.
func add_citizen(id: String, species: String, at: Vector2, _home: Rect2) -> Guard:
	var guard_node: Guard = _add_zone_guard(id, [at] as Array[Vector2], _species_look(species))
	guard_node.set_passive(true)
	_add_convertible(id, guard_node, str(_zone_materials.get(guard_node, "")))
	fight.track(guard_node)
	# Los ciudadanos se crean después de que el Sandbox conectara a sus enemigos,
	# así que aquí se les conecta su caída y su cadáver. El id es el del mundo vivo:
	# el guardado los reconoce y no vuelven a aparecer.
	guard_node.fell.connect(_on_enemy_fell)
	guard_node.corpse_expired.connect(_on_corpse_expired)
	guard_node.attacked.connect(_on_zone_citizen_attacked.bind(guard_node, species))
	return guard_node


func _build_boss() -> void:
	var boss: Dictionary = ZoneBoss.load_all().get(_definition().id, {})
	if boss.is_empty():
		return
	zone_boss = ZoneBoss.new()
	zone_boss.level = self
	zone_boss.data = boss
	ground.add_child(zone_boss)
	zone_boss.build()


## Un jefe (ADR 0071): no se convierte ni se anota entre los caídos, de eso se ocupa su caso.
func add_boss(id: String, species: String, at: Vector2, art: String) -> Guard:
	var look: Dictionary = _species_look(species)
	look["art"] = art
	var enemy: Guard = _add_zone_guard(id, [at] as Array[Vector2], look)
	entities[id] = enemy
	fight.track(enemy)
	enemy.corpse_expired.connect(func(_who: Guard) -> void: remove_entity(id))
	return enemy


## Tu doble (ADR 0070). No se anota entre los caídos: siempre puede volver.
func add_double(id: String, enemy: Guard, at: Vector2) -> void:
	enemy.target = player
	enemy.nav = nav
	enemy.rng = rng
	enemy.setup([at] as Array[Vector2], ground)
	actors.add_child(enemy)
	_zone_enemy_ids[enemy] = id
	entities[id] = enemy
	fight.track(enemy)
	enemy.corpse_expired.connect(func(_who: Guard) -> void: remove_entity(id))


func guards() -> Array[Guard]:
	var result: Array[Guard] = []
	for enemy: Variant in _zone_enemy_ids:
		if is_instance_valid(enemy):
			result.append(enemy as Guard)
	return result


func id_of_guard(enemy: Guard) -> String:
	return str(_zone_enemy_ids.get(enemy, ""))


## El Sandbox usa _id_of para guardar caídos y retirar cadáveres; aquí la identidad
## es la del JSON (ciudadanos y actores), no el «guard/shooter» del nivel de prueba.
func _id_of(enemy: Guard) -> String:
	return id_of_guard(enemy)


func attack_citizen(enemy: Guard) -> void:
	selection.select_exactly(enemy)
	combat.engage(enemy)


func attack_dialogue_speaker(speaker: String) -> void:
	for enemy: Guard in guards():
		if not is_instance_valid(enemy) or enemy.is_down():
			continue
		if id_of_guard(enemy) == speaker:
			attack_citizen(enemy)
			return
	if live_world != null and live_world.citizens.has(speaker):
		var citizen: Guard = live_world.citizens[speaker]
		if is_instance_valid(citizen) and not citizen.is_down():
			attack_citizen(citizen)


func on_item_activated(item: Interactable) -> void:
	if live_world != null and live_world.handles_item(item):
		return
	if item.kind == Interactable.Kind.PICKUP_RARE:
		rare_pieces.collect(item)
		return
	# Los objetos con nombre de zonas genéricas no abren la puerta del sandbox.
	if item.kind == Interactable.Kind.TERMINAL and item.item_id != Sandbox.ID_TERMINAL:
		player.gesture_for(item.kind, item.item_id)
		if not item.custom_label.is_empty():
			show_notice(item.custom_label)
		return
	var id: String = item.item_id
	if zone_challenges != null and investigation.npc_nodes.has(id) and not investigation.visitors.has(id):
		discover_challenge()
	if item.kind == Interactable.Kind.CRATE:
		protagonist.comment("crate", ProtagonistVoice.LONG_COOLDOWN)
	super(item)


## Las zonas con caso enseñan el chat de las IAs, con sus retos conocidos (P-32).
func _build_interface() -> void:
	super()
	screen_filter = ScreenFilter.new()
	add_child(screen_filter)
	pause.paused_changed.connect(screen_filter.set_shown)
	if not zone_definition().active_species().is_empty():
		ai.treason_hint = least_friendly_species
	if battles != null:
		conversion.converted.connect(battles.on_converted)
	if zone_hazards != null:
		zone_hazards.build_interface()
	if zone_climate != null:
		zone_climate.build_interface()
	_build_dares()
	_build_odd_pieces()
	if zone_challenges == null:
		return
	var irc: IrcChat = IrcChat.new()
	irc.team = ai.team
	hud.add_child(irc)
	hud.add_child(ControlsWindow.new())
	for child: Node in player.get_children():
		if child is CameraZoom:
			(child as CameraZoom).screen_shift = IrcChat.AREA.end.x * 0.5
	ai.chat = irc
	ai.route_hint = zone_challenges.next_route
	var refresh: Callable = func() -> void: irc.set_topic(chat_topic())
	refresh.call()
	investigation.known_changed.connect(refresh)
	investigation.flags_changed.connect(refresh)


## Los retos que proponen las IAs sobre la marcha (ADR 0068).
func _build_dares() -> void:
	dares = AiDares.new()
	dares.level = self
	add_child(dares)
	var card: DareCard = DareCard.new()
	card.dares = dares
	hud.add_child(card)


## Piezas raras y piezas con opinión (ADR 0069). Antes de aplicar lo guardado en la zona.
func _build_odd_pieces() -> void:
	opinions = PieceOpinions.new()
	opinions.level = self
	add_child(opinions)
	rare_pieces = RarePieces.new()
	rare_pieces.level = self
	add_child(rare_pieces)
	combos = PieceCombos.new()
	combos.level = self
	add_child(combos)
	rare_pieces.build()


func add_rare_item(id: String, at: Vector2, slots: Array[ModularBody.Slot]) -> void:
	var item: Interactable = Interactable.new()
	item.rare_slots = slots
	item.art_entry = [id, RARE_ART_SIZE.x, RARE_ART_SIZE.y]
	item.setup(id, Interactable.Kind.PICKUP_RARE, at)
	item.activated.connect(on_item_activated)
	actors.add_child(item)
	items[id] = item


## Premio de una batalla de misión (P-65): una pieza del material de la raza que gana.
## Devuelve null si no queda sitio para ninguna.
func reward_battle_piece(species: String) -> BodyPiece:
	for slot: int in ModularBody.Slot.values():
		if not player.body.has_room(slot as ModularBody.Slot):
			continue
		var objectives: Array = catalog.objectives.keys()
		var piece: BodyPiece = PieceForge.forge(
			catalog, SpeciesCatalog.material(species),
			str(objectives[rng.randi_range(0, objectives.size() - 1)]),
			ModularBody.kind_of(slot as ModularBody.Slot), BATTLE_PRIZE_SCORE, rng
		)
		piece.origin = species
		opinions.maybe_give(piece, species)
		player.body.receive(slot as ModularBody.Slot, piece)
		return piece
	return null


func reward_piece() -> void:
	_add_pickup([ModularBody.Slot.ARM_MAIN_LEFT, ModularBody.Slot.ARM_MAIN_RIGHT])


func _add_zone_guard(
	id: String, route: Array[Vector2], look: Dictionary, weapon_id: String = ""
) -> Guard:
	var enemy: Guard = Guard.new()
	enemy.target = player
	enemy.nav = nav
	enemy.rng = rng
	enemy.visual.body_color = look["color"]
	enemy.visual.art_views = _load_views(str(look["art"]))
	enemy.visual.rig_folder = ART_FOLDER + "rig/" + str(look["art"])
	enemy.death = DeathCatalog.pick(look["deaths"], rng)
	if not weapon_id.is_empty():
		enemy.make_ranged(self, weapon_id)
	enemy.setup(route, ground)
	var species: String = str(look.get("species", ""))
	if not species.is_empty():
		enemy.detector.faction = species
	actors.add_child(enemy)
	_zone_enemy_ids[enemy] = id
	_zone_materials[enemy] = look["material"]
	return enemy


func _species_look(species: String) -> Dictionary:
	return {
		"species": species, "color": SpeciesCatalog.color(species), "art": SpeciesCatalog.art(species),
		"material": SpeciesCatalog.material(species), "deaths": SpeciesCatalog.deaths(species),
	}


func _load_views(base: String) -> Array[Texture2D]:
	return GuardVisual.load_views(ART_FOLDER, base)


## El Sandbox anota el caído con _id_of, que aquí es el id del JSON. La zona solo
## avisa al mundo vivo, que es lo propio de cada zona.
func _on_enemy_fell(enemy: Guard) -> void:
	super(enemy)
	for progenitor: String in _zone_progenitors:
		if _zone_progenitors[progenitor] == enemy:
			_on_progenitor_fell(progenitor)
			break
	if live_world != null:
		live_world.on_citizen_gone(id_of_guard(enemy))
	if zone_challenges != null:
		zone_challenges.on_actor_gone(id_of_guard(enemy))


func _on_converted(entity_id: String) -> void:
	if zone_challenges != null:
		zone_challenges.on_actor_gone(entity_id)
	if zone_hazards != null:
		zone_hazards.on_converted(entity_id)
	# Convertir a un aturdido también lo quita de su gente: si no, volvía al recargar.
	if live_world != null:
		live_world.on_citizen_gone(entity_id)
	super(entity_id)


## Los progenitores muertos se quedan visibles e inertes (ADR 0043).
func _should_keep_corpse(enemy: Guard) -> bool:
	return not _progenitor_id_of(enemy).is_empty()


func should_keep_fallen_entity(id: String) -> bool:
	return id.begins_with(PROGENITOR_ITEM_PREFIX)


func mark_fallen_entity(id: String) -> void:
	var progenitor: String = id.trim_prefix(PROGENITOR_ITEM_PREFIX)
	if progenitor.is_empty():
		return
	if not investigation.flags.get(id + "_muerto", false):
		_on_progenitor_fell(progenitor)
	var actor: Node2D = _zone_progenitors.get(progenitor) as Node2D
	if actor is Guard:
		(actor as Guard).restore_fallen()


func _progenitor_id_of(enemy: Guard) -> String:
	for progenitor: String in _zone_progenitors:
		if _zone_progenitors[progenitor] == enemy:
			return progenitor
	return ""


func _on_zone_citizen_attacked(victim: Guard, species: String) -> void:
	if live_world != null:
		_rally(victim, species)


## Se unen a la pelea los suyos que estén más cerca, sin pasar del tope.
func _rally(victim: Guard, species: String) -> void:
	var joined: int = 0
	for other: Guard in citizens_near(species, victim.global_position, GROUP_REACT_RADIUS):
		if other == victim:
			continue
		if joined >= GROUP_REACT_MAX:
			return
		other.join_fight()
		joined += 1


## Con chat, los controles van en su ventana y no en las etiquetas de ayuda.
func _shows_help_labels() -> bool:
	return case_data().is_empty()


## Los bloques de forma cierran el paso y deben estar en la rejilla de navegación.
## Los delimitadores de los corredores (muros legacy y fachadas) también: así nadie
## cruza el edificio ni el muro que separa el pasillo de la sala.
func _all_blockers() -> Array[Rect2]:
	var result: Array[Rect2] = super()
	result.append_array(shape_blocks())
	for corridor: Dictionary in _definition().corridors():
		for wall_rect: Rect2 in corridor.get("walls", []):
			result.append(wall_rect)
		for facade_rect: Rect2 in corridor.get("facades", []):
			result.append(facade_rect)
	return result


func objective_key() -> String:
	return "ZONE_OBJECTIVE"


## Dónde se encuentran los dos bandos: a medio camino entre sus barrios.
func battle_front() -> Vector2:
	var center: Vector2 = Vector2.ZERO
	for side: String in battles.species:
		center += _definition().home_area(side).get_center() / float(battles.species.size())
	return center


## Edificios que dibuja la vista de estrategia, sin contar las fachadas de corredor.
func strategy_blocks() -> Array[Rect2]:
	var result: Array[Rect2] = shape_blocks()
	for side: String in battles.species:
		result.append(_definition().home_area(side))
	return result


## Contorno de la ciudad en la vista de estrategia.
func strategy_outline() -> Rect2:
	return floor_rect()


func chat_topic() -> String:
	if zone_challenges == null:
		return tr("ZONE_OBJECTIVE")
	var pending: Array[String] = zone_challenges.pending_names()
	if pending.is_empty():
		return tr("ZONE_OBJECTIVE")
	var last: String = pending.pop_back()
	var joined: String = last if pending.is_empty() else ", ".join(pending) + " y " + last
	return tr("ZONE_OBJECTIVE_PENDING") % joined


## P-32: descubre un reto pendiente. Las zonas sin retos no hacen nada.
func discover_challenge() -> void:
	if zone_challenges != null:
		zone_challenges.discover_next()


func _check_goal(_feet: Vector2) -> void:
	pass


## Bioma y tinte de la zona actual. Si una zona nueva no está registrada, cae
## en bosque sin teñir y el registro avisa en lugar de dejar el suelo en blanco.
func _floor_art() -> Array:
	var zone_id: String = definition.id if definition != null else ""
	if FLOOR_ART_BY_ZONE.has(zone_id):
		return FLOOR_ART_BY_ZONE[zone_id]
	if not zone_id.is_empty():
		push_warning("ZoneBase: suelo sin registrar para %s" % zone_id)
	return ["bosque", Color(1.0, 1.0, 1.0)]


func _draw() -> void:
	var art: Array = _floor_art()
	var texture: Texture2D = FLOOR_TEXTURES[str(art[0])] as Texture2D
	if texture == null:
		push_error("ZoneBase: falta la textura de suelo %s" % str(art[0]))
		return
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	MapEdge.paint(self, texture, floor_rect(), art[1])
	draw_texture_rect(texture, floor_rect(), true, art[1])
	for block: Rect2 in shape_blocks():
		draw_rect(block, COLOR_BACKGROUND)
	if zone_hazards != null:
		for awning: Rect2 in zone_hazards.awnings:
			draw_texture_rect(PropArt.texture("toldo"), awning, false)


func _begin_fresh() -> void:
	super()
	if live_world != null:
		live_world.start({})


func _apply_save(data: Dictionary) -> bool:
	var result: bool = super(data)
	if result and zone_challenges != null:
		zone_challenges.apply_saved_flags()
	if result and zone_hazards != null:
		zone_hazards.apply_saved_flags()
	if result:
		zone_changes.apply_saved()
	if result and not data["dead"] and live_world != null:
		live_world.start(data.get("world", {}))
	return result


func snapshot() -> Dictionary:
	var data: Dictionary = super()
	data["world"] = world_state()
	data["changes"] = zone_changes.applied_ids()
	return data


func _definition() -> ZoneDefinition:
	if definition == null:
		push_error("ZoneBase sin definir: falta set_definition() antes de montar la escena")
		return ZoneDefinition.load_from(DespliegueCeroLayout.PATH)
	return definition
