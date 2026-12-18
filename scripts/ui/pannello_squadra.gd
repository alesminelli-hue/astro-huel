class_name PannelloSquadra
extends CanvasLayer
## Elenco degli Astri incisi sull'astrolabio. I primi due vanno in campo:
## tocca un Astro per metterlo in testa alla squadra.
## Con "Mosse" vedi le mosse; al santuario puoi scegliere le 4 attive.

signal chiuso

var al_santuario := false
var _fondo: ColorRect
var _titolo: Label
var _lista: VBoxContainer
var _astro_mosse: Astro = null
var _scelte: Array = []
var _ultimo_premuto := ""


func _ready() -> void:
	layer = 20
	_fondo = ColorRect.new()
	_fondo.color = Color(0.03, 0.04, 0.1, 0.96)
	_fondo.size = Vector2(480, 270)
	add_child(_fondo)
	_titolo = Label.new()
	_titolo.position = Vector2(8, 4)
	_titolo.add_theme_font_size_override("font_size", 8)
	_fondo.add_child(_titolo)
	_titolo.size = Vector2(386, 14)
	var chiudi := Button.new()
	chiudi.text = "Chiudi" + (" [%s]" % Comandi.etichetta("annulla") if Comandi.con_tasti() else "")
	chiudi.position = Vector2(398, 3)
	chiudi.size = Vector2(76, 18)
	chiudi.focus_mode = Control.FOCUS_ALL
	chiudi.pressed.connect(_on_chiudi)
	_fondo.add_child(chiudi)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(8, 24)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_fondo.add_child(scroll)
	scroll.size = Vector2(464, 242)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 2)
	_lista.custom_minimum_size = Vector2(456, 0)
	scroll.add_child(_lista)
	_mostra_squadra()


func _on_chiudi() -> void:
	if _astro_mosse != null:
		_astro_mosse = null
		_mostra_squadra()
		return
	chiuso.emit()
	queue_free()


func _svuota() -> void:
	for c in _lista.get_children():
		_lista.remove_child(c)
		c.queue_free()


func _bottone(testo: String, larghezza: float, altezza: float) -> Button:
	var b := Button.new()
	b.text = testo
	b.custom_minimum_size = Vector2(larghezza, altezza)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 8)
	b.clip_text = true
	return b


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("annulla") or event.is_action_pressed("menu"):
		_on_chiudi()
		get_viewport().set_input_as_handled()


func _focus_primo() -> void:
	if not Comandi.con_tasti():
		return
	for b in _lista.get_children():
		if b is Button and b.get_meta("mossa", "") == _ultimo_premuto and _ultimo_premuto != "":
			b.call_deferred("grab_focus")
			return
	for riga in _lista.get_children():
		for c in ([riga] if riga is Button else riga.get_children()):
			if c is Button and not c.disabled:
				c.call_deferred("grab_focus")
				return


func _mostra_squadra() -> void:
	_svuota()
	_titolo.text = "Astrolabio (%s: %d). I primi due entrano in campo: tocca un Astro per metterlo in testa." % [Termini.CONSUMABILE_CATTURA, Gioco.aither]
	for i in Gioco.squadra.size():
		var a: Astro = Gioco.squadra[i]
		var riga := HBoxContainer.new()
		riga.add_theme_constant_override("separation", 4)
		var s := AstroSprite.new(a, Vector2(34, 34))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		riga.add_child(s)
		var prossima := ""
		if a.forma < Astro.XP_FORMA.size() - 1:
			prossima = "  (forma %s a %d XP)" % [Termini.FORME[a.forma + 1], Astro.XP_FORMA[a.forma + 1]]
		var b := _bottone("%s%s · %s · %s · %s %d/%d · XP %d%s\nOff %d  Dif %d  Ist %d  %s %d" % [
			"[in campo] " if i < Gioco.IN_CAMPO else "",
			a.nome(), a.nome_forma(), Termini.ELEMENTI[a.elemento()],
			Termini.VITA, a.vigore, a.vigore_max(), a.xp, prossima,
			a.stat("offensiva"), a.stat("difensiva"), a.stat("istinto"),
			Termini.RISORSA_SPECIALE, a.psyche_max()], 360, 34)
		b.pressed.connect(func():
			Gioco.metti_in_testa(a)
			_mostra_squadra())
		riga.add_child(b)
		var m := _bottone("Mosse", 52, 34)
		m.alignment = HORIZONTAL_ALIGNMENT_CENTER
		m.pressed.connect(func(): _mostra_mosse(a))
		riga.add_child(m)
		_lista.add_child(riga)
	_focus_primo()


func _mostra_mosse(a: Astro) -> void:
	_astro_mosse = a
	_ultimo_premuto = ""
	_scelte = a.mosse_attive.duplicate()
	_aggiorna_mosse()


func _aggiorna_mosse() -> void:
	_svuota()
	var a := _astro_mosse
	if al_santuario:
		_titolo.text = "%s: scegli 4 mosse attive (%d/4). La firma è sempre attiva." % [a.nome(), _scelte.size()]
	else:
		_titolo.text = "%s: le mosse si cambiano solo al santuario." % a.nome()
	var firma := Db.mossa(a.mossa_firma())
	_lista.add_child(_bottone("[firma] " + _descrivi(firma), 456, 20))
	for id in a.apprendibili():
		var m := Db.mossa(id)
		var conosciuta := a.mosse_conosciute.has(id)
		var attiva := _scelte.has(id)
		var prefisso := "[attiva] " if attiva else ("" if conosciuta else "[da imparare] ")
		var b := _bottone(prefisso + _descrivi(m), 456, 20)
		b.disabled = not conosciuta or not al_santuario
		if attiva:
			b.modulate = Color("#f6d97a")
		b.set_meta("mossa", id)
		b.pressed.connect(func():
			_ultimo_premuto = id
			if _scelte.has(id):
				_scelte.erase(id)
			elif _scelte.size() < Astro.MOSSE_ATTIVE:
				_scelte.append(id)
			if _scelte.size() == Astro.MOSSE_ATTIVE:
				a.imposta_mosse_attive(_scelte)
			_aggiorna_mosse())
		_lista.add_child(b)
	_focus_primo()


func _descrivi(m: Dictionary) -> String:
	var costo := int(m.get("psyche", 0))
	var pot := ("Pot %d" % int(m["potenza"])) if int(m.get("potenza", 0)) > 0 else "Supporto"
	return "%s (%s, %s%s): %s" % [m["nome"], Termini.ELEMENTI.get(m["elemento"], m["elemento"]), pot,
		(", %d %s" % [costo, Termini.RISORSA_SPECIALE]) if costo > 0 else "", m.get("descrizione", "")]
