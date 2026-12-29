class_name TestSupport
extends RefCounted
## Utilidades compartidas por las pruebas.

const SAVE_PATH: String = "user://prueba_partida.json"


static func reset_session() -> void:
	BattleDirector.auto_start = false
	AiDares.auto_offer = false
	PieceCombos.auto_hint = false
	ZoneFame.auto_trial = false
	ZoneReunion.auto_call = false
	ZoneCult.auto_found = false
	ZoneKnower.auto_show = false
	ZoneCritter.auto_birth = false
	ZonePhenomena.auto_start = false
	ViewGags.auto_play = false
	OrbitCamera.shot = null
	GameSettings.reset()
	SaveSystem.path = SAVE_PATH
	SaveSystem.delete_all()
	Sandbox.session_started = true
	Sandbox.forced_seed = 1234
