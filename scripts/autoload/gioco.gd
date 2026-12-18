extends Node
## Stato della partita: la squadra del giocatore (gli anelli dell'astrolabio).

const MAX_SQUADRA := 6
const IN_CAMPO := 2

var squadra: Array = []   # Array di Astro
## Aither: il consumabile per il patto. Si trova sulla mappa (e in futuro si compra).
var aither := 5
## Costellazioni già viste tutte intere (rivelate o con un patto riuscito):
## negli incontri successivi il patto mostra la figura come guida.
var costellazioni_note: Dictionary = {}


func nuova_partita(specie_iniziale: String) -> void:
	squadra = [Astro.crea(specie_iniziale, 0)]
	aither = 5
	costellazioni_note = {specie_iniziale: true}


func aggiungi(astro: Astro) -> bool:
	if squadra.size() >= MAX_SQUADRA:
		return false
	squadra.append(astro)
	return true


func squadra_piena() -> bool:
	return squadra.size() >= MAX_SQUADRA


func cura_tutti() -> void:
	for a in squadra:
		a.cura_completa()


func qualcuno_in_piedi() -> bool:
	for a in squadra:
		if a.vigore > 0:
			return true
	return false


func metti_in_testa(astro: Astro) -> void:
	squadra.erase(astro)
	squadra.push_front(astro)


func costellazione_nota(specie: String) -> bool:
	return costellazioni_note.has(specie)


func segna_costellazione(specie: String) -> void:
	costellazioni_note[specie] = true
