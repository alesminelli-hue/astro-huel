extends Node2D
## Un frammento di Aither sulla mappa: camminaci sopra per raccoglierlo.

var _t := randf() * TAU


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var y := sin(_t * 3.0) * 1.5 - 2.0
	var c := Color("#9fe8ff")
	draw_circle(Vector2(0, 5), 3, Color(0, 0, 0, 0.25))
	draw_colored_polygon(PackedVector2Array([Vector2(0, y - 6), Vector2(4, y), Vector2(0, y + 5), Vector2(-4, y)]), c)
	draw_colored_polygon(PackedVector2Array([Vector2(0, y - 6), Vector2(4, y), Vector2(0, y)]), Color.WHITE)
	draw_circle(Vector2(0, y), 7 + sin(_t * 5.0), Color(c, 0.15))
