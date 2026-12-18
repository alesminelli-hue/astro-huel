extends Node
## Comandi per tocco, tastiera e mouse, e controller, tutti insieme.
##
## Registra le azioni di input (se mancano dalla Input Map del progetto)
## e ricorda l'ultimo tipo di comando usato, così l'interfaccia può
## mostrare i tasti giusti.

signal dispositivo_cambiato(dispositivo: String)

const TOCCO := "tocco"
const TASTIERA := "tastiera"
const CONTROLLER := "controller"

var dispositivo := TOCCO

## azione -> [tasti, pulsanti del controller, assi del controller]
const AZIONI := {
	"muovi_su": [[KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0]]],
	"muovi_giu": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0]]],
	"muovi_sinistra": [[KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0]]],
	"muovi_destra": [[KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0]]],
	"conferma": [[KEY_E, KEY_ENTER, KEY_SPACE], [JOY_BUTTON_A], []],
	"annulla": [[KEY_ESCAPE, KEY_BACKSPACE], [JOY_BUTTON_B], []],
	"menu": [[KEY_TAB, KEY_I], [JOY_BUTTON_START], []],
	"mossa_1": [[KEY_1], [], []],
	"mossa_2": [[KEY_2], [], []],
	"mossa_3": [[KEY_3], [], []],
	"mossa_4": [[KEY_4], [], []],
	"mossa_5": [[KEY_5], [], []],
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for azione in AZIONI:
		if InputMap.has_action(azione):
			continue
		InputMap.add_action(azione, 0.4)
		var d: Array = AZIONI[azione]
		for tasto in d[0]:
			var e := InputEventKey.new()
			e.physical_keycode = tasto
			InputMap.action_add_event(azione, e)
		for pulsante in d[1]:
			var e := InputEventJoypadButton.new()
			e.button_index = pulsante
			InputMap.action_add_event(azione, e)
		for asse in d[2]:
			var e := InputEventJoypadMotion.new()
			e.axis = asse[0]
			e.axis_value = asse[1]
			InputMap.action_add_event(azione, e)
	# Anche le azioni dell'interfaccia di Godot (ui_*) rispondono a WASD ed E.
	for coppia in [["ui_up", KEY_W], ["ui_down", KEY_S], ["ui_left", KEY_A], ["ui_right", KEY_D], ["ui_accept", KEY_E]]:
		var e := InputEventKey.new()
		e.physical_keycode = coppia[1]
		InputMap.action_add_event(coppia[0], e)
	if OS.has_feature("pc"):
		dispositivo = TASTIERA


func _input(event: InputEvent) -> void:
	var nuovo := dispositivo
	if event is InputEventScreenTouch:
		nuovo = TOCCO
	elif event is InputEventKey or (event is InputEventMouseButton and not DisplayServer.is_touchscreen_available()):
		nuovo = TASTIERA
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		nuovo = CONTROLLER
	if nuovo != dispositivo:
		dispositivo = nuovo
		dispositivo_cambiato.emit(dispositivo)


func con_tasti() -> bool:
	return dispositivo != TOCCO


## Direzione premuta (una sola alla volta, come nei giochi a caselle).
func direzione() -> Vector2i:
	if Input.is_action_pressed("muovi_sinistra"): return Vector2i.LEFT
	if Input.is_action_pressed("muovi_destra"): return Vector2i.RIGHT
	if Input.is_action_pressed("muovi_su"): return Vector2i.UP
	if Input.is_action_pressed("muovi_giu"): return Vector2i.DOWN
	return Vector2i.ZERO


## Il nome del tasto da mostrare accanto a un pulsante.
func etichetta(azione: String) -> String:
	if dispositivo == CONTROLLER:
		return {"conferma": "A", "annulla": "B", "menu": "Start"}.get(azione, "")
	if dispositivo == TASTIERA:
		return {"conferma": "E", "annulla": "Esc", "menu": "Tab",
			"mossa_1": "1", "mossa_2": "2", "mossa_3": "3", "mossa_4": "4", "mossa_5": "5"}.get(azione, "")
	return ""
