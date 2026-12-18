extends Node
## Carica i dati di gioco da data/*.json (libreria delle mosse e Astri).

var mosse: Dictionary = {}
var astri: Dictionary = {}


func _ready() -> void:
	mosse = _carica("res://data/mosse.json")
	astri = _carica("res://data/astri.json")
	_controlla()


func _carica(percorso: String) -> Dictionary:
	var testo := FileAccess.get_file_as_string(percorso)
	var dati = JSON.parse_string(testo)
	if typeof(dati) != TYPE_DICTIONARY:
		push_error("Impossibile leggere %s" % percorso)
		return {}
	dati.erase("_info")
	return dati


func _controlla() -> void:
	for id in astri:
		var a: Dictionary = astri[id]
		var tutte: Array = a["mosse_iniziali"] + a["apprendibili"] + [a["firma"]]
		for id_mossa in a["mosse_iniziali"]:
			if not a["apprendibili"].has(id_mossa):
				push_error("L'Astro %s ha %s tra le iniziali ma non tra le apprendibili" % [id, id_mossa])
		for id_mossa in tutte:
			if not mosse.has(id_mossa):
				push_error("L'Astro %s usa la mossa %s che non è nella libreria" % [id, id_mossa])
		var c: Dictionary = a["costellazione"]
		var visti := {}
		if c["punti_patto"].size() != c["stelle"].size():
			push_error("%s: punti_patto deve avere un punto per ogni stella" % id)
		for pt in c["punti_patto"]:
			var chiave := Vector2i(int(pt[0]), int(pt[1]))
			if visti.has(chiave) or chiave.x < 0 or chiave.y < 0 or chiave.x >= Regole.GRIGLIA_PATTO.x or chiave.y >= Regole.GRIGLIA_PATTO.y:
				push_error("%s: punto del patto %s doppio o fuori dalla griglia" % [id, chiave])
			visti[chiave] = true
		for i in c["tracciato"]:
			if int(i) < 0 or int(i) >= c["stelle"].size():
				push_error("Tracciato di %s: stella %s inesistente" % [id, i])


func mossa(id: String) -> Dictionary:
	return mosse.get(id, {})


func astro(id: String) -> Dictionary:
	return astri.get(id, {})


func specie() -> Array:
	return astri.keys()
