class_name Regole
extends RefCounted
## Le regole matematiche del combattimento, come nel documento di design.

const QUALITA_ELEMENTO := {
	"fuoco": ["caldo", "secco"],
	"aria": ["caldo", "umido"],
	"acqua": ["freddo", "umido"],
	"terra": ["freddo", "secco"],
	"fulgore": [],
	"universale": [],
}
const OPPOSTA := {"caldo": "freddo", "freddo": "caldo", "secco": "umido", "umido": "secco"}
## Asse di ogni qualità: un'Alterazione sostituisce la qualità sullo stesso asse.
const ASSE := {"caldo": "temperatura", "freddo": "temperatura", "secco": "umidita", "umido": "umidita"}

## Punteggio delle qualità -> moltiplicatore. +2 doppio, 0 normale, -2 dimezzato.
## I valori +1 e -1 (possibili solo con le Alterazioni) sono una proposta.
const MOLTIPLICATORI := {2: 2.0, 1: 1.5, 0: 1.0, -1: 0.75, -2: 0.5}
## Il Fulgore è neutro verso tutti, ma colpisce più forte un Astro di Fulgore.
const FULGORE_CONTRO_FULGORE := 1.5

const BONUS_ANTIPATIA := 1.25
const MULT_CRITICO := 1.5
const VELENO_PER_CARICA := 0.05
const VELENO_MAX_CARICHE := 3
const PSYCHE_PER_TURNO := 10

## Aither necessario per il patto, per forma: Base, Ascesa, Alpha.
const AITHER_PER_FORMA := [1, 2, 3]
## Griglia del patto (colonne, righe): fissa e uguale per tutti gli Astri.
## Se la cambi, aggiorna anche i punti_patto in data/astri.json.
const GRIGLIA_PATTO := Vector2i(8, 8)
## Errori ammessi nel patto, per forma: Base, Ascesa, Alpha.
const ERRORI_PATTO := [3, 2, 1]


static func punteggio(elemento_attacco: String, qualita_bersaglio: Array) -> int:
	var tot := 0
	for q in QUALITA_ELEMENTO.get(elemento_attacco, []):
		for t in qualita_bersaglio:
			if t == q:
				tot -= 1
			elif t == OPPOSTA[q]:
				tot += 1
	return tot


static func moltiplicatore(elemento_attacco: String, qualita_bersaglio: Array, bersaglio_fulgore: bool) -> float:
	if elemento_attacco == "fulgore":
		return FULGORE_CONTRO_FULGORE if bersaglio_fulgore else 1.0
	return MOLTIPLICATORI[clampi(punteggio(elemento_attacco, qualita_bersaglio), -2, 2)]


## Danno = Potenza × Offensiva ÷ Difensiva × elemento × 0,5 (poi i bonus).
static func danno_base(potenza: float, offensiva: float, difensiva: float, molt: float) -> float:
	return potenza * offensiva / maxf(difensiva, 1.0) * molt * 0.5


## Probabilità di critico = Istinto ÷ 10 per cento.
static func prob_critico(istinto: float) -> float:
	return istinto / 1000.0


static func costo_aither(astro: Astro) -> int:
	return AITHER_PER_FORMA[astro.forma]


# ---------------------------------------------------------------- Homonoia

## Bonus con 3 Astri dello stesso elemento in campo.
const HOMONOIA_TRE := {
	"fuoco": {"offensiva": 0.15},
	"acqua": {"cura_per_turno": 0.05},
	"aria": {"istinto": 0.15},
	"terra": {"difensiva": 0.15},
	"fulgore": {"sconto_psyche": 5},
}


## Homonoia: gli Astri dello stesso elemento in campo si rafforzano.
## 2 dello stesso elemento: Psyche +15 a turno invece di 10.
## 3 dello stesso elemento: Psyche +20 a turno e il bonus dell'elemento.
## È il punto unico dove cambiare o aggiungere bonus di squadra.
static func homonoia(c, alleati: Array) -> Dictionary:
	var stessi := 0
	for a in alleati:
		if a.vivo() and a.astro.elemento() == c.astro.elemento():
			stessi += 1   # conta anche se stesso
	var bonus := {"livello": stessi, "psyche_per_turno": PSYCHE_PER_TURNO}
	if stessi >= 2:
		bonus["psyche_per_turno"] = 15
	if stessi >= 3:
		bonus["psyche_per_turno"] = 20
		bonus.merge(HOMONOIA_TRE.get(c.astro.elemento(), {}))
	return bonus
