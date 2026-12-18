extends Node2D
## Il Mnemone (il protagonista), con la camminata in 4 direzioni.
##
## Se esiste assets/personaggi/protagonista.png viene usato quello:
## fotogrammi 32x32, 4 righe (giù, sinistra, destra, su) e 4 colonne
## (la camminata; la prima colonna è anche la posa da fermo).
## Altrimenti il foglio di animazione segnaposto viene disegnato in codice.

const PERCORSO_PNG := "res://assets/personaggi/protagonista.png"
const LATO := 32
const DIREZIONI := ["giu", "sinistra", "destra", "su"]
const FOTOGRAMMI := 4

var direzione := Vector2i.DOWN
var sprite: AnimatedSprite2D


func _ready() -> void:
	var tex: Texture2D
	if ResourceLoader.exists(PERCORSO_PNG):
		tex = load(PERCORSO_PNG)
	else:
		tex = ImageTexture.create_from_image(foglio_segnaposto())
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for r in DIREZIONI.size():
		for tipo in ["fermo_", "cammina_"]:
			var nome: String = tipo + DIREZIONI[r]
			frames.add_animation(nome)
			frames.set_animation_speed(nome, 8.0)
			frames.set_animation_loop(nome, true)
			var colonne := 1 if tipo == "fermo_" else FOTOGRAMMI
			for c in colonne:
				var at := AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(c * LATO, r * LATO, LATO, LATO)
				frames.add_frame(nome, at)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	# I piedi poggiano al centro della casella.
	sprite.offset = Vector2(0, -LATO / 2.0 + 5)
	add_child(sprite)
	sprite.play("fermo_giu")


func _nome_direzione() -> String:
	match direzione:
		Vector2i.LEFT: return "sinistra"
		Vector2i.RIGHT: return "destra"
		Vector2i.UP: return "su"
	return "giu"


func guarda(d: Vector2i) -> void:
	if d != Vector2i.ZERO:
		direzione = d


func cammina(si: bool) -> void:
	var nome := ("cammina_" if si else "fermo_") + _nome_direzione()
	if sprite.animation != nome:
		sprite.play(nome)


## Foglio di animazione segnaposto: un giovane in chitone bianco con
## mantello blu e un astrolabio di bronzo alla cintura.
static func foglio_segnaposto() -> Image:
	var img := Image.create(LATO * FOTOGRAMMI, LATO * 4, false, Image.FORMAT_RGBA8)
	var pelle := Color("#d9a877")
	var capelli := Color("#3a2a1a")
	var chitone := Color("#f4efe4")
	var chitone_ombra := Color("#d6cfbf")
	var mantello := Color("#2f62b0")
	var bronzo := Color("#b08a3c")
	var sandali := Color("#6b4a2f")
	var contorno := Color("#2a2030")
	for r in 4:
		for f in FOTOGRAMMI:
			var o := Vector2i(f * LATO, r * LATO)
			var passo := 0
			if f == 1: passo = 1
			elif f == 3: passo = -1
			var rimbalzo := 1 if f % 2 == 1 else 0
			var cx := 16
			var base := 27   # piedi
			# ombra
			_r(img, o, cx - 5, base, 10, 2, Color(0, 0, 0, 0.25))
			# gambe
			if r == 0 or r == 3:
				_r(img, o, cx - 3, base - 5 + (1 if passo > 0 else 0), 2, 5 - (1 if passo > 0 else 0), pelle)
				_r(img, o, cx + 1, base - 5 + (1 if passo < 0 else 0), 2, 5 - (1 if passo < 0 else 0), pelle)
				_r(img, o, cx - 3, base - 1, 2, 1, sandali)
				_r(img, o, cx + 1, base - 1, 2, 1, sandali)
			else:
				_r(img, o, cx - 1 + passo * 2, base - 5, 2, 5, pelle)
				_r(img, o, cx - 1 - passo * 2, base - 5, 2, 5, pelle.darkened(0.15))
				_r(img, o, cx - 1 + passo * 2, base - 1, 2, 1, sandali)
			var y0 := base - 15 - rimbalzo
			# mantello dietro
			if r == 3:
				_r(img, o, cx - 5, y0 + 1, 10, 9, mantello)
			elif r == 1:
				_r(img, o, cx + 2, y0 + 1, 3, 9, mantello)
			elif r == 2:
				_r(img, o, cx - 5, y0 + 1, 3, 9, mantello)
			# chitone
			_r(img, o, cx - 4, y0, 8, 10, chitone)
			_r(img, o, cx - 4, y0 + 8, 8, 2, chitone_ombra)
			_r(img, o, cx - 4, y0 + 4, 8, 1, mantello)   # cintura
			if r != 3:
				_r(img, o, cx - 1, y0 + 5, 2, 2, bronzo)     # astrolabio
			# braccia
			_r(img, o, cx - 5, y0 + 1 + (passo if r == 0 else 0), 1, 5, pelle)
			_r(img, o, cx + 4, y0 + 1 - (passo if r == 0 else 0), 1, 5, pelle)
			# testa
			var ty := y0 - 7
			_r(img, o, cx - 3, ty, 6, 7, pelle)
			_r(img, o, cx - 4, ty - 1, 8, 3, capelli)
			if r == 3:
				_r(img, o, cx - 3, ty, 6, 6, capelli)
			elif r == 1:
				_r(img, o, cx, ty, 3, 5, capelli)
				_r(img, o, cx - 3, ty + 3, 1, 1, contorno)
			elif r == 2:
				_r(img, o, cx - 3, ty, 3, 5, capelli)
				_r(img, o, cx + 2, ty + 3, 1, 1, contorno)
			else:
				_r(img, o, cx - 4, ty, 1, 4, capelli)
				_r(img, o, cx + 3, ty, 1, 4, capelli)
				_r(img, o, cx - 2, ty + 3, 1, 1, contorno)
				_r(img, o, cx + 1, ty + 3, 1, 1, contorno)
			# alloro
			_r(img, o, cx - 4, ty - 1, 8, 1, Color("#6f9e45"))
	return img


static func _r(img: Image, o: Vector2i, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(y, y + h):
		for i in range(x, x + w):
			if i >= 0 and j >= 0 and i < LATO and j < LATO:
				var p := o + Vector2i(i, j)
				img.set_pixel(p.x, p.y, img.get_pixel(p.x, p.y).blend(c) if c.a < 1.0 else c)
