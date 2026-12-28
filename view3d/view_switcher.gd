class_name ViewSwitcher
extends Node
## Cambia entre la vista de siempre y la tercera persona, y recuerda la elegida (ADR 0084).

signal changed(third_person: bool)
## El jugador ha pulsado V con la vista forzada: quiere la suya.
signal taken_back

var zone: ZoneBase
## Se crea la primera vez que hace falta: quien no la use no la paga.
var view: ThirdPersonView
## Vista impuesta un momento por una situación (ADR 0086). No toca la que eligió el jugador.
var is_forced: bool = false

var _forced_third: bool = false


func _init() -> void:
	name = "CambioDeVista"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	GameSettings.ensure_loaded()
	## La zona tiene que estar montada del todo.
	refresh.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"change_view") and not event.is_echo() and zone.visible:
		get_viewport().set_input_as_handled()
		toggle()


## Impone una vista hasta que se llame a `let_go` o el jugador pulse V.
func force(third_person: bool) -> void:
	is_forced = true
	_forced_third = third_person
	refresh()


func let_go() -> void:
	is_forced = false
	OrbitCamera.shot = null
	refresh()


func toggle() -> void:
	if is_forced:
		let_go()
		taken_back.emit()
		return
	GameSettings.third_person = not GameSettings.third_person
	GameSettings.save()
	refresh()


func refresh() -> void:
	if not is_inside_tree():
		return
	show_third(_forced_third if is_forced else GameSettings.third_person)


func show_third(on: bool) -> void:
	if on and view == null:
		view = ThirdPersonView.new()
		view.setup(zone)
		add_child(view)
	if view == null or view.is_on == on:
		return
	view.set_on(on)
	changed.emit(on)
