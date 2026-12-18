class_name MenuIniziale
extends CanvasLayer
## Schermata iniziale: scegli il primo Astro.

signal scelto(specie: String)


func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color("#0d1026")
	fondo.size = Vector2(480, 270)
	add_child(fondo)
	var titolo := Label.new()
	titolo.text = "ASTRA HELLENIKA"
	titolo.position = Vector2(0, 18)
	titolo.size = Vector2(480, 24)
	titolo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titolo.add_theme_font_size_override("font_size", 20)
	titolo.add_theme_color_override("font_color", Color("#f6d97a"))
	fondo.add_child(titolo)
	var sotto := Label.new()
	sotto.text = "Prototipo. Le costellazioni sono cadute sulla terra.\nScegli il primo Astro da incidere sul tuo astrolabio."
	sotto.position = Vector2(0, 46)
	sotto.size = Vector2(480, 30)
	sotto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sotto.add_theme_font_size_override("font_size", 9)
	fondo.add_child(sotto)

	var specie := Db.specie()
	for i in specie.size():
		var a := Astro.crea(specie[i])
		var x := 18 + i * 114
		var s := AstroSprite.new(a, Vector2(72, 72))
		s.position = Vector2(x + 15, 84)
		s.premuto.connect(func(_s): scelto.emit(specie[i]))
		fondo.add_child(s)
		var b := Button.new()
		b.text = "%s\n%s · %s" % [a.nome(), Termini.ELEMENTI[a.elemento()], a.dati()["ruolo"]]
		b.position = Vector2(x, 162)
		b.size = Vector2(102, 30)
		b.add_theme_font_size_override("font_size", 8)
		b.focus_mode = Control.FOCUS_ALL
		b.clip_text = true
		if i == 0 and Comandi.con_tasti():
			b.call_deferred("grab_focus")
		b.pressed.connect(func(): scelto.emit(specie[i]))
		fondo.add_child(b)
		var d := Label.new()
		d.text = a.dati()["descrizione"]
		d.position = Vector2(x, 196)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD
		d.add_theme_font_size_override("font_size", 7)
		d.modulate = Color(1, 1, 1, 0.75)
		fondo.add_child(d)
		d.size = Vector2(102, 70)
