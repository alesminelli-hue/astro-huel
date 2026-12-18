class_name Mondo
extends Node2D
## Il mondo esplorabile, visto dall'alto su una griglia di tessere 16x16.
## La mappa si legge da un file di testo in data/mappe (un carattere per
## tessera, vedi Tiles.SIMBOLI). Gli Astri selvatici vagano nell'erba alta.
## Ci si muove con la croce direzionale, toccando un punto o con le frecce.

signal incontro(gruppo: GruppoSelvatico)

const MAPPA := "res://data/mappe/kyanea.txt"
const T := Tiles.T
const GRUPPI_MAX := 7
const PASSO := 0.2          # secondi per casella
const AITHER_MAX := 5
## Zoom della telecamera: 480x270 / 1,5 = 320x180 pixel di mondo visibili,
## come uno schermo da console portatile. L'interfaccia resta a 480x270.
const ZOOM := 1.5

var LARGHEZZA := 0
var ALTEZZA := 0
var PARTENZA := Vector2i(1, 1)

var mappa: TileMapLayer
var astar := AStarGrid2D.new()
var giocatore: Node2D
var cella := Vector2i.ZERO
var gruppi: Array = []
var aither_sulla_mappa: Dictionary = {}   # cella -> nodo
var raggiungibili: Array = []

var _percorso: Array = []
var _in_movimento := false
var _bloccato := false
var _hud: CanvasLayer
var _avviso: Label
var _conta: Label
var _tempo_spawn := 0.0
var _dpad := Vector2i.ZERO
var _croce: Control
var _bottone_squadra: Button


func _ready() -> void:
	mappa = TileMapLayer.new()
	mappa.tile_set = Tiles.crea_tileset()
	add_child(mappa)
	_genera()
	cella = PARTENZA
	_prepara_astar()
	_crea_giocatore()
	_crea_hud()
	for i in GRUPPI_MAX:
		_genera_gruppo()
	for i in AITHER_MAX:
		_genera_aither()
	avviso("Benvenuto a Kyanea. Muoviti con la croce, toccando la mappa, con WASD o con il controller. Gli Astri selvatici vagano nell'erba alta e sulla spiaggia.")
	Comandi.dispositivo_cambiato.connect(func(_d): aggiorna_hud())


# ---------------------------------------------------------------- mappa

func _genera() -> void:
	var righe := FileAccess.get_file_as_string(MAPPA).strip_edges().split("\n")
	ALTEZZA = righe.size()
	for y in righe.size():
		var riga: String = righe[y].strip_edges(false, true)
		LARGHEZZA = maxi(LARGHEZZA, riga.length())
		for x in riga.length():
			var ch := riga[x]
			if ch == "P":
				PARTENZA = Vector2i(x, y)
			_imposta(Vector2i(x, y), Tiles.SIMBOLI.get(ch, Tiles.ERBA))


func _imposta(c: Vector2i, t: int) -> void:
	mappa.set_cell(c, 0, Tiles.coordinate(t))


func tipo(c: Vector2i) -> int:
	if c.x < 0 or c.y < 0 or c.x >= LARGHEZZA or c.y >= ALTEZZA:
		return Tiles.CIPRESSO
	return Tiles.da_coordinate(mappa.get_cell_atlas_coords(c))


func calpestabile(c: Vector2i) -> bool:
	return Tiles.CALPESTABILI.has(tipo(c))


func _prepara_astar() -> void:
	astar.region = Rect2i(0, 0, LARGHEZZA, ALTEZZA)
	astar.cell_size = Vector2(T, T)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for y in ALTEZZA:
		for x in LARGHEZZA:
			astar.set_point_solid(Vector2i(x, y), not calpestabile(Vector2i(x, y)))
	# Solo le celle raggiungibili dalla partenza ospitano Astri.
	var visti := {PARTENZA: true}
	var coda := [PARTENZA]
	while not coda.is_empty():
		var c: Vector2i = coda.pop_front()
		raggiungibili.append(c)
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if not visti.has(n) and calpestabile(n):
				visti[n] = true
				coda.append(n)


func centro(c: Vector2i) -> Vector2:
	return Vector2(c) * T + Vector2(T, T) * 0.5


# ---------------------------------------------------------------- giocatore

func _crea_giocatore() -> void:
	giocatore = Node2D.new()
	giocatore.set_script(preload("res://scripts/mondo/giocatore.gd"))
	giocatore.position = centro(cella)
	giocatore.z_index = 2
	add_child(giocatore)
	var cam := Camera2D.new()
	cam.zoom = Vector2(ZOOM, ZOOM)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = LARGHEZZA * T
	cam.limit_bottom = ALTEZZA * T
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 10.0
	giocatore.add_child(cam)


func _unhandled_input(event: InputEvent) -> void:
	if _bloccato:
		return
	if event.is_action_pressed("menu"):
		_apri_squadra()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var destinazione := Vector2i((get_global_mouse_position() / T).floor())
		if calpestabile(destinazione):
			var p := astar.get_id_path(cella, destinazione)
			if p.size() > 1:
				_percorso = Array(p).slice(1)


func _process(delta: float) -> void:
	if _bloccato:
		return
	_tempo_spawn += delta
	if _tempo_spawn > 6.0:
		_tempo_spawn = 0.0
		if gruppi.size() < GRUPPI_MAX:
			_genera_gruppo()
		if aither_sulla_mappa.size() < AITHER_MAX:
			_genera_aither()
	if _in_movimento:
		return
	var d := _dpad
	var tasti := Comandi.direzione()
	if tasti != Vector2i.ZERO:
		d = tasti
	if d != Vector2i.ZERO:
		_percorso = [cella + d]
	if _percorso.is_empty():
		giocatore.cammina(false)
		return
	var prossima: Vector2i = _percorso.pop_front()
	giocatore.guarda(prossima - cella)
	if calpestabile(prossima):
		_muovi(prossima)
	else:
		_percorso.clear()
		giocatore.cammina(false)
		if tipo(prossima) == Tiles.PORTA:
			avviso("La porta è chiusa. Più avanti qui abiteranno gli abitanti di Kyanea.")


func _muovi(c: Vector2i) -> void:
	_in_movimento = true
	giocatore.cammina(true)
	cella = c
	var tw := create_tween()
	tw.tween_property(giocatore, "position", centro(c), PASSO)
	await tw.finished
	_in_movimento = false
	if tipo(cella) == Tiles.ALTARE:
		Gioco.cura_tutti()
		avviso("L'altare del santuario ti ristora: i tuoi Astri recuperano il Vigore. Qui puoi cambiare le mosse dalla Squadra.")
	if aither_sulla_mappa.has(cella):
		aither_sulla_mappa[cella].queue_free()
		aither_sulla_mappa.erase(cella)
		Gioco.aither += 1
		avviso("Hai trovato 1 %s. Ne hai %d." % [Termini.CONSUMABILE_CATTURA, Gioco.aither])
	_controlla_incontri()


func _controlla_incontri() -> void:
	if _bloccato:
		return
	for g in gruppi:
		if g.cella == cella:
			_percorso.clear()
			incontro.emit(g)
			return


# ---------------------------------------------------------------- selvatici

func _genera_gruppo() -> void:
	var candidate := raggiungibili.filter(func(c): return absi(c.x - cella.x) + absi(c.y - cella.y) > 6 and zona_selvaggia(c))
	if candidate.is_empty():
		return
	var pos: Vector2i = candidate.pick_random()
	var specie := Db.specie()
	var prima: String = specie.pick_random()
	# Il Delfino vive sulla spiaggia.
	if tipo(pos) == Tiles.SABBIA:
		prima = "delfino"
	elif prima == "delfino" and randf() < 0.7:
		prima = specie.pick_random()
	var r := randf()
	var forma := 2 if r < 0.04 else (1 if r < 0.2 else 0)
	var membri: Array = [Astro.crea(prima, forma)]
	if Gioco.squadra.size() >= 2 and randf() < 0.5:
		membri.append(Astro.crea(specie.pick_random(), 0))
	var g := GruppoSelvatico.new()
	g.mondo = self
	g.membri = membri
	g.cella = pos
	g.position = centro(pos)
	g.z_index = 1
	add_child(g)
	gruppi.append(g)


## Dove possono stare gli Astri selvatici: erba alta e (per il Delfino) sabbia.
func zona_selvaggia(c: Vector2i) -> bool:
	return Tiles.ZONE_SELVAGGE.has(tipo(c)) or tipo(c) == Tiles.SABBIA


func _genera_aither() -> void:
	var candidate := raggiungibili.filter(func(c): return c != cella and not aither_sulla_mappa.has(c) and tipo(c) != Tiles.ALTARE)
	if candidate.is_empty():
		return
	var c: Vector2i = candidate.pick_random()
	var n := Node2D.new()
	n.set_script(preload("res://scripts/mondo/aither.gd"))
	n.position = centro(c)
	add_child(n)
	aither_sulla_mappa[c] = n


func rimuovi_gruppo(g: GruppoSelvatico) -> void:
	gruppi.erase(g)
	g.queue_free()


func gruppo_mosso(g: GruppoSelvatico) -> void:
	if g.cella == cella and not _in_movimento:
		incontro.emit(g)


func blocca(si: bool) -> void:
	_bloccato = si
	_dpad = Vector2i.ZERO
	_hud.visible = not si
	for g in gruppi:
		g.set_process(not si)
	if si:
		_percorso.clear()


func torna_al_santuario() -> void:
	cella = PARTENZA
	giocatore.position = centro(cella)
	Gioco.cura_tutti()
	avviso("Ti risvegli a Kyanea: i tuoi Astri sono di nuovo in forze.")


# ---------------------------------------------------------------- HUD

func _crea_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 5
	add_child(_hud)
	_conta = Label.new()
	_conta.position = Vector2(6, 4)
	_conta.add_theme_font_size_override("font_size", 9)
	_conta.add_theme_color_override("font_outline_color", Color.BLACK)
	_conta.add_theme_constant_override("outline_size", 3)
	_hud.add_child(_conta)
	var squadra := Button.new()
	squadra.text = "Squadra"
	_bottone_squadra = squadra
	squadra.position = Vector2(390, 4)
	squadra.size = Vector2(84, 20)
	squadra.focus_mode = Control.FOCUS_NONE
	squadra.pressed.connect(_apri_squadra)
	_hud.add_child(squadra)
	_crea_croce()
	_avviso = Label.new()
	_avviso.position = Vector2(86, 236)
	_avviso.autowrap_mode = TextServer.AUTOWRAP_WORD
	_avviso.add_theme_font_size_override("font_size", 9)
	_avviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_avviso.add_theme_constant_override("outline_size", 3)
	_avviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_avviso)
	_avviso.size = Vector2(388, 30)
	aggiorna_hud()


## Croce direzionale per il telefono: tieni premuto per camminare.
func _crea_croce() -> void:
	_croce = Control.new()
	_croce.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_croce)
	_croce.visible = Comandi.dispositivo == Comandi.TOCCO
	Comandi.dispositivo_cambiato.connect(func(d): _croce.visible = d == Comandi.TOCCO)
	var centro_croce := Vector2(40, 228)
	var frecce := {Vector2i.UP: "▲", Vector2i.DOWN: "▼", Vector2i.LEFT: "◀", Vector2i.RIGHT: "▶"}
	for d in frecce:
		var b := Button.new()
		b.text = frecce[d]
		b.focus_mode = Control.FOCUS_NONE
		b.size = Vector2(24, 24)
		b.position = centro_croce + Vector2(d) * 24 - Vector2(12, 12)
		b.modulate = Color(1, 1, 1, 0.7)
		b.button_down.connect(func(): _dpad = d; _percorso.clear())
		b.button_up.connect(func(): if _dpad == d: _dpad = Vector2i.ZERO)
		_croce.add_child(b)


func aggiorna_hud() -> void:
	var tasto := Comandi.etichetta("menu")
	_bottone_squadra.text = "Squadra" + (" [%s]" % tasto if tasto != "" else "")
	var parti := []
	for a in Gioco.squadra:
		parti.append("%s %d/%d" % [a.nome(), a.vigore, a.vigore_max()])
	_conta.text = "%s: %d   Astrolabio %d/%d: %s" % [Termini.CONSUMABILE_CATTURA, Gioco.aither, Gioco.squadra.size(), Gioco.MAX_SQUADRA, ", ".join(parti)]


func avviso(testo: String) -> void:
	_avviso.text = testo
	_avviso.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(_avviso, "modulate:a", 0.0, 1.0)
	aggiorna_hud()


func _apri_squadra() -> void:
	if _bloccato:
		return
	blocca(true)
	var p := PannelloSquadra.new()
	p.al_santuario = tipo(cella) == Tiles.ALTARE
	add_child(p)
	await p.chiuso
	blocca(false)
	aggiorna_hud()
