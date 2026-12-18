class_name AstroSprite
extends Control
## Grafica segnaposto di un Astro: una sagoma del colore dell'elemento con
## sopra le stelle della sua costellazione. Da sostituire con la pixel art.

signal premuto(sprite: AstroSprite)

const COLORE_STELLA := Color("#f6d97a")   # colore riservato alle stelle

var astro: Astro
var stelle_visibili: int = -1      # -1 = tutte
var specchiato := false            # true = guarda a sinistra
var evidenziato := false
var selezionabile := false
var puntato := false               # scelto col cursore (tastiera o controller)
var dati_extra = null              # per chi lo usa (es. il Combattente)
var _t := 0.0


func _init(a: Astro = null, dimensione: Vector2 = Vector2(64, 64)) -> void:
	astro = a
	custom_minimum_size = dimensione
	size = dimensione
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(delta: float) -> void:
	_t += delta
	if evidenziato or selezionabile or (astro != null and astro.forma == 2):
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		premuto.emit(self)
		accept_event()


func _draw() -> void:
	if astro == null:
		return
	var s := size
	var c := colore_forma()
	var scuro := c.darkened(0.55)
	var centro := s * Vector2(0.5, 0.58)
	var r := s * Vector2(0.38, 0.30)

	_disegna_aura(centro, r)
	if selezionabile:
		var a := 0.45 + 0.35 * sin(_t * 6.0)
		draw_arc(centro, s.x * 0.48, 0, TAU, 32, Color(1, 1, 1, a), 2.0)
	if puntato:
		var y := 2.0 + 2.0 * sin(_t * 8.0)
		draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.5 - 5, y), Vector2(s.x * 0.5 + 5, y), Vector2(s.x * 0.5, y + 6)]), COLORE_STELLA)
	if evidenziato:
		draw_arc(centro + Vector2(0, s.y * 0.34), s.x * 0.3, PI * 0.1, PI * 0.9, 16, COLORE_STELLA, 2.0)

	# Ombra
	draw_set_transform(centro + Vector2(0, r.y + s.y * 0.06), 0, Vector2(1, 0.25))
	draw_circle(Vector2.ZERO, r.x, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)

	# Segnaposto: una sfera del colore dell'elemento con dentro la
	# costellazione. Verrà sostituita dallo sprite vero dell'Astro.
	var raggio := minf(s.x, s.y) * 0.36
	var c_sfera := centro + Vector2(0, -s.y * 0.04)
	draw_circle(c_sfera, raggio, scuro)
	draw_circle(c_sfera, raggio - 1.0, c)
	draw_circle(c_sfera + Vector2(raggio * 0.12, raggio * 0.15), raggio * 0.78, c.darkened(0.12))
	draw_circle(c_sfera - Vector2(raggio * 0.05, raggio * 0.05), raggio * 0.72, c)
	draw_circle(c_sfera - Vector2(raggio * 0.4, raggio * 0.45), raggio * 0.18, Color(1, 1, 1, 0.45))
	draw_arc(c_sfera, raggio - 1.0, 0, TAU, 32, scuro, 1.2)
	var lato := raggio * 1.3
	_disegna_costellazione(Rect2(c_sfera - Vector2(lato, lato) * 0.5, Vector2(lato, lato)))


func _disegna_costellazione(area: Rect2) -> void:
	var stelle := astro.stelle()
	var visibili := stelle.size() if stelle_visibili < 0 else stelle_visibili
	var punti := []
	for st in stelle:
		var x: float = st[0]
		if specchiato:
			x = 1.0 - x
		punti.append(area.position + Vector2(x, st[1]) * area.size)
	var percorso := astro.tracciato()
	if visibili >= stelle.size():
		for i in range(percorso.size() - 1):
			draw_line(punti[percorso[i]], punti[percorso[i + 1]], Color(COLORE_STELLA, 0.45), 1.0)
	var piccolo := size.x < 40
	for i in stelle.size():
		var grandezza: float = stelle[i][2]
		if i < visibili:
			var raggio := (0.6 + grandezza * 0.35) * (0.6 if piccolo else 1.0)
			draw_circle(punti[i], raggio + 1.0, Color(COLORE_STELLA, 0.3))
			draw_circle(punti[i], raggio, COLORE_STELLA)
		elif not piccolo:
			draw_circle(punti[i], 0.8, Color(0, 0, 0, 0.35))


## Ascesa e Alpha usano lo stesso sprite della Base: cambiano solo
## l'aura e i colori, calcolati in gioco.
func colore_forma() -> Color:
	var c := astro.colore()
	match astro.forma:
		1:
			return c.lightened(0.12)
		2:
			return Color.from_hsv(c.h, minf(c.s * 1.15, 1.0), minf(c.v * 1.25, 1.0)).lightened(0.15)
	return c


func _disegna_aura(centro: Vector2, r: Vector2) -> void:
	if astro.forma == 0:
		return
	var c := astro.colore().lightened(0.4)
	if astro.forma == 1:
		# Ascesa: aura tenue e ferma
		for i in 3:
			draw_circle(centro, r.x * (1.15 + i * 0.12), Color(c, 0.10))
	else:
		# Alpha: aura grande e pulsante, con la stella alfa che brilla
		var p := 0.5 + 0.5 * sin(_t * 4.0)
		for i in 4:
			draw_circle(centro, r.x * (1.2 + i * 0.16 + p * 0.1), Color(c, 0.10 + 0.05 * p))
		var raggi := 8
		for i in raggi:
			var ang := TAU * i / raggi + _t * 0.6
			draw_line(centro + Vector2(cos(ang), sin(ang)) * r.x * 1.05, centro + Vector2(cos(ang), sin(ang)) * r.x * (1.45 + 0.15 * p), Color(COLORE_STELLA, 0.35), 1.0)


func _poligono(p: Array, colore: Color, bordo: Color) -> void:
	var pv := PackedVector2Array(p)
	draw_colored_polygon(pv, colore)
	pv.append(pv[0])
	draw_polyline(pv, bordo, 1.0)


func lampeggia(colore: Color = Color(3, 3, 3)) -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate", colore, 0.07)
	tw.tween_property(self, "modulate", Color.WHITE, 0.07)
	tw.tween_property(self, "modulate", colore, 0.07)
	tw.tween_property(self, "modulate", Color.WHITE, 0.1)


func scuoti() -> void:
	var p := position
	var tw := create_tween()
	for i in 4:
		tw.tween_property(self, "position", p + Vector2(3 if i % 2 == 0 else -3, 0), 0.04)
	tw.tween_property(self, "position", p, 0.04)
