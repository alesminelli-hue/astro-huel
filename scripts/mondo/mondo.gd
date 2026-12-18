class_name Mondo
extends Node2D
## La zona selvaggia: una mappa a tile con il giocatore e gli Astri selvatici
## visibili che vagano. Tocca un punto per camminarci (o usa le frecce).
## Toccare un gruppo di Astri selvatici avvia la battaglia.

signal incontro(gruppo: GruppoSelvatico)

const LARGHEZZA := 56
const ALTEZZA := 36
const T := Tiles.T
const PARTENZA := Vector2i(8, 8)
const GRUPPI_MAX := 8
const PASSO := 0.14
const AITHER_MAX := 6

var mappa: TileMapLayer
var astar := AStarGrid2D.new()
var giocatore: Node2D
var cella := PARTENZA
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


func _ready() -> void:
	mappa = TileMapLayer.new()
	mappa.tile_set = Tiles.crea_tileset()
	add_child(mappa)
	_genera()
	_prepara_astar()
	_crea_giocatore()
	_crea_hud()
	for i in GRUPPI_MAX:
		_genera_gruppo()
	for i in AITHER_MAX:
		_genera_aither()
	avviso("Tocca un punto della mappa per camminare. Gli Astri selvatici vagano liberi: avvicinati per sfidarli.")


# ---------------------------------------------------------------- mappa

func _genera() -> void:
	var rumore := FastNoiseLite.new()
	rumore.seed = 2026
	rumore.frequency = 0.09
	var rumore2 := FastNoiseLite.new()
	rumore2.seed = 88
	rumore2.frequency = 0.2
	for y in ALTEZZA:
		for x in LARGHEZZA:
			var v := rumore.get_noise_2d(x, y)
			var w := rumore2.get_noise_2d(x, y)
			var t := Tiles.ERBA
			if x == 0 or y == 0 or x == LARGHEZZA - 1 or y == ALTEZZA - 1:
				t = Tiles.ALBERO
			elif v < -0.32:
				t = Tiles.ACQUA
			elif v < -0.22:
				t = Tiles.SABBIA
			elif v > 0.34:
				t = Tiles.ALBERO
			elif w > 0.55:
				t = Tiles.ROCCIA
			elif w < -0.45:
				t = Tiles.FIORI
			_imposta(Vector2i(x, y), t)
	# Radura di partenza con il santuario e qualche colonna antica.
	for y in range(PARTENZA.y - 3, PARTENZA.y + 4):
		for x in range(PARTENZA.x - 4, PARTENZA.x + 5):
			_imposta(Vector2i(x, y), Tiles.ERBA)
	_imposta(PARTENZA + Vector2i(0, -2), Tiles.SANTUARIO)
	for dx in [-3, 3]:
		_imposta(PARTENZA + Vector2i(dx, -2), Tiles.COLONNA)


func _imposta(c: Vector2i, t: int) -> void:
	mappa.set_cell(c, 0, Vector2i(t, 0))


func tipo(c: Vector2i) -> int:
	if c.x < 0 or c.y < 0 or c.x >= LARGHEZZA or c.y >= ALTEZZA:
		return Tiles.ALBERO
	return mappa.get_cell_atlas_coords(c).x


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
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = LARGHEZZA * T
	cam.limit_bottom = ALTEZZA * T
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	giocatore.add_child(cam)


func _unhandled_input(event: InputEvent) -> void:
	if _bloccato:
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
	var d := Vector2i.ZERO
	if Input.is_action_pressed("ui_left"): d = Vector2i.LEFT
	elif Input.is_action_pressed("ui_right"): d = Vector2i.RIGHT
	elif Input.is_action_pressed("ui_up"): d = Vector2i.UP
	elif Input.is_action_pressed("ui_down"): d = Vector2i.DOWN
	if d != Vector2i.ZERO:
		_percorso = [cella + d]
	if not _percorso.is_empty():
		var prossima: Vector2i = _percorso.pop_front()
		if calpestabile(prossima):
			_muovi(prossima)
		else:
			_percorso.clear()


func _muovi(c: Vector2i) -> void:
	_in_movimento = true
	giocatore.guarda(c - cella)
	cella = c
	var tw := create_tween()
	tw.tween_property(giocatore, "position", centro(c), PASSO)
	await tw.finished
	_in_movimento = false
	if tipo(cella) == Tiles.SANTUARIO:
		Gioco.cura_tutti()
		avviso("Il santuario ti ristora: tutti i tuoi Astri recuperano il Vigore. Qui puoi cambiare le mosse dalla Squadra.")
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
	var candidate := raggiungibili.filter(func(c): return absi(c.x - cella.x) + absi(c.y - cella.y) > 7 and tipo(c) != Tiles.SANTUARIO)
	if candidate.is_empty():
		return
	var pos: Vector2i = candidate.pick_random()
	var specie := Db.specie()
	var prima: String = specie.pick_random()
	# Il Delfino preferisce la riva del mare.
	if tipo(pos) == Tiles.SABBIA and randf() < 0.6:
		prima = "delfino"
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


func _genera_aither() -> void:
	var candidate := raggiungibili.filter(func(c): return c != cella and not aither_sulla_mappa.has(c) and tipo(c) != Tiles.SANTUARIO)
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
	_hud.visible = not si
	for g in gruppi:
		g.set_process(not si)
	if si:
		_percorso.clear()


func torna_al_santuario() -> void:
	cella = PARTENZA
	giocatore.position = centro(cella)
	Gioco.cura_tutti()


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
	squadra.position = Vector2(410, 4)
	squadra.size = Vector2(64, 20)
	squadra.focus_mode = Control.FOCUS_NONE
	squadra.pressed.connect(_apri_squadra)
	_hud.add_child(squadra)
	_avviso = Label.new()
	_avviso.position = Vector2(6, 236)
	_avviso.autowrap_mode = TextServer.AUTOWRAP_WORD
	_avviso.add_theme_font_size_override("font_size", 9)
	_avviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_avviso.add_theme_constant_override("outline_size", 3)
	_avviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_avviso)
	_avviso.size = Vector2(468, 30)
	aggiorna_hud()


func aggiorna_hud() -> void:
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
	p.al_santuario = tipo(cella) == Tiles.SANTUARIO
	add_child(p)
	await p.chiuso
	blocca(false)
	aggiorna_hud()
