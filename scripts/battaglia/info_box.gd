class_name InfoBox
extends Control
## Riquadro con nome, forma, Vigore, Psyche e stato di un Astro in campo.

var c: Combattente


func _init(combattente: Combattente) -> void:
	c = combattente
	size = Vector2(96, 30)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	if c == null:
		return
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	var titolo := "%s · %s" % [c.nome(), c.astro.nome_forma()]
	draw_string(font, Vector2(3, 8), titolo, HORIZONTAL_ALIGNMENT_LEFT, size.x - 4, 8, Color.WHITE)
	# Vigore
	var fv := float(c.vigore()) / float(c.vigore_max())
	var col := Color("#5ec46a") if fv > 0.5 else (Color("#e0c03a") if fv > 0.2 else Color("#e0533a"))
	draw_rect(Rect2(3, 11, 60, 4), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(3, 11, 60 * fv, 4), col)
	draw_string(font, Vector2(65, 16), "%d/%d" % [c.vigore(), c.vigore_max()], HORIZONTAL_ALIGNMENT_LEFT, 32, 7, Color.WHITE)
	# Psyche
	var fp := float(c.psyche) / float(maxi(c.psyche_max(), 1))
	draw_rect(Rect2(3, 17, 60, 3), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(3, 17, 60 * fp, 3), Color("#b07be8"))
	draw_string(font, Vector2(65, 22), "%dΨ" % c.psyche, HORIZONTAL_ALIGNMENT_LEFT, 32, 7, Color("#d6b8f5"))
	# Stato
	var stato := c.descrizione_stato()
	if not c.giocatore:
		stato = ("Stelle %d/%d  " % [c.stelle_visibili, c.astro.stelle().size()]) + stato
	draw_string(font, Vector2(3, 29), stato, HORIZONTAL_ALIGNMENT_LEFT, size.x - 4, 7, Color("#f6d97a"))
