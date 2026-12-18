class_name Tiles
extends RefCounted
## Il tileset del mondo: 16 tessere 16x16 in un atlante di 8 colonne x 2 righe.
##
## Se esiste assets/tileset/tileset_grecia.png (128x32 pixel, stesso ordine
## delle tessere qui sotto) viene usato quello. Altrimenti le tessere
## segnaposto vengono disegnate in codice con la palette mediterranea.
## Così, quando avrai il tileset di PixelLab, basta salvare il PNG lì.

const T := 16
const PERCORSO_PNG := "res://assets/tileset/tileset_grecia.png"
const COLONNE_ATLANTE := 8

enum {
	ERBA, ERBA_ALTA, FIORI, SENTIERO, SABBIA, MARE, MARE_PROFONDO, ULIVO,
	CIPRESSO, ROCCIA, MURO, TETTO, PORTA, COLONNA, MARMO, ALTARE,
}
const NUMERO := 16

## Il carattere usato nei file di data/mappe per ogni tessera.
const SIMBOLI := {
	".": ERBA, ",": ERBA_ALTA, "*": FIORI, "=": SENTIERO, ":": SABBIA,
	"~": MARE, "w": MARE_PROFONDO, "T": ULIVO, "C": CIPRESSO, "R": ROCCIA,
	"M": MURO, "r": TETTO, "D": PORTA, "I": COLONNA, "_": MARMO, "A": ALTARE,
	"P": SENTIERO,   # punto di partenza
}
const CALPESTABILI := [ERBA, ERBA_ALTA, FIORI, SENTIERO, SABBIA, MARMO, ALTARE]
## Dove vivono gli Astri selvatici: l'erba alta (e il Delfino sulla sabbia).
const ZONE_SELVAGGE := [ERBA_ALTA]

## Palette mediterranea
const P := {
	"erba": Color("#8fbf5a"), "erba_scura": Color("#6f9e45"), "erba_chiara": Color("#b2d77a"),
	"erba_alta": Color("#4f8f3e"), "erba_alta_scura": Color("#36702f"),
	"sentiero": Color("#dcbf8e"), "sentiero_scuro": Color("#c2a274"),
	"sabbia": Color("#f2e0ac"), "sabbia_scura": Color("#dcc58c"),
	"mare": Color("#3fb8c9"), "mare_chiaro": Color("#8fe0e6"), "mare_profondo": Color("#257fa6"),
	"ulivo": Color("#8aa676"), "ulivo_scuro": Color("#5f7d52"), "ulivo_chiaro": Color("#b9cfa4"),
	"tronco": Color("#6b4a2f"), "cipresso": Color("#2f5a3a"), "cipresso_chiaro": Color("#477a50"),
	"roccia": Color("#a8a39a"), "roccia_scura": Color("#7c776f"), "roccia_chiara": Color("#cdc8bd"),
	"muro": Color("#f4efe4"), "muro_ombra": Color("#d6cfbf"),
	"tetto": Color("#c8643c"), "tetto_scuro": Color("#9c4a2c"), "tetto_chiaro": Color("#e08a5c"),
	"porta": Color("#2f62b0"), "porta_scura": Color("#204680"),
	"marmo": Color("#ebe4d4"), "marmo_giunto": Color("#cfc6b2"),
	"bronzo": Color("#b08a3c"), "fiamma": Color("#f6a03a"), "ombra": Color(0, 0, 0, 0.22),
}


static func crea_tileset() -> TileSet:
	var texture: Texture2D
	if ResourceLoader.exists(PERCORSO_PNG):
		texture = load(PERCORSO_PNG)
	else:
		texture = ImageTexture.create_from_image(crea_immagine_segnaposto())
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	var src := TileSetAtlasSource.new()
	src.texture = texture
	src.texture_region_size = Vector2i(T, T)
	for i in NUMERO:
		src.create_tile(coordinate(i))
	ts.add_source(src, 0)
	return ts


static func coordinate(tile: int) -> Vector2i:
	return Vector2i(tile % COLONNE_ATLANTE, tile / COLONNE_ATLANTE)


static func da_coordinate(c: Vector2i) -> int:
	return c.y * COLONNE_ATLANTE + c.x


## Disegna l'atlante segnaposto. Puoi anche salvarlo come PNG e usarlo come
## base per ridisegnare le tessere a mano.
static func crea_immagine_segnaposto() -> Image:
	var img := Image.create(T * COLONNE_ATLANTE, T * 2, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_erba(img, ERBA, rng)
	_erba_alta(img, ERBA_ALTA, rng)
	_fiori(img, FIORI, rng)
	_sentiero(img, SENTIERO, rng)
	_sabbia(img, SABBIA, rng)
	_mare(img, MARE, rng, false)
	_mare(img, MARE_PROFONDO, rng, true)
	_ulivo(img, ULIVO, rng)
	_cipresso(img, CIPRESSO, rng)
	_roccia(img, ROCCIA, rng)
	_muro(img, MURO)
	_tetto(img, TETTO)
	_porta(img, PORTA)
	_colonna(img, COLONNA, rng)
	_marmo(img, MARMO)
	_altare(img, ALTARE)
	return img


# ---------------------------------------------------------------- disegno

static func _rett(img: Image, tile: int, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(maxi(y, 0), mini(y + h, T)):
		for i in range(maxi(x, 0), mini(x + w, T)):
			_px(img, tile, i, j, c)


static func _px(img: Image, tile: int, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= T or y >= T:
		return
	var o := coordinate(tile) * T
	if c.a < 1.0:
		c = img.get_pixel(o.x + x, o.y + y).blend(c)
	img.set_pixel(o.x + x, o.y + y, c)


static func _base_erba(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_rett(img, tile, 0, 0, T, T, P["erba"])
	for i in 10:
		var x := rng.randi_range(0, 15)
		var y := rng.randi_range(0, 14)
		_px(img, tile, x, y, P["erba_scura"])
		_px(img, tile, x, y + 1, P["erba_chiara"])


static func _erba(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_base_erba(img, tile, rng)


static func _erba_alta(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_rett(img, tile, 0, 0, T, T, P["erba_alta_scura"])
	# Ciuffi a "V" come l'erba alta dei giochi a tessere
	for cy: int in [2, 9]:
		for cx: int in [1, 9]:
			var ox := cx + (2 if cy == 9 else 0)
			for k in 4:
				_px(img, tile, ox + k, cy + 3 - k, P["erba_alta"])
				_px(img, tile, ox + 6 - k, cy + 3 - k, P["erba_alta"])
				_px(img, tile, ox + 3, cy + 4 - k, P["erba_chiara"])
			_rett(img, tile, ox, cy + 4, 7, 1, P["erba_alta_scura"].darkened(0.2))


static func _fiori(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_base_erba(img, tile, rng)
	var colori := [Color("#e8483a"), Color.WHITE, Color("#f2c94c"), Color("#e8483a")]
	var posti := [Vector2i(3, 3), Vector2i(11, 4), Vector2i(6, 10), Vector2i(12, 12)]
	for i in 4:
		var p: Vector2i = posti[i]
		var c: Color = colori[i]
		_px(img, tile, p.x, p.y - 1, c)
		_px(img, tile, p.x - 1, p.y, c)
		_px(img, tile, p.x + 1, p.y, c)
		_px(img, tile, p.x, p.y + 1, c)
		_px(img, tile, p.x, p.y, Color("#f6d97a"))


static func _sentiero(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_rett(img, tile, 0, 0, T, T, P["sentiero"])
	for i in 9:
		var x := rng.randi_range(0, 14)
		var y := rng.randi_range(0, 14)
		_rett(img, tile, x, y, 2, 1, P["sentiero_scuro"])
	_px(img, tile, rng.randi_range(2, 13), rng.randi_range(2, 13), P["roccia_chiara"])


static func _sabbia(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_rett(img, tile, 0, 0, T, T, P["sabbia"])
	for i in 14:
		_px(img, tile, rng.randi_range(0, 15), rng.randi_range(0, 15), P["sabbia_scura"])


static func _mare(img: Image, tile: int, rng: RandomNumberGenerator, profondo: bool) -> void:
	_rett(img, tile, 0, 0, T, T, P["mare_profondo"] if profondo else P["mare"])
	var onda: Color = P["mare"] if profondo else P["mare_chiaro"]
	for y: int in [3, 10]:
		var x := 2 if y == 3 else 8
		_rett(img, tile, x, y, 5, 1, onda)
		_px(img, tile, x - 1, y + 1, onda)
		_px(img, tile, x + 5, y + 1, onda)


static func _ulivo(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_base_erba(img, tile, rng)
	_rett(img, tile, 3, 13, 10, 2, P["ombra"])
	_rett(img, tile, 7, 9, 2, 5, P["tronco"])
	_px(img, tile, 6, 13, P["tronco"])
	_px(img, tile, 9, 12, P["tronco"])
	_rett(img, tile, 2, 2, 12, 8, P["ulivo_scuro"])
	_rett(img, tile, 3, 1, 10, 8, P["ulivo"])
	_rett(img, tile, 1, 4, 14, 4, P["ulivo"])
	for i in 12:
		_px(img, tile, rng.randi_range(2, 13), rng.randi_range(1, 7), P["ulivo_chiaro"])
	_rett(img, tile, 2, 8, 12, 1, P["ulivo_scuro"])


static func _cipresso(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_base_erba(img, tile, rng)
	_rett(img, tile, 4, 14, 8, 2, P["ombra"])
	_rett(img, tile, 7, 13, 2, 2, P["tronco"])
	for y in range(0, 13):
		var w := 2 + int(sin(PI * float(y) / 13.0) * 7.0)
		_rett(img, tile, 8 - w / 2, y, w, 1, P["cipresso"])
		if y % 3 == 1:
			_px(img, tile, 8 - w / 2 + 1, y, P["cipresso_chiaro"])


static func _roccia(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_base_erba(img, tile, rng)
	_rett(img, tile, 1, 13, 14, 2, P["ombra"])
	_rett(img, tile, 2, 5, 12, 9, P["roccia"])
	_rett(img, tile, 3, 3, 9, 3, P["roccia"])
	_rett(img, tile, 4, 3, 6, 2, P["roccia_chiara"])
	_rett(img, tile, 2, 12, 12, 2, P["roccia_scura"])
	_px(img, tile, 9, 8, P["roccia_scura"])
	_px(img, tile, 10, 9, P["roccia_scura"])


static func _muro(img: Image, tile: int) -> void:
	_rett(img, tile, 0, 0, T, T, P["muro"])
	_rett(img, tile, 0, 0, T, 2, P["muro_ombra"])
	_rett(img, tile, 0, 14, T, 2, P["muro_ombra"])
	# Finestrella blu
	_rett(img, tile, 5, 5, 6, 5, P["porta_scura"])
	_rett(img, tile, 6, 6, 4, 3, P["porta"])


static func _tetto(img: Image, tile: int) -> void:
	_rett(img, tile, 0, 0, T, T, P["tetto"])
	for y in [3, 7, 11, 15]:
		_rett(img, tile, 0, y, T, 1, P["tetto_scuro"])
	for y in [0, 4, 8, 12]:
		for x in [1, 5, 9, 13]:
			_px(img, tile, x + (2 if y % 8 == 4 else 0), y + 1, P["tetto_chiaro"])


static func _porta(img: Image, tile: int) -> void:
	_muro(img, tile)
	_rett(img, tile, 3, 2, 10, 14, P["porta_scura"])
	_rett(img, tile, 4, 3, 8, 13, P["porta"])
	_rett(img, tile, 7, 3, 1, 13, P["porta_scura"])
	_px(img, tile, 10, 9, P["bronzo"])


static func _colonna(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_marmo(img, tile)
	_rett(img, tile, 3, 14, 11, 2, P["ombra"])
	_rett(img, tile, 3, 0, 10, 2, P["muro"])
	_rett(img, tile, 4, 2, 8, 11, P["muro"])
	for x in [5, 7, 9]:
		_rett(img, tile, x, 2, 1, 11, P["muro_ombra"])
	_rett(img, tile, 3, 13, 10, 2, P["muro_ombra"])


static func _marmo(img: Image, tile: int) -> void:
	_rett(img, tile, 0, 0, T, T, P["marmo"])
	_rett(img, tile, 0, 7, T, 1, P["marmo_giunto"])
	_rett(img, tile, 0, 15, T, 1, P["marmo_giunto"])
	_rett(img, tile, 7, 0, 1, 7, P["marmo_giunto"])
	_rett(img, tile, 15, 8, 1, 7, P["marmo_giunto"])


static func _altare(img: Image, tile: int) -> void:
	_marmo(img, tile)
	_rett(img, tile, 2, 12, 12, 3, P["ombra"])
	_rett(img, tile, 3, 7, 10, 7, P["muro"])
	_rett(img, tile, 2, 6, 12, 2, P["bronzo"])
	_rett(img, tile, 3, 12, 10, 1, P["muro_ombra"])
	# Fiamma sacra
	_rett(img, tile, 6, 2, 4, 4, P["fiamma"])
	_rett(img, tile, 7, 1, 2, 3, Color("#f6d97a"))
	_px(img, tile, 7, 0, Color("#e8483a"))
