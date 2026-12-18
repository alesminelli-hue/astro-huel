extends Node2D
## Il Mnemone (il giocatore), disegnato come segnaposto: chitone bianco,
## mantello blu e un piccolo astrolabio di bronzo.

var direzione := Vector2i.DOWN


func guarda(d: Vector2i) -> void:
	if d != Vector2i.ZERO:
		direzione = d
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(0, 6), 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 5, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-4, -2, 8, 8), Color("#2f4f9a"))      # mantello
	draw_rect(Rect2(-3, -2, 6, 7), Color("#f4eee0"))      # chitone
	draw_rect(Rect2(-3, -8, 6, 6), Color("#d9a877"))      # viso
	draw_rect(Rect2(-3, -9, 6, 2), Color("#3a2a1a"))      # capelli
	draw_rect(Rect2(-1, 1, 2, 2), Color("#b08a3c"))       # astrolabio
	var occhi := Vector2(direzione) * 1.5
	if direzione != Vector2i.UP:
		draw_rect(Rect2(-2 + occhi.x, -6, 1, 1), Color.BLACK)
		draw_rect(Rect2(1 + occhi.x, -6, 1, 1), Color.BLACK)
