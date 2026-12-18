extends Node
## Gestisce il passaggio tra menu, zona selvaggia e battaglia.

var mondo: Mondo


func _ready() -> void:
	randomize()
	var menu := MenuIniziale.new()
	add_child(menu)
	var specie: String = await menu.scelto
	menu.queue_free()
	Gioco.nuova_partita(specie)
	mondo = Mondo.new()
	mondo.incontro.connect(_on_incontro)
	add_child(mondo)


func _on_incontro(gruppo: GruppoSelvatico) -> void:
	if not Gioco.qualcuno_in_piedi():
		mondo.avviso("I tuoi Astri sono esausti: torna al santuario.")
		return
	mondo.blocca(true)
	var b := Battaglia.new()
	add_child(b)
	b.prepara(gruppo.membri)
	var esito: String = await b.finita
	mondo.rimuovi_gruppo(gruppo)
	if esito == "sconfitta":
		mondo.torna_al_santuario()
	mondo.blocca(false)
	mondo.aggiorna_hud()
