extends Node
## Nomi mostrati al giocatore. Cambiali qui e cambiano in tutto il gioco.

const RISORSA_SPECIALE := "Psyche"      # energia di ogni Astro per le mosse speciali
const CONSUMABILE_CATTURA := "Aither"   # consumabile del giocatore per il patto
const VITA := "Vigore"
const HOMONOIA := "Homonoia"            # bonus degli Astri dello stesso elemento

const FORME := ["Base", "Ascesa", "Alpha"]

const ELEMENTI := {
	"fuoco": "Fuoco", "aria": "Aria", "acqua": "Acqua", "terra": "Terra",
	"fulgore": "Fulgore", "universale": "Universale",
}

const QUALITA := {
	"caldo": "Caldo", "freddo": "Freddo", "secco": "Secco", "umido": "Umido",
}

const FILE := {"pronao": "Pronao (davanti)", "opistodomo": "Opistodomo (dietro)"}

## Nel gioco completo la mossa firma si sblocca con la forma Alpha.
## Nel prototipo è false, così si possono provare subito tutte le mosse firma.
const FIRMA_SOLO_IN_ALPHA := false
