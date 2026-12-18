class_name Tiles
extends RefCounted
## Crea un TileSet segnaposto disegnando i tile 16x16 in codice.
## Quando avrai la pixel art vera, basta sostituire l'immagine dell'atlante
## mantenendo lo stesso ordine dei tile.

const T := 16
enum { ERBA, FIORI, SABBIA, ACQUA, ALBERO, ROCCIA, SANTUARIO, COLONNA }
const CALPESTABILI := [ERBA, FIORI, SABBIA, SANTUARIO]
const NUMERO := 8


static func crea_tileset() -> TileSet:
	var img := Image.create(T * NUMERO, T, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_erba(img, ERBA, rng, false)
	_erba(img, FIORI, rng, true)
	_sabbia(img, SABBIA, rng)
	_acqua(img, ACQUA, rng)
	_albero(img, ALBERO, rng)
	_roccia(img, ROCCIA, rng)
	_santuario(img, SANTUARIO)
	_colonna(img, COLONNA, rng)

	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	var src := TileSetAtlasSource.new()
	src.texture = ImageTexture.create_from_image(img)
	src.texture_region_size = Vector2i(T, T)
	for i in NUMERO:
		src.create_tile(Vector2i(i, 0))
	ts.add_source(src, 0)
	return ts


static func _rett(img: Image, tile: int, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(tile * T + x, y, w, h), c)


static func _px(img: Image, tile: int, x: int, y: int, c: Color) -> void:
	if x >= 0 and x < T and y >= 0 and y < T:
		img.set_pixel(tile * T + x, y, c)


static func _erba(img: Image, tile: int, rng: RandomNumberGenerator, fiori: bool) -> void:
	_rett(img, tile, 0, 0, T, T, Color("#5d8a3a"))
	for i in 14:
		_px(img, tile, rng.randi_range(0, 15), rng.randi_range(0, 15), Color("#7aa84a"))
		_px(img, tile, rng.randi_range(0, 15), rng.randi_range(0, 15), Color("#4a7230"))
	if fiori:
		for i in 4:
			var x := rng.randi_range(1, 14)
			var y := rng.randi_range(1, 14)
			var c: Color = [Color("#f2e2a0"), Color("#e06a5a"), Color("#b8a0e8")][i % 3]
			_px(img, tile, x, y, c)
			_px(img, tile, x + 1, y, c.darkened(0.2))


static func _sabbia(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_rett(img, tile, 0, 0, T, T, Color("#e2cc94"))
	for i in 12:
		_px(img, tile, rng.randi_range(0, 15), rng.randi_range(0, 15), Color("#cdb47a"))


static func _acqua(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_rett(img, tile, 0, 0, T, T, Color("#2f6db0"))
	for i in 3:
		var y := rng.randi_range(2, 13)
		var x := rng.randi_range(0, 10)
		_rett(img, tile, x, y, 4, 1, Color("#6aa6e0"))


static func _albero(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	# Un ulivo
	_erba(img, tile, rng, false)
	_rett(img, tile, 7, 10, 2, 5, Color("#6b4a2a"))
	_rett(img, tile, 2, 2, 12, 9, Color("#4f6b3a"))
	_rett(img, tile, 4, 1, 8, 1, Color("#4f6b3a"))
	for i in 10:
		_px(img, tile, rng.randi_range(3, 12), rng.randi_range(2, 9), Color("#8aa070"))
	_rett(img, tile, 3, 11, 10, 1, Color(0, 0, 0, 0.25))


static func _roccia(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_erba(img, tile, rng, false)
	_rett(img, tile, 2, 5, 12, 9, Color("#8d8a86"))
	_rett(img, tile, 3, 4, 9, 2, Color("#a9a6a0"))
	_rett(img, tile, 2, 13, 12, 1, Color("#5e5b58"))


static func _santuario(img: Image, tile: int) -> void:
	# Un altare di marmo con la fiamma
	_rett(img, tile, 0, 0, T, T, Color("#e8dcc4"))
	_rett(img, tile, 0, 0, T, 1, Color("#c9b994"))
	_rett(img, tile, 0, 0, 1, T, Color("#c9b994"))
	_rett(img, tile, 4, 6, 8, 7, Color("#f4eee0"))
	_rett(img, tile, 3, 5, 10, 2, Color("#b08a3c"))
	_rett(img, tile, 6, 2, 4, 3, Color("#f6d97a"))
	_rett(img, tile, 7, 1, 2, 2, Color("#e0533a"))


static func _colonna(img: Image, tile: int, rng: RandomNumberGenerator) -> void:
	_erba(img, tile, rng, false)
	_rett(img, tile, 5, 1, 6, 2, Color("#f4eee0"))
	_rett(img, tile, 6, 3, 4, 10, Color("#e8dcc4"))
	_rett(img, tile, 7, 3, 1, 10, Color("#c9b994"))
	_rett(img, tile, 4, 13, 8, 2, Color("#d8ccb0"))
