class_name Tracciato
extends Control
## Il Patto delle Stelle: il giocatore collega col dito le stelle della
## costellazione nell'ordine della figura, prima che scada il tempo.
## Funziona sia trascinando il dito sia toccando le stelle una alla volta.

signal finito(successo: bool)

const COLORE_STELLA := Color("#f6d97a")
const RAGGIO_TOCCO := 13.0
const ERRORI_MAX := 3

var astro: Astro
var forza := 1.0            # Vigore rimasto del selvatico (0..1): più alto = più difficile
var area := Rect2(140, 42, 200, 196)

var _base: Array = []       # posizioni delle stelle senza oscillazione
var _passo := 0             # indice nel tracciato della prossima stella da toccare
var _visitate := {}
var _errori := 0
var _tempo_tot := 10.0
var _tempo := 10.0
var _premuto := false
var _dito := Vector2.ZERO
var _t := 0.0
var _chiuso := false
var _lampo_errore := 0.0


func avvia(a: Astro, forza_selvatico: float) -> void:
	astro = a
	forza = clampf(forza_selvatico, 0.0, 1.0)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for st in astro.stelle():
		_base.append(area.position + Vector2(st[0], st[1]) * area.size)
	var passi := astro.tracciato().size()
	# Più l'Astro è in salute, meno tempo si ha.
	_tempo_tot = (3.0 + passi * 0.9) * (1.35 - 0.55 * forza)
	_tempo = _tempo_tot
	_visitate[astro.tracciato()[0]] = false

	var titolo := Label.new()
	titolo.text = "Patto delle Stelle: traccia %s" % astro.nome()
	titolo.position = Vector2(0, 6)
	titolo.size = Vector2(480, 14)
	titolo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(titolo)
	var aiuto := Label.new()
	aiuto.text = "Parti dalla stella che pulsa e segui la figura.\nTre stelle sbagliate e il patto fallisce."
	aiuto.position = Vector2(6, 120)
	aiuto.autowrap_mode = TextServer.AUTOWRAP_WORD
	aiuto.add_theme_font_size_override("font_size", 8)
	aiuto.modulate = Color(1, 1, 1, 0.7)
	add_child(aiuto)
	aiuto.size = Vector2(128, 80)


func _posizione(i: int) -> Vector2:
	# Le stelle tremano di più se l'Astro è forte.
	var amp := 5.0 * forza
	return _base[i] + Vector2(sin(_t * 2.3 + i * 1.7), cos(_t * 1.9 + i * 2.3)) * amp


func _process(delta: float) -> void:
	if _chiuso:
		return
	_t += delta
	_tempo -= delta
	_lampo_errore = maxf(0.0, _lampo_errore - delta)
	if _tempo <= 0.0:
		_chiudi(false)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if _chiuso:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_premuto = event.pressed
		_dito = event.position
		if event.pressed:
			_tocca(event.position)
		accept_event()
	elif event is InputEventMouseMotion and _premuto:
		_dito = event.position
		_tocca(event.position)
		accept_event()


func _tocca(p: Vector2) -> void:
	var percorso := astro.tracciato()
	var stella := -1
	for i in _base.size():
		if _posizione(i).distance_to(p) <= RAGGIO_TOCCO:
			stella = i
			break
	if stella < 0:
		return
	var attesa: int = percorso[_passo]
	if stella == attesa:
		_visitate[stella] = true
		_passo += 1
		if _passo >= percorso.size():
			_chiudi(true)
	elif _passo > 0 and stella == percorso[_passo - 1]:
		pass   # sei ancora sull'ultima stella toccata
	elif _visitate.get(stella, false):
		pass   # passare sopra una stella già collegata non è un errore
	else:
		_errori += 1
		_lampo_errore = 0.3
		_premuto = false
		if _errori >= ERRORI_MAX:
			_chiudi(false)


func _chiudi(successo: bool) -> void:
	if _chiuso:
		return
	_chiuso = true
	queue_redraw()
	await get_tree().create_timer(0.6).timeout
	finito.emit(successo)
	queue_free()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.08, 0.93))
	if _lampo_errore > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.8, 0.1, 0.1, _lampo_errore))
	draw_rect(area.grow(10), Color(1, 1, 1, 0.08), false, 1.0)

	# Barra del tempo
	var frac := clampf(_tempo / _tempo_tot, 0.0, 1.0)
	draw_rect(Rect2(140, 24, 200, 5), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(140, 24, 200 * frac, 5), COLORE_STELLA if frac > 0.3 else Color("#e0533a"))
	# Errori
	for i in ERRORI_MAX:
		var c := Color("#e0533a") if i < _errori else Color(1, 1, 1, 0.2)
		draw_circle(Vector2(360 + i * 10, 26), 3, c)

	var percorso := astro.tracciato()
	# Figura in trasparenza, come guida
	for i in range(percorso.size() - 1):
		draw_line(_posizione(percorso[i]), _posizione(percorso[i + 1]), Color(1, 1, 1, 0.07), 1.0)
	# Linee già tracciate
	for i in range(mini(_passo, percorso.size()) - 1):
		draw_line(_posizione(percorso[i]), _posizione(percorso[i + 1]), COLORE_STELLA, 2.0)
	# Linea verso il dito
	if _premuto and _passo > 0 and not _chiuso:
		draw_line(_posizione(percorso[_passo - 1]), _dito, Color(COLORE_STELLA, 0.5), 1.5)

	for i in _base.size():
		var g: float = astro.stelle()[i][2]
		var r := 2.0 + g
		var p := _posizione(i)
		var accesa: bool = _visitate.get(i, false)
		draw_circle(p, r + 2.5, Color(COLORE_STELLA, 0.15))
		draw_circle(p, r, COLORE_STELLA if accesa else Color(0.85, 0.85, 1.0, 0.8))
	if not _chiuso and _passo < percorso.size():
		var prossima: int = percorso[_passo]
		if _passo == 0:
			draw_arc(_posizione(prossima), 8 + 2 * sin(_t * 8), 0, TAU, 20, COLORE_STELLA, 1.5)
	if _chiuso:
		var completo := _passo >= percorso.size()
		var testo := "Patto stretto!" if completo else "Il patto si spezza..."
		var font := get_theme_default_font()
		draw_string(font, Vector2(0, 258), testo, HORIZONTAL_ALIGNMENT_CENTER, 480, 14, COLORE_STELLA if completo else Color("#e0533a"))
