class_name Battaglia
extends CanvasLayer
## Battaglia a turni 2 contro 2 contro Astri selvatici, con il Patto delle Stelle.
##
## Ogni turno il giocatore sceglie un'azione per ogni suo Astro in campo,
## poi tutto si risolve in ordine di Istinto (le mosse con priorità prima).

signal finita(esito: String)   # "vittoria", "sconfitta", "fuga"

const XP_VITTORIA := 30
const XP_PATTO := 20
const PAUSA := 0.85

const POS := {
	true: {"pronao": Vector2(150, 98), "opistodomo": Vector2(44, 90)},
	false: {"pronao": Vector2(272, 26), "opistodomo": Vector2(378, 16)},
}
const DIM_SPRITE := Vector2(60, 60)

var giocatore: Array = []    # Combattente del giocatore in campo
var nemici: Array = []       # Combattente selvatici
var turno := 1

var _scelte: Dictionary = {}     # Combattente -> {"tipo", "mossa", "bersaglio"}
var _ordine_scelta: Array = []
var _indice := 0
var _mossa_in_scelta := ""
var _modo := ""                  # "", "bersaglio", "patto"
var _occupato := false
var _finita := false

var _radice: Control
var _messaggio: Label
var _intestazione: Label
var _comandi: GridContainer
var _bottoni_mossa: Array = []
var _bottone_fila: Button
var _bottone_patto: Button
var _bottone_fuga: Button
var _bottone_annulla: Button
var _sprite: Dictionary = {}     # Combattente -> AstroSprite
var _info: Dictionary = {}       # Combattente -> InfoBox
var _cielo: Array = []


func prepara(selvatici: Array) -> void:
	layer = 10
	_radice = Control.new()
	_radice.size = Vector2(480, 270)
	_radice.draw.connect(_disegna_sfondo)
	add_child(_radice)
	var rng := RandomNumberGenerator.new()
	for i in 60:
		_cielo.append(Vector3(rng.randf() * 480, rng.randf() * 190, rng.randf()))

	var file := ["pronao", "opistodomo"]
	var in_campo := 0
	for a in Gioco.squadra:
		if a.vigore > 0 and in_campo < Gioco.IN_CAMPO:
			_aggiungi(Combattente.new(a, true, file[in_campo]))
			in_campo += 1
	for i in selvatici.size():
		_aggiungi(Combattente.new(selvatici[i], false, file[mini(i, 1)]))

	_crea_interfaccia()
	_occupato = true
	_comandi.visible = false
	await _di("Astri selvatici: %s!" % _nomi(nemici))
	_aggiorna_homonoia()
	for lato in [giocatore, nemici]:
		var annunciati := {}
		for c in lato:
			var el: String = c.astro.elemento()
			if int(c.homonoia.get("livello", 1)) >= 2 and not annunciati.has(el):
				annunciati[el] = true
				await _di("%s di %s: la %s si ricarica di %d a turno." % [Termini.HOMONOIA, Termini.ELEMENTI[el], Termini.RISORSA_SPECIALE, c.homonoia["psyche_per_turno"]])
	_inizia_turno()


## Ricalcola l'Homonoia: conta solo chi è in campo.
func _aggiorna_homonoia() -> void:
	for lato in [giocatore, nemici]:
		for c in lato:
			c.homonoia = Regole.homonoia(c, lato)


func _nomi(lista: Array) -> String:
	return " e ".join(lista.map(func(c): return c.nome()))


func _aggiungi(c: Combattente) -> void:
	if c.giocatore:
		giocatore.append(c)
	else:
		nemici.append(c)
	var s := AstroSprite.new(c.astro, DIM_SPRITE)
	s.specchiato = not c.giocatore
	s.dati_extra = c
	s.stelle_visibili = -1 if c.giocatore else c.stelle_visibili
	s.premuto.connect(_on_sprite_premuto)
	_radice.add_child(s)
	_sprite[c] = s
	c.vista = s
	var info := InfoBox.new(c)
	_radice.add_child(info)
	_info[c] = info
	_posiziona(c)


func _posiziona(c: Combattente, animato := false) -> void:
	var p: Vector2 = POS[c.giocatore][c.fila]
	var s: AstroSprite = _sprite[c]
	# Due Astri nella stessa fila: il secondo si sposta un po'.
	var stessa := (giocatore if c.giocatore else nemici).filter(func(o): return o.fila == c.fila and o.vivo())
	if stessa.size() > 1 and stessa.find(c) == 1:
		p += Vector2(0, 52) if c.giocatore else Vector2(-6, 50)
	if animato:
		create_tween().tween_property(s, "position", p, 0.25)
	else:
		s.position = p
	var info: InfoBox = _info[c]
	info.position = p + Vector2(-18, DIM_SPRITE.y - 2)
	if not c.giocatore:
		info.position = p + Vector2(-18, DIM_SPRITE.y - 4)


func _disegna_sfondo() -> void:
	var r := _radice
	r.draw_rect(Rect2(0, 0, 480, 270), Color("#0d1026"))
	for st in _cielo:
		r.draw_circle(Vector2(st.x, st.y), 0.5 + st.z, Color(1, 1, 1, 0.25 + st.z * 0.4))
	# Il campo come la pianta di un tempio: Pronao davanti, Opistodomo dietro.
	var marmo := Color("#e8dcc4")
	for g in [true, false]:
		for f in ["pronao", "opistodomo"]:
			var p: Vector2 = POS[g][f] + Vector2(DIM_SPRITE.x * 0.5, DIM_SPRITE.y * 0.86)
			r.draw_set_transform(p, 0, Vector2(1, 0.28))
			r.draw_circle(Vector2.ZERO, 38, Color(marmo, 0.10))
			r.draw_arc(Vector2.ZERO, 38, 0, TAU, 32, Color(marmo, 0.25), 2.0)
			r.draw_set_transform(Vector2.ZERO)
	r.draw_rect(Rect2(0, 186, 480, 84), Color("#14182e"))
	r.draw_line(Vector2(0, 186), Vector2(480, 186), Color("#b08a3c"), 1.0)


func _crea_interfaccia() -> void:
	_intestazione = Label.new()
	_intestazione.position = Vector2(4, 2)
	_intestazione.size = Vector2(260, 12)
	_intestazione.add_theme_font_size_override("font_size", 8)
	_radice.add_child(_intestazione)

	_messaggio = Label.new()
	_messaggio.position = Vector2(6, 187)
	_messaggio.autowrap_mode = TextServer.AUTOWRAP_WORD
	_messaggio.add_theme_font_size_override("font_size", 9)
	_messaggio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_radice.add_child(_messaggio)
	_messaggio.size = Vector2(468, 22)

	_comandi = GridContainer.new()
	_comandi.columns = 3
	_comandi.position = Vector2(4, 210)
	_comandi.size = Vector2(472, 58)
	_comandi.add_theme_constant_override("h_separation", 3)
	_comandi.add_theme_constant_override("v_separation", 2)
	_radice.add_child(_comandi)
	for i in 5:
		var b := _bottone("")
		b.pressed.connect(_on_mossa.bind(i))
		_bottoni_mossa.append(b)
	_bottone_fila = _bottone("Cambia fila")
	_bottone_fila.pressed.connect(_on_cambia_fila)
	_bottone_patto = _bottone("Patto")
	_bottone_patto.pressed.connect(_on_patto)
	_bottone_fuga = _bottone("Fuga")
	_bottone_fuga.pressed.connect(_on_fuga)
	_bottone_annulla = _bottone("Indietro")
	_bottone_annulla.pressed.connect(_on_annulla)
	_aggiorna_intestazione()


func _bottone(testo: String) -> Button:
	var b := Button.new()
	b.text = testo
	b.custom_minimum_size = Vector2(155, 18)
	b.add_theme_font_size_override("font_size", 8)
	b.clip_text = true
	b.focus_mode = Control.FOCUS_ALL
	_comandi.add_child(b)
	return b


func _aggiorna_intestazione() -> void:
	_intestazione.text = "Turno %d   %s: %d" % [turno, Termini.CONSUMABILE_CATTURA, Gioco.aither]


func _di(testo: String) -> void:
	_messaggio.text = testo
	await get_tree().create_timer(PAUSA).timeout


# ---------------------------------------------------------------- scelta

func _inizia_turno() -> void:
	if _finita:
		return
	_aggiorna_intestazione()
	_scelte.clear()
	_ordine_scelta = giocatore.filter(func(c): return c.vivo())
	_indice = 0
	_occupato = false
	_comandi.visible = true
	_mostra_comandi()


func _attuale() -> Combattente:
	return _ordine_scelta[_indice]


func _mostra_comandi() -> void:
	_modo = ""
	_mossa_in_scelta = ""
	_pulisci_selezione()
	var c := _attuale()
	_sprite[c].evidenziato = true
	_messaggio.text = "Cosa fa %s? Fila: %s" % [c.nome(), Termini.FILE[c.fila]]
	var mosse := c.astro.mosse()
	for i in _bottoni_mossa.size():
		var b: Button = _bottoni_mossa[i]
		if i >= mosse.size():
			b.visible = false
			continue
		b.visible = true
		var m := Db.mossa(mosse[i])
		var costo := c.costo(m)
		var gittata: String = {"mischia": "mischia", "distanza": "distanza"}.get(m["gittata"], "supp.")
		var tasto := Comandi.etichetta("mossa_%d" % (i + 1))
		b.text = "%s%s  %s%s" % [(tasto + "· ") if tasto != "" else "", m["nome"], gittata, ("  %dΨ" % costo) if costo > 0 else ""]
		b.disabled = not _mossa_usabile(c, mosse[i])
	_bottone_fila.disabled = c.giuramento_turni > 0
	var candidati := _candidati_patto()
	_bottone_patto.disabled = candidati.is_empty() or Gioco.squadra_piena()
	if Gioco.squadra_piena():
		_bottone_patto.text = "Astrolabio pieno"
	elif candidati.is_empty():
		_bottone_patto.text = "Patto (%s insufficiente)" % Termini.CONSUMABILE_CATTURA
	else:
		_bottone_patto.text = "Patto (%d %s)" % [Regole.costo_aither(candidati[0].astro), Termini.CONSUMABILE_CATTURA]
	_bottone_fuga.disabled = false
	_bottone_annulla.disabled = _indice == 0
	if Comandi.con_tasti():
		for b in _comandi.get_children():
			if b.visible and not b.disabled:
				b.grab_focus()
				break


func _mossa_usabile(c: Combattente, id: String) -> bool:
	var m := Db.mossa(id)
	if c.psyche < c.costo(m):
		return false
	return not _bersagli_validi(c, m).is_empty()


func _bersagli_validi(c: Combattente, m: Dictionary) -> Array:
	var alleati := (giocatore if c.giocatore else nemici).filter(func(o): return o.vivo())
	var avversari := (nemici if c.giocatore else giocatore).filter(func(o): return o.vivo())
	match m["gittata"]:
		"se_stesso":
			return [c]
		"alleato", "alleati":
			return alleati
		"campo":
			return [c]
		"distanza", "nemico":
			return avversari
		"mischia":
			if c.fila != "pronao":
				return []
			var colpibili := avversari.filter(func(o): return o.volo_turni <= 0)
			var davanti := colpibili.filter(func(o): return o.fila == "pronao")
			return davanti if not davanti.is_empty() else colpibili
	return []


func _pulisci_selezione() -> void:
	for c in _sprite:
		_sprite[c].evidenziato = false
		_sprite[c].selezionabile = false
		_sprite[c].puntato = false


# ---------------------------------------------------------------- tastiera e controller

func _selezionabili() -> Array:
	var lista := []
	for c in giocatore + nemici:
		if _sprite.has(c) and _sprite[c].selezionabile:
			lista.append(_sprite[c])
	return lista


## Con tastiera o controller il bersaglio si sceglie con un cursore.
func _attiva_cursore() -> void:
	if not Comandi.con_tasti():
		return
	get_viewport().gui_release_focus()
	var lista := _selezionabili()
	if not lista.is_empty():
		lista[0].puntato = true


func _sposta_cursore(passo: int) -> void:
	var lista := _selezionabili()
	if lista.is_empty():
		return
	var i := 0
	for k in lista.size():
		if lista[k].puntato:
			i = k
		lista[k].puntato = false
	lista[posmod(i + passo, lista.size())].puntato = true


func _unhandled_input(event: InputEvent) -> void:
	if _occupato or _finita or _comandi == null or not _comandi.visible:
		return
	if event.is_action_pressed("annulla"):
		_on_annulla()
	elif _modo != "":
		if event.is_action_pressed("muovi_sinistra") or event.is_action_pressed("muovi_su"):
			_sposta_cursore(-1)
		elif event.is_action_pressed("muovi_destra") or event.is_action_pressed("muovi_giu"):
			_sposta_cursore(1)
		elif event.is_action_pressed("conferma"):
			for s in _selezionabili():
				if s.puntato:
					_on_sprite_premuto(s)
					break
		else:
			return
	else:
		for i in 5:
			if event.is_action_pressed("mossa_%d" % (i + 1)):
				var b: Button = _bottoni_mossa[i]
				if b.visible and not b.disabled:
					_on_mossa(i)
				break
	get_viewport().set_input_as_handled()


func _on_mossa(i: int) -> void:
	if _occupato:
		return
	var c := _attuale()
	var id: String = c.astro.mosse()[i]
	var m := Db.mossa(id)
	_mossa_in_scelta = id
	_modo = "bersaglio"
	_pulisci_selezione()
	_sprite[c].evidenziato = true
	for b in _bersagli_validi(c, m):
		_sprite[b].selezionabile = true
	_attiva_cursore()
	var elem: String = Termini.ELEMENTI.get(m["elemento"], m["elemento"])
	var pot := ("Potenza %d. " % int(m["potenza"])) if int(m.get("potenza", 0)) > 0 else ""
	_messaggio.text = "%s (%s). %s%s Tocca il bersaglio." % [m["nome"], elem, pot, m.get("descrizione", "")]
	_bottone_annulla.disabled = false


func _on_cambia_fila() -> void:
	if _occupato or _attuale().giuramento_turni > 0:
		return
	_registra({"tipo": "fila"})


func _on_sprite_premuto(s: AstroSprite) -> void:
	if _occupato or not s.selezionabile:
		return
	var bersaglio: Combattente = s.dati_extra
	if _modo == "bersaglio":
		_registra({"tipo": "mossa", "mossa": _mossa_in_scelta, "bersaglio": bersaglio})
	elif _modo == "patto":
		_esegui_patto(bersaglio)


func _registra(scelta: Dictionary) -> void:
	_scelte[_attuale()] = scelta
	_indice += 1
	if _indice >= _ordine_scelta.size():
		_pulisci_selezione()
		_risolvi_turno()
	else:
		_mostra_comandi()


func _on_annulla() -> void:
	if _occupato:
		return
	if _modo != "":
		_mostra_comandi()
	elif _indice > 0:
		_indice -= 1
		_scelte.erase(_attuale())
		_mostra_comandi()


func _on_patto() -> void:
	if _occupato:
		return
	_modo = "patto"
	_pulisci_selezione()
	for n in _candidati_patto():
		_sprite[n].selezionabile = true
	_attiva_cursore()
	_messaggio.text = "Il patto usa tutto il turno e costa %s (1 Base, 2 Ascesa, 3 Alpha; ne hai %d). Più è debole, più stelle sono accese. Tocca l'Astro." % [Termini.CONSUMABILE_CATTURA, Gioco.aither]
	_bottone_annulla.disabled = false


func _on_fuga() -> void:
	if _occupato:
		return
	_occupato = true
	_comandi.visible = false
	await _di("Ti allontani in silenzio.")
	_termina("fuga")


# ---------------------------------------------------------------- patto

func _esegui_patto(bersaglio: Combattente) -> void:
	_occupato = true
	_pulisci_selezione()
	_comandi.visible = false
	Gioco.aither -= Regole.costo_aither(bersaglio.astro)
	_aggiorna_intestazione()
	await _di("Apri il patto con %s..." % bersaglio.nome())
	var t := Tracciato.new()
	_radice.add_child(t)
	t.avvia(bersaglio.astro, float(bersaglio.vigore()) / float(bersaglio.vigore_max()),
		bersaglio.stelle_visibili, Gioco.costellazione_nota(bersaglio.astro.specie))
	var successo: bool = await t.finito
	if successo:
		Gioco.segna_costellazione(bersaglio.astro.specie)
		Gioco.aggiungi(bersaglio.astro)
		_rimuovi(bersaglio)
		await _di("%s giura sul tuo astrolabio e si unisce alla squadra!" % bersaglio.nome())
		await _dai_xp(XP_PATTO)
		if nemici.filter(func(n): return n.vivo()).is_empty():
			_termina("vittoria")
			return
		await _azioni_nemiche(1)
	else:
		await _di("Il tracciato è sbagliato: %s si infuria e agisce due volte!" % bersaglio.nome())
		await _azioni_nemiche(2)
	await _fine_turno()


func _azioni_nemiche(volte: int) -> void:
	for v in volte:
		var azioni := []
		for n in nemici:
			if n.vivo():
				azioni.append({"attore": n, "scelta": _scelta_ia(n)})
		_ordina(azioni)
		for a in azioni:
			if _finita:
				return
			await _esegui(a["attore"], a["scelta"])


# ---------------------------------------------------------------- risoluzione

func _risolvi_turno() -> void:
	_occupato = true
	_comandi.visible = false
	var azioni := []
	for c in _scelte:
		azioni.append({"attore": c, "scelta": _scelte[c]})
	for n in nemici:
		if n.vivo():
			azioni.append({"attore": n, "scelta": _scelta_ia(n)})
	_ordina(azioni)
	for a in azioni:
		if _finita:
			return
		await _esegui(a["attore"], a["scelta"])
	await _fine_turno()


func _priorita(a: Dictionary) -> float:
	var p := 0.0
	var s: Dictionary = a["scelta"]
	if s.get("tipo") == "mossa":
		p += float(Db.mossa(s["mossa"]).get("priorita", 0))
	if a["attore"].primo_questo_turno:
		p += 1.5
	return p


func _ordina(azioni: Array) -> void:
	for a in azioni:
		a["caso"] = randf()
	azioni.sort_custom(func(x, y):
		var px := _priorita(x)
		var py := _priorita(y)
		if px != py:
			return px > py
		var ix: float = x["attore"].istinto()
		var iy: float = y["attore"].istinto()
		if ix != iy:
			return ix > iy
		return x["caso"] > y["caso"])


func _scelta_ia(n: Combattente) -> Dictionary:
	var opzioni := []
	var pesi := []
	for id in n.astro.mosse():
		if not _mossa_usabile(n, id):
			continue
		var m := Db.mossa(id)
		var peso := 3.0 if int(m.get("potenza", 0)) > 0 else 1.0
		for e in m.get("effetti", []):
			if e["tipo"] == "cura" and float(n.vigore()) / n.vigore_max() < 0.5:
				peso = 4.0
		opzioni.append(id)
		pesi.append(peso)
	if opzioni.is_empty():
		return {"tipo": "fila"}
	var tot := 0.0
	for p in pesi:
		tot += p
	var r := randf() * tot
	var scelta: String = opzioni[0]
	for i in opzioni.size():
		r -= pesi[i]
		if r <= 0:
			scelta = opzioni[i]
			break
	var bersagli := _bersagli_validi(n, Db.mossa(scelta))
	return {"tipo": "mossa", "mossa": scelta, "bersaglio": bersagli.pick_random()}


func _esegui(attore: Combattente, scelta: Dictionary) -> void:
	if not attore.vivo() or _finita:
		return
	if scelta["tipo"] == "fila":
		if attore.giuramento_turni > 0:
			await _di("%s è legato dal giuramento e non può cambiare fila." % attore.nome())
			return
		attore.fila = "opistodomo" if attore.fila == "pronao" else "pronao"
		for c in giocatore + nemici:
			_posiziona(c, true)
		await _di("%s si sposta nel %s." % [attore.nome(), Termini.FILE[attore.fila]])
		return

	var m := Db.mossa(scelta["mossa"])
	var bersaglio: Combattente = scelta.get("bersaglio")
	var validi := _bersagli_validi(attore, m)
	if validi.is_empty():
		await _di("%s non riesce a usare %s." % [attore.nome(), m["nome"]])
		return
	if bersaglio == null or not validi.has(bersaglio):
		bersaglio = validi.pick_random()
	if attore.psyche < attore.costo(m):
		await _di("%s non ha abbastanza %s." % [attore.nome(), Termini.RISORSA_SPECIALE])
		return
	attore.psyche -= attore.costo(m)
	await _di("%s usa %s!" % [attore.nome(), m["nome"]])

	if int(m.get("potenza", 0)) > 0:
		var bersagli := [bersaglio]
		if m.get("area", "") == "fila_davanti":
			bersagli = validi.filter(func(o): return o.fila == bersaglio.fila)
		var critico_sicuro := attore.critico_prossimo
		attore.critico_prossimo = false
		for b in bersagli:
			if b.vivo():
				await _attacca(attore, b, m, critico_sicuro)
		for e in m.get("effetti", []):
			if e["tipo"] == "contraccolpo" and attore.vivo():
				var d := maxi(1, int(round(attore.vigore_max() * float(e["percentuale"]))))
				attore.subisci(d)
				await _di("%s perde %d %s per lo sforzo." % [attore.nome(), d, Termini.VITA])
				await _controlla_ko(attore)
	else:
		var bersagli := validi if m["gittata"] == "alleati" else [bersaglio]
		for b in bersagli:
			await _supporto(attore, b, m)


func _attacca(attore: Combattente, bersaglio: Combattente, m: Dictionary, critico_sicuro := false) -> void:
	# Salvataggio di Arione: un alleato prende il colpo al posto del bersaglio.
	var protetto: Combattente = null
	var riduzione := 1.0
	if bersaglio.protettore != null and bersaglio.protettore.vivo() and bersaglio.protettore != bersaglio:
		protetto = bersaglio
		var prot := bersaglio.protettore
		riduzione = 1.0 - float(bersaglio.protezione.get("riduzione", 0.5))
		var cura := int(round(protetto.vigore_max() * float(bersaglio.protezione.get("cura", 0.2))))
		bersaglio.protettore = null
		bersaglio = prot
		await _di("%s si mette in mezzo e protegge %s!" % [bersaglio.nome(), protetto.nome()])
		protetto.cura(cura)

	var molt := Regole.moltiplicatore(m["elemento"], bersaglio.qualita(), bersaglio.fulgore())
	var ignora: bool = m.get("effetti", []).any(func(e): return e["tipo"] == "ignora_difesa_aumentata")
	var danno := Regole.danno_base(float(m["potenza"]), attore.offensiva(), bersaglio.difensiva(ignora), molt)
	var critico := critico_sicuro or randf() < Regole.prob_critico(attore.istinto())
	for e in m.get("effetti", []):
		match e["tipo"]:
			"bonus_vigore_basso":
				if float(bersaglio.vigore()) / bersaglio.vigore_max() < float(e["soglia"]):
					danno *= 1.0 + float(e["bonus"])
			"bonus_per_veleno":
				danno *= 1.0 + float(e["bonus"]) * bersaglio.veleno
			"critico_se_piu_veloce":
				if attore.istinto() > bersaglio.istinto():
					critico = true
	if critico:
		danno *= Regole.MULT_CRITICO
	var antipatia := attore.in_antipatia_con(bersaglio) or bersaglio.in_antipatia_con(attore)
	if antipatia:
		danno *= Regole.BONUS_ANTIPATIA
	danno *= riduzione
	if bersaglio.guardia > 0.0:
		danno *= 1.0 - bersaglio.guardia
	var finale := maxi(1, int(round(danno)))
	bersaglio.subisci(finale)
	_sprite[bersaglio].lampeggia()
	_sprite[bersaglio].scuoti()

	var note := []
	if molt > 1.0:
		note.append("È molto efficace!")
	elif molt < 1.0:
		note.append("Non è molto efficace.")
	if critico:
		note.append("Colpo critico!")
	if antipatia:
		note.append("Antipatia celeste!")
	await _di("%s perde %d %s. %s" % [bersaglio.nome(), finale, Termini.VITA, " ".join(note)])

	# Rivelare le stelle del selvatico colpito.
	if attore.giocatore and not bersaglio.giocatore and bersaglio.vivo():
		if bersaglio.rivela(1) > 0:
			_sprite[bersaglio].stelle_visibili = bersaglio.stelle_visibili
			_sprite[bersaglio].queue_redraw()
			if bersaglio.tutte_stelle_visibili():
				var nuova := not Gioco.costellazione_nota(bersaglio.astro.specie)
				Gioco.segna_costellazione(bersaglio.astro.specie)
				if nuova:
					await _di("Tutte le stelle di %s sono accese: ora conosci la sua costellazione." % bersaglio.nome())
				else:
					await _di("Tutte le stelle di %s sono accese: il patto sarà facile." % bersaglio.nome())

	if bersaglio.vivo():
		for e in m.get("effetti", []):
			match e["tipo"]:
				"altera":
					var q: String = e["qualita"]
					bersaglio.alterazioni[Regole.ASSE[q]] = {"qualita": q, "turni": int(e["turni"])}
					await _di("%s diventa %s." % [bersaglio.nome(), Termini.QUALITA[q]])
				"potenzia":
					if e.get("su", "") == "bersaglio":
						bersaglio.potenziamenti.append(_potenziamento(e))
						await _di("Le forze di %s calano." % bersaglio.nome())
				"veleno":
					if bersaglio.veleno < Regole.VELENO_MAX_CARICHE:
						bersaglio.veleno = mini(bersaglio.veleno + int(e["cariche"]), Regole.VELENO_MAX_CARICHE)
						await _di("%s è avvelenato (%d)." % [bersaglio.nome(), bersaglio.veleno])
	await _controlla_ko(bersaglio)


func _supporto(attore: Combattente, b: Combattente, m: Dictionary) -> void:
	for e in m.get("effetti", []):
		match e["tipo"]:
			"potenzia":
				b.potenziamenti.append(_potenziamento(e))
				await _di("Le forze di %s cambiano." % b.nome())
			"guardia":
				b.guardia = float(e.get("riduzione", 0.5))
				await _di("%s si mette in guardia." % b.nome())
			"critico_prossimo":
				b.critico_prossimo = true
				await _di("L'oracolo guida %s: il prossimo colpo sarà critico." % b.nome())
			"giuramento":
				b.giuramento_turni = int(e["turni"])
				await _di("%s è legato dal giuramento: non può cambiare fila." % b.nome())
			"cancella_alterazioni":
				for o in giocatore + nemici:
					o.alterazioni.clear()
				await _di("L'armonia delle sfere cancella tutte le Alterazioni.")
			"volo":
				b.volo_turni = int(e["turni"])
				b.primo_prossimo_turno = true
				await _di("%s si alza in volo: la mischia non lo raggiunge." % b.nome())
			"cura":
				var c := b.cura(int(round(b.vigore_max() * float(e["percentuale"]))))
				_sprite[b].lampeggia(Color(0.6, 1.6, 0.6))
				await _di("%s recupera %d %s." % [b.nome(), c, Termini.VITA])
			"ricarica_psyche":
				var prima := b.psyche
				b.psyche = mini(b.psyche + int(e["quantita"]), b.psyche_max())
				await _di("%s recupera %d %s." % [b.nome(), b.psyche - prima, Termini.RISORSA_SPECIALE])
			"protezione":
				if b == attore:
					await _di("%s non può proteggere se stesso." % attore.nome())
				else:
					b.protettore = attore
					b.protezione = e
					await _di("%s veglia su %s." % [attore.nome(), b.nome()])


func _potenziamento(e: Dictionary) -> Dictionary:
	var p := {"turni": int(e["turni"])}
	for k in ["offensiva", "difensiva", "istinto"]:
		if e.has(k):
			p[k] = float(e[k])
	return p


func _controlla_ko(c: Combattente) -> void:
	if c.vivo():
		return
	var s: AstroSprite = _sprite[c]
	create_tween().tween_property(s, "modulate:a", 0.0, 0.4)
	_info[c].visible = false
	if c.giocatore:
		await _di("%s è esausto e torna sull'anello dell'astrolabio." % c.nome())
	else:
		await _di("%s si dissolve in polvere di stelle." % c.nome())


func _fine_turno() -> void:
	if _finita:
		return
	# Veleno
	for c in giocatore + nemici:
		if c.vivo() and c.veleno > 0:
			var d := maxi(1, int(round(c.vigore_max() * Regole.VELENO_PER_CARICA * c.veleno)))
			c.subisci(d)
			await _di("Il veleno toglie %d %s a %s." % [d, Termini.VITA, c.nome()])
			await _controlla_ko(c)
	for c in giocatore + nemici:
		if c.vivo():
			for msg in c.fine_turno():
				await _di(msg)
	# Sostituisce gli Astri esausti con quelli di riserva.
	for c in giocatore.duplicate():
		if not c.vivo():
			var fila: String = c.fila
			_rimuovi(c)
			var riserva := _prossima_riserva()
			if riserva != null:
				var nuovo := Combattente.new(riserva, true, fila)
				_aggiungi(nuovo)
				await _di("Dall'astrolabio entra in campo %s!" % nuovo.nome())
	for c in nemici.duplicate():
		if not c.vivo():
			_rimuovi(c)
	for c in giocatore + nemici:
		_posiziona(c, true)

	if giocatore.is_empty():
		await _di("Tutti i tuoi Astri sono esausti. Torni al santuario.")
		_termina("sconfitta")
		return
	if nemici.is_empty():
		await _di("Vittoria!")
		await _dai_xp(XP_VITTORIA)
		if randf() < 0.5:
			Gioco.aither += 1
			await _di("Tra la polvere di stelle trovi 1 %s." % Termini.CONSUMABILE_CATTURA)
		_termina("vittoria")
		return
	_aggiorna_homonoia()
	turno += 1
	_comandi.visible = true
	_inizia_turno()


func _rimuovi(c: Combattente) -> void:
	giocatore.erase(c)
	nemici.erase(c)
	_sprite[c].queue_free()
	_info[c].queue_free()
	_sprite.erase(c)
	_info.erase(c)


func _prossima_riserva() -> Astro:
	var in_campo := giocatore.map(func(c): return c.astro)
	for a in Gioco.squadra:
		if a.vigore > 0 and not in_campo.has(a):
			return a
	return null


func _dai_xp(quanta: int) -> void:
	for c in giocatore:
		if c.vivo():
			for msg in c.astro.aggiungi_xp(quanta):
				await _di(msg)
			_sprite[c].queue_redraw()


func _candidati_patto() -> Array:
	return nemici.filter(func(n): return n.vivo() and Gioco.aither >= Regole.costo_aither(n.astro))


func _termina(esito: String) -> void:
	if _finita:
		return
	_finita = true
	finita.emit(esito)
	queue_free()
