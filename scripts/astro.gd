class_name Astro
extends RefCounted
## Un Astro posseduto o selvatico: specie, forma, esperienza, Vigore e mosse.

## Moltiplicatori delle caratteristiche per forma: Base, Ascesa, Alpha.
const MULT_FORMA := [1.0, 1.25, 1.5]
## Esperienza necessaria per raggiungere Ascesa e Alpha.
const XP_FORMA := [0, 60, 150]
## Ogni quanta esperienza l'Astro impara da solo una nuova mossa.
const XP_PER_MOSSA := 40
const MOSSE_ATTIVE := 4

var specie: String
var forma: int = 0
var xp: int = 0
var vigore: int = 0
## Mosse imparate: non si perdono mai.
var mosse_conosciute: Array = []
## Le 4 mosse portate in battaglia (la firma si aggiunge a parte).
var mosse_attive: Array = []


static func crea(id_specie: String, forma_iniziale: int = 0) -> Astro:
	var a := Astro.new()
	a.specie = id_specie
	a.forma = forma_iniziale
	a.mosse_conosciute = a.dati()["mosse_iniziali"].duplicate()
	a.mosse_attive = a.mosse_conosciute.duplicate()
	a.xp = 0
	a.aggiungi_xp(XP_FORMA[forma_iniziale])
	a.vigore = a.vigore_max()
	return a


func dati() -> Dictionary:
	return Db.astro(specie)


func nome() -> String:
	return dati()["nome"]


func elemento() -> String:
	return dati()["elemento"]


func colore() -> Color:
	return Color(dati().get("colore", "#ffffff"))


func nome_forma() -> String:
	return Termini.FORME[forma]


## Caratteristica con il bonus della forma: offensiva, difensiva, istinto, psyche.
func stat(chiave: String) -> int:
	return int(round(float(dati()[chiave]) * MULT_FORMA[forma]))


func vigore_max() -> int:
	return 60 + stat("difensiva")


func psyche_max() -> int:
	return stat("psyche")


func cura_completa() -> void:
	vigore = vigore_max()


func mossa_firma() -> String:
	return dati()["firma"]


## Le mosse utilizzabili in battaglia: le 4 attive più la firma.
func mosse() -> Array:
	var lista: Array = mosse_attive.duplicate()
	if forma >= 2 or not Termini.FIRMA_SOLO_IN_ALPHA:
		lista.append(mossa_firma())
	return lista


func apprendibili() -> Array:
	return dati().get("apprendibili", [])


## Insegna una mossa (per esempio da un papiro). Restituisce false se l'Astro
## non può impararla o la conosce già.
func impara(id_mossa: String) -> bool:
	if not apprendibili().has(id_mossa) or mosse_conosciute.has(id_mossa):
		return false
	mosse_conosciute.append(id_mossa)
	return true


## Sceglie le mosse attive (si fa al santuario). Servono 4 mosse conosciute.
func imposta_mosse_attive(lista: Array) -> bool:
	if lista.size() != MOSSE_ATTIVE:
		return false
	for id in lista:
		if not mosse_conosciute.has(id):
			return false
	mosse_attive = lista.duplicate()
	return true


## Aggiunge esperienza. Restituisce i messaggi da mostrare
## (nuova forma raggiunta, nuove mosse imparate).
func aggiungi_xp(quanta: int) -> Array:
	var msg := []
	var prima := xp
	xp += quanta
	var nuova := forma
	for f in range(XP_FORMA.size()):
		if xp >= XP_FORMA[f]:
			nuova = f
	if nuova > forma:
		var rapporto := float(vigore) / float(vigore_max()) if vigore > 0 else 1.0
		forma = nuova
		vigore = int(round(rapporto * vigore_max()))
		msg.append("%s raggiunge la forma %s!" % [nome(), nome_forma()])
	# Con l'esperienza impara le mosse apprendibili, nell'ordine dei dati.
	for i in range(prima / XP_PER_MOSSA, xp / XP_PER_MOSSA):
		for id in apprendibili():
			if impara(id):
				msg.append("%s impara %s!" % [nome(), Db.mossa(id)["nome"]])
				break
	return msg


func stelle() -> Array:
	return dati()["costellazione"]["stelle"]


## La combinazione di punti [colonna, riga] del patto, una per stella.
func punti_patto() -> Array:
	return dati()["costellazione"]["punti_patto"]


func tracciato() -> Array:
	return dati()["costellazione"]["tracciato"]
