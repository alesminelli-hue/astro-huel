class_name Combattente
extends RefCounted
## Un Astro in campo durante una battaglia, con il suo stato temporaneo.

var astro: Astro
var giocatore: bool            # true = squadra del giocatore
var fila: String = "pronao"    # "pronao" (davanti) o "opistodomo" (dietro)
var psyche: int = 0
var veleno: int = 0            # cariche di veleno (max 3)
var alterazioni: Dictionary = {}   # asse -> {"qualita": String, "turni": int}
var potenziamenti: Array = []      # [{"offensiva": float, "difensiva": float, "turni": int}]
var volo_turni: int = 0
var primo_prossimo_turno := false
var primo_questo_turno := false
var protettore: Combattente = null
var protezione: Dictionary = {}
var guardia := 0.0             # riduzione del danno per questo turno (Guardia)
var critico_prossimo := false  # Sguardo dell'Oracolo
var giuramento_turni := 0      # non può cambiare fila
var homonoia: Dictionary = {}  # bonus di squadra, aggiornato a ogni turno
var stelle_visibili: int = 0
var vista = null               # il nodo AstroSprite che lo disegna


func _init(a: Astro, del_giocatore: bool, fila_iniziale: String) -> void:
	astro = a
	giocatore = del_giocatore
	fila = fila_iniziale
	psyche = int(a.psyche_max() / 2)
	var n := a.stelle().size()
	stelle_visibili = n if del_giocatore else 0


func nome() -> String:
	return astro.nome()


func vivo() -> bool:
	return astro.vigore > 0


func vigore() -> int:
	return astro.vigore


func vigore_max() -> int:
	return astro.vigore_max()


func psyche_max() -> int:
	return astro.psyche_max()


func fulgore() -> bool:
	return astro.elemento() == "fulgore"


func qualita() -> Array:
	var base: Array = Regole.QUALITA_ELEMENTO.get(astro.elemento(), []).duplicate()
	var risultato := []
	for q in base:
		var asse: String = Regole.ASSE[q]
		if alterazioni.has(asse):
			risultato.append(alterazioni[asse]["qualita"])
		else:
			risultato.append(q)
	# Il Fulgore non ha qualità, ma un'Alterazione gliene può dare una.
	if base.is_empty():
		for asse in alterazioni:
			risultato.append(alterazioni[asse]["qualita"])
	return risultato


func _mod(chiave: String, solo_cali := false) -> float:
	var m := 1.0
	for p in potenziamenti:
		var v := float(p.get(chiave, 0.0))
		if not solo_cali or v < 0.0:
			m += v
	if not solo_cali:
		m += float(homonoia.get(chiave, 0.0))
	return maxf(m, 0.1)


func offensiva() -> float:
	return astro.stat("offensiva") * _mod("offensiva")


## senza_aumenti: ignora gli aumenti di Difensiva (Eclissi), tiene i cali.
func difensiva(senza_aumenti := false) -> float:
	return astro.stat("difensiva") * _mod("difensiva", senza_aumenti)


func istinto() -> float:
	return astro.stat("istinto") * _mod("istinto")


func costo(mossa: Dictionary) -> int:
	var c := int(mossa.get("psyche", 0))
	if c > 0:
		c = maxi(0, c - int(homonoia.get("sconto_psyche", 0)))
	return c


func subisci(danno: int) -> void:
	astro.vigore = clampi(astro.vigore - danno, 0, vigore_max())


func cura(quanto: int) -> int:
	var prima := astro.vigore
	astro.vigore = clampi(astro.vigore + quanto, 0, vigore_max())
	return astro.vigore - prima


func tutte_stelle_visibili() -> bool:
	return stelle_visibili >= astro.stelle().size()


## Ogni colpo accende una stella; in ogni caso le stelle accese sono almeno
## la stessa percentuale del Vigore perso.
func rivela(n: int) -> int:
	var prima := stelle_visibili
	var tot := astro.stelle().size()
	var per_vigore := int(round(tot * (1.0 - float(vigore()) / float(vigore_max()))))
	stelle_visibili = mini(maxi(stelle_visibili + n, per_vigore), tot)
	return stelle_visibili - prima


func in_antipatia_con(altro: Combattente) -> bool:
	return astro.dati().get("antipatie", []).has(altro.astro.specie)


## Fine turno: scala le durate. Restituisce i messaggi da mostrare.
func fine_turno() -> Array:
	var msg := []
	for asse in alterazioni.keys():
		alterazioni[asse]["turni"] -= 1
		if alterazioni[asse]["turni"] <= 0:
			alterazioni.erase(asse)
			msg.append("%s torna come prima." % nome())
	for p in potenziamenti:
		p["turni"] -= 1
	potenziamenti = potenziamenti.filter(func(p): return p["turni"] > 0)
	if volo_turni > 0:
		volo_turni -= 1
		if volo_turni == 0:
			msg.append("%s scende dal cielo." % nome())
	primo_questo_turno = primo_prossimo_turno
	primo_prossimo_turno = false
	protettore = null
	protezione = {}
	guardia = 0.0
	if giuramento_turni > 0:
		giuramento_turni -= 1
	psyche = mini(psyche + int(homonoia.get("psyche_per_turno", Regole.PSYCHE_PER_TURNO)), psyche_max())
	var cura_h := float(homonoia.get("cura_per_turno", 0.0))
	if cura_h > 0.0 and cura(int(round(vigore_max() * cura_h))) > 0:
		msg.append("%s dell'Acqua: %s recupera Vigore." % [Termini.HOMONOIA, nome()])
	return msg


func descrizione_stato() -> String:
	var parti := []
	if veleno > 0:
		parti.append("Veleno x%d" % veleno)
	for asse in alterazioni:
		parti.append(Termini.QUALITA[alterazioni[asse]["qualita"]])
	if volo_turni > 0:
		parti.append("In volo")
	if giuramento_turni > 0:
		parti.append("Giurato")
	if critico_prossimo:
		parti.append("Oracolo")
	if int(homonoia.get("livello", 1)) >= 2:
		parti.append(Termini.HOMONOIA)
	for p in potenziamenti:
		if p.get("offensiva", 0.0) > 0:
			parti.append("Off+")
		if p.get("istinto", 0.0) < 0:
			parti.append("Ist-")
		if p.get("difensiva", 0.0) > 0:
			parti.append("Dif+")
		elif p.get("difensiva", 0.0) < 0:
			parti.append("Dif-")
	return " ".join(parti)
