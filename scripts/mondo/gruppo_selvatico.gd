class_name GruppoSelvatico
extends Node2D
## Uno o due Astri selvatici visibili sulla mappa che vagano a caso.

var mondo
var membri: Array = []     # Array di Astro
var cella := Vector2i.ZERO
var _attesa := 0.0
var _t := 0.0


func _ready() -> void:
	_attesa = randf_range(0.6, 1.6)
	for i in membri.size():
		var s := AstroSprite.new(membri[i], Vector2(18, 18))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.position = Vector2(-9 + i * 7, -14 - i * 3)
		s.stelle_visibili = 2
		add_child(s)


func _process(delta: float) -> void:
	_t += delta
	position.y = mondo.centro(cella).y + sin(_t * 3.0) * 0.8
	_attesa -= delta
	if _attesa > 0:
		return
	_attesa = randf_range(0.7, 1.8)
	var dirs := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	dirs.shuffle()
	for d in dirs:
		var n: Vector2i = cella + d
		if mondo.calpestabile(n) and mondo.tipo(n) != Tiles.SANTUARIO and not _occupata(n):
			cella = n
			create_tween().tween_property(self, "position:x", mondo.centro(n).x, 0.25)
			mondo.gruppo_mosso(self)
			break


func _occupata(c: Vector2i) -> bool:
	for g in mondo.gruppi:
		if g != self and g.cella == c:
			return true
	return false
