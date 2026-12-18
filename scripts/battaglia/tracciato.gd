class_name Tracciato
extends Control
## Il Patto delle Stelle: una griglia fissa di punti (uguale per tutti) in cui
## ogni Astro ha la sua combinazione fissa, presa dalla forma della
## costellazione. Gli altri punti sono esca. Il giocatore tocca quelli
## giusti, in qualsiasi ordine, prima che scada il tempo. Le stelle rivelate indebolendo l'Astro
## sono già accese. Se la costellazione è già nota (Astro già visto),
## a lato compare la sua figura come guida.

signal finito(successo: bool)

const COLORE_STELLA := Color("#f6d97a")
const RAGGIO_TOCCO := 13.0

var astro: Astro
var forza := 1.0            # Vigore rimasto del selvatico (0..1)
var nota := false
var area := Rect2(146, 42, 188, 188)
var _colonne := 5
var _righe := 6
var _errori_max := 3

var _punti: Array = []      # posizioni di tutti i punti della griglia
var _stella_di: Dictionary = {}   # indice punto -> indice stella della costellazione
var _accesi: Dictionary = {}      # indice punto -> true (già trovato o rivelato)
var _sbagliati: Dictionary = {}   # indice punto -> true
var _da_trovare := 0
var _errori := 0
var _tempo_tot := 10.0
var _tempo := 10.0
var _t := 0.0
var _chiuso := false
var _riuscito := false
var _lampo_errore := 0.0
var _cursore := -1          # punto scelto con tastiera o controller (-1 = nessuno)
## Col controller spostare il cursore è più lento che toccare: +30% di tempo.
const BONUS_TEMPO_CONTROLLER := 1.3


func avvia(a: Astro, forza_selvatico: float, stelle_accese: int, costellazione_nota: bool) -> void:
	astro = a
	forza = clampf(forza_selvatico, 0.0, 1.0)
	nota = costellazione_nota
	size = Vector2(480, 270)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_colonne = Regole.GRIGLIA_PATTO.x
	_righe = Regole.GRIGLIA_PATTO.y
	_errori_max = Regole.ERRORI_PATTO[astro.forma]
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var passo := Vector2(area.size.x / (_colonne - 1), area.size.y / (_righe - 1))
	for r in _righe:
		for c in _colonne:
			# Un piccolo tremolio, così la griglia sembra un cielo.
			var scarto := Vector2(rng.randf_range(-2.0, 2.0), rng.randf_range(-2.0, 2.0))
			_punti.append(area.position + Vector2(c, r) * passo + scarto)
	# La combinazione fissa di punti di questo Astro (punti_patto nei dati).
	var stelle := astro.stelle()
	var combinazione := astro.punti_patto()
	for i in combinazione.size():
		var k: int = int(combinazione[i][1]) * _colonne + int(combinazione[i][0])
		_stella_di[k] = i
		if i < stelle_accese:
			_accesi[k] = true
	_da_trovare = stelle.size() - _accesi.size()
	# 10 secondi più 1 per ogni stella ancora da toccare.
	_tempo_tot = 10.0 + _da_trovare
	if Comandi.dispositivo == Comandi.CONTROLLER:
		_tempo_tot *= BONUS_TEMPO_CONTROLLER
	_tempo = _tempo_tot
	if Comandi.con_tasti():
		_cursore = (_righe / 2) * _colonne + _colonne / 2

	var titolo := Label.new()
	titolo.text = "Patto delle Stelle: trova la costellazione di %s" % astro.nome()
	titolo.position = Vector2(0, 6)
	titolo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(titolo)
	titolo.size = Vector2(480, 14)
	var aiuto := Label.new()
	aiuto.text = ("Muovi il cursore e premi %s sui punti. " % Comandi.etichetta("conferma") if Comandi.con_tasti() else "") + "Tocca, in qualsiasi ordine, le stelle che formano la costellazione. Quelle già accese le hai rivelate indebolendo l'Astro.\n\nErrori ammessi: %d." % _errori_max
	aiuto.position = Vector2(8, 60)
	aiuto.autowrap_mode = TextServer.AUTOWRAP_WORD
	aiuto.add_theme_font_size_override("font_size", 8)
	aiuto.modulate = Color(1, 1, 1, 0.75)
	add_child(aiuto)
	aiuto.size = Vector2(132, 120)
	if nota:
		var guida := Label.new()
		guida.text = "Costellazione già vista:"
		guida.position = Vector2(344, 50)
		guida.add_theme_font_size_override("font_size", 8)
		guida.modulate = Color(1, 1, 1, 0.75)
		add_child(guida)
		guida.size = Vector2(130, 12)
	if _da_trovare == 0:
		_chiudi(true)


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
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tocca(event.position)
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if _chiuso:
		return
	var d := Vector2i.ZERO
	if event.is_action_pressed("muovi_sinistra", true): d = Vector2i.LEFT
	elif event.is_action_pressed("muovi_destra", true): d = Vector2i.RIGHT
	elif event.is_action_pressed("muovi_su", true): d = Vector2i.UP
	elif event.is_action_pressed("muovi_giu", true): d = Vector2i.DOWN
	if d != Vector2i.ZERO:
		if _cursore < 0:
			_cursore = (_righe / 2) * _colonne + _colonne / 2
		else:
			var x := clampi(_cursore % _colonne + d.x, 0, _colonne - 1)
			var y := clampi(_cursore / _colonne + d.y, 0, _righe - 1)
			_cursore = y * _colonne + x
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("conferma") and _cursore >= 0:
		tocca(_punti[_cursore])
		get_viewport().set_input_as_handled()


func tocca(p: Vector2) -> void:
	var scelto := -1
	var dist := RAGGIO_TOCCO
	for k in _punti.size():
		var d: float = _punti[k].distance_to(p)
		if d <= dist:
			dist = d
			scelto = k
	if scelto < 0 or _accesi.has(scelto) or _sbagliati.has(scelto):
		return
	if _stella_di.has(scelto):
		_accesi[scelto] = true
		if _accesi.size() >= _stella_di.size():
			_chiudi(true)
	else:
		_sbagliati[scelto] = true
		_errori += 1
		_lampo_errore = 0.3
		if _errori > _errori_max:   # gli errori ammessi si possono fare, uno in più no
			_chiudi(false)


## Posizione del punto di una stella (serve anche ai test).
func punto_della_stella(i: int) -> Vector2:
	for k in _stella_di:
		if _stella_di[k] == i:
			return _punti[k]
	return Vector2.ZERO


func _chiudi(successo: bool) -> void:
	if _chiuso:
		return
	_chiuso = true
	_riuscito = successo
	queue_redraw()
	await get_tree().create_timer(0.9).timeout
	finito.emit(successo)
	queue_free()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.08, 0.95))
	if _lampo_errore > 0 and not _chiuso:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.8, 0.1, 0.1, _lampo_errore))
	draw_rect(area.grow(10), Color(1, 1, 1, 0.08), false, 1.0)

	# Barra del tempo ed errori
	var frac := clampf(_tempo / _tempo_tot, 0.0, 1.0)
	draw_rect(Rect2(150, 24, 180, 5), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(150, 24, 180 * frac, 5), COLORE_STELLA if frac > 0.3 else Color("#e0533a"))
	for i in _errori_max:
		var c := Color("#e0533a") if i < _errori else Color(1, 1, 1, 0.2)
		draw_circle(Vector2(345 + i * 10, 26), 3, c)

	# A patto riuscito compare la figura completa.
	if _chiuso and _riuscito:
		var percorso := astro.tracciato()
		for i in range(percorso.size() - 1):
			draw_line(punto_della_stella(percorso[i]), punto_della_stella(percorso[i + 1]), COLORE_STELLA, 1.5)

	for k in _punti.size():
		var p: Vector2 = _punti[k]
		var luccichio := 0.75 + 0.25 * sin(_t * 2.0 + k * 1.3)
		if _accesi.has(k):
			var g: float = astro.stelle()[_stella_di[k]][2]
			draw_circle(p, 3.5 + g, Color(COLORE_STELLA, 0.2))
			draw_circle(p, 1.5 + g * 0.6, COLORE_STELLA)
		elif _sbagliati.has(k):
			draw_line(p - Vector2(3, 3), p + Vector2(3, 3), Color("#e0533a"), 1.5)
			draw_line(p - Vector2(3, -3), p + Vector2(3, -3), Color("#e0533a"), 1.5)
		elif _chiuso and not _riuscito and _stella_di.has(k):
			draw_arc(p, 4, 0, TAU, 12, Color(COLORE_STELLA, 0.6), 1.0)
		else:
			draw_circle(p, 2.4, Color(0.85, 0.85, 1.0, 0.6 * luccichio))

	if _cursore >= 0 and not _chiuso:
		var q: Vector2 = _punti[_cursore]
		draw_rect(Rect2(q - Vector2(8, 8), Vector2(16, 16)), Color(1, 1, 1, 0.8), false, 1.0)
	if nota:
		_disegna_guida(Rect2(352, 66, 112, 112))

	if _chiuso:
		var testo := "Patto stretto!" if _riuscito else "Il patto si spezza..."
		var font := get_theme_default_font()
		draw_string(font, Vector2(0, 258), testo, HORIZONTAL_ALIGNMENT_CENTER, 480, 14, COLORE_STELLA if _riuscito else Color("#e0533a"))


## Promemoria della combinazione già vista: la griglia in piccolo con i
## punti dell'Astro e le linee della figura.
func _disegna_guida(r: Rect2) -> void:
	draw_rect(r, Color(1, 1, 1, 0.05))
	var passo := Vector2(r.size.x / (_colonne + 1), r.size.y / (_righe + 1))
	var pos := []
	for pt in astro.punti_patto():
		pos.append(r.position + (Vector2(pt[0], pt[1]) + Vector2.ONE) * passo)
	for y in _righe:
		for x in _colonne:
			draw_circle(r.position + (Vector2(x, y) + Vector2.ONE) * passo, 1.0, Color(1, 1, 1, 0.25))
	var percorso := astro.tracciato()
	for i in range(percorso.size() - 1):
		draw_line(pos[percorso[i]], pos[percorso[i + 1]], Color(COLORE_STELLA, 0.35), 1.0)
	for p in pos:
		draw_circle(p, 2.2, Color(COLORE_STELLA, 0.85))
