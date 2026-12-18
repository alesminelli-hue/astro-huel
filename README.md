# Astra Hellenika: prototipo

Prototipo in **Godot 4** (GDScript) del monster collector ambientato nella Grecia antica, con le creature nate dalle costellazioni (gli Astri). La grafica è tutta segnaposto, disegnata in codice: niente immagini da importare.

Cosa c'è:

- **Esplorazione dall'alto in stile console portatile**: tessere 16 × 16, movimento a caselle, 320 × 180 pixel di mondo visibili. La mappa di Kyanea ha villaggio, tempio con l'altare, uliveto, collina rocciosa e spiaggia. Gli Astri selvatici sono visibili e vagano nell'erba alta e sulla spiaggia.
- **Grafica sostituibile**: il tileset e il protagonista (camminata in 4 direzioni) si caricano da PNG appena li metti in `assets/`; finché mancano si usano i segnaposto. Gli Astri sono sfere colorate con la costellazione dentro.
- **Battaglia a turni 2 contro 2** con le due file del tempio (Pronao davanti, Opistodomo dietro), la regola delle qualità di Aristotele, le Alterazioni, il veleno, l'antipatia tra Orione e Scorpione e l'**Homonoia**.
- **Patto delle Stelle**: spendi **Aither** e, su una griglia fissa di 8 × 8 punti, tocca quelli che formano la costellazione dell'Astro. Indebolendolo prima, alcuni punti sono già accesi.
- **4 Astri**: Orione (Fuoco), Scorpione (Terra), Pegaso (Aria), Delfino (Acqua), con i numeri del documento di design.
- **Libreria di 34 mosse** (30 comuni e 4 mosse firma) in un file a parte. Ogni Astro porta 4 mosse attive e la sua firma, e ne impara altre con l'esperienza.
- **Forme Base, Ascesa e Alpha** con lo stesso sprite: cambiano solo l'aura e i colori.

## Come aprirlo e provarlo

1. Scarica il repository: su GitHub premi **Code → Download ZIP** ed estrailo (oppure `git clone`). Se stai provando la pull request, scarica il branch della pull request.
2. Apri **Godot 4** (va bene la 4.6 o la 4.7). Nel Project Manager premi **Import**, scegli il file `project.godot` nella cartella estratta e poi **Import & Edit**.
3. Premi **F5** (o il triangolo ▶ in alto a destra) per avviare il gioco.

### Comandi

Il gioco esce su Android e su PC, quindi ogni azione funziona con il tocco, con tastiera e mouse e con un controller. Il gioco capisce da solo quale stai usando: con tastiera o controller la croce sullo schermo sparisce e i pulsanti mostrano i tasti.

| Azione | Tocco | Tastiera e mouse | Controller |
|---|---|---|---|
| Muoversi | Croce in basso a sinistra, o tocco sulla destinazione | WASD o frecce, o clic sulla destinazione | Croce o levetta sinistra |
| Confermare | Tocco | E, Invio o Spazio, o clic | A |
| Annullare, indietro | Pulsante Indietro | Esc | B |
| Squadra (astrolabio) | Pulsante Squadra | Tab o I | Start |
| Scegliere una mossa | Tocco sul pulsante | Tasti 1-5, o frecce e Invio | Croce e A |
| Scegliere il bersaglio | Tocco sull'Astro | Frecce per spostare la freccina, E per confermare | Croce e A |
| Griglia del patto | Tocco sui punti | Frecce per il cursore ed E, o clic | Croce o levetta per il cursore e A (tempo +30%) |

Nel gioco:

- Nel menu iniziale scegli il primo Astro.
- Sulla mappa cammina sopra una sfera nell'erba alta o sulla spiaggia: è un gruppo di Astri selvatici, e parte la battaglia. I cristalli azzurri sono **Aither**: camminaci sopra per raccoglierli.
- L'altare nel tempio cura la squadra. Lì, da **Squadra → Mosse**, scegli le 4 mosse attive.
- In battaglia scegli una mossa per ogni Astro, poi il bersaglio (gli Astri validi lampeggiano).
- **Patto**: si può tentare in qualsiasi turno, anche subito. Costa 1 Aither per la forma Base, 2 per Ascesa, 3 per Alpha. Si accendono, in qualsiasi ordine, i punti della griglia 8 × 8 che formano la costellazione; quelli già accesi contano come fatti. Se superi gli errori ammessi (3 Base, 2 Ascesa, 1 Alpha) o finisce il tempo (10 secondi più 1 per ogni punto da trovare), il patto fallisce: l'Aither è perso e l'Astro agisce due volte.
- Dopo che hai visto per intero una costellazione (tutte le stelle accese in battaglia, o un patto riuscito), negli incontri successivi compare di lato il promemoria della combinazione.

## Regole del prototipo (dal documento di design)

- Vigore = 60 + Potenza difensiva. Caratteristiche su scala 1-100.
- Danno = Potenza × Offensiva ÷ Difensiva del bersaglio × moltiplicatore dell'elemento × 0,5.
- Elemento: ogni qualità opposta vale +1, ogni qualità uguale -1. +2 = danno doppio, 0 = normale, -2 = dimezzato. **+1 = ×1,5 e -1 = ×0,75 sono una mia proposta** (succede solo con le Alterazioni).
- Il Fulgore è neutro verso tutti, ma colpisce ×1,5 un Astro di Fulgore.
- Agisce prima chi ha più Istinto; critico (×1,5) con probabilità Istinto ÷ 10 per cento.
- Psyche: si parte con metà e se ne recuperano 10 a turno. **Homonoia**: con 2 Astri dello stesso elemento in campo, 15 a turno.
- Veleno: 5% del Vigore massimo per carica a ogni turno, fino a 3 cariche.
- Orione e Scorpione: +25% di danno l'uno contro l'altro.
- Ogni colpo a un selvatico accende 1 stella; in ogni caso le stelle accese sono almeno la stessa percentuale del Vigore perso.
- Una vittoria dà 30 XP agli Astri in campo, un patto 20. Ascesa a 60 XP, Alpha a 150 XP (+25% e +50% a tutte le caratteristiche). Ogni 40 XP l'Astro impara una nuova mossa tra quelle che può imparare.

**Scelte provvisorie mie, da decidere:** Volo Alto, Guardia e Salvataggio di Arione hanno priorità 1, e il Galoppo di Markab priorità 2, così agiscono prima degli attacchi. Le mosse non mancano mai il bersaglio. Si parte con 5 Aither, e dopo una vittoria c'è il 50% di trovarne 1. La Luce e le evocazioni non ci sono ancora, come previsto dal documento. Nel prototipo la mossa firma è disponibile subito (si cambia in `scripts/autoload/termini.gd`, `FIRMA_SOLO_IN_ALPHA`).

## Dove si cambiano le cose

```
data/mosse.json      libreria delle mosse
data/mappe/kyanea.txt   la mappa: un carattere per tessera
assets/              grafica vera (tileset e protagonista), vedi assets/README.md
docs/prompt-pixellab.md   prompt per generare tileset e protagonista
data/astri.json      gli Astri: caratteristiche, mosse iniziali, firma, mosse apprendibili, costellazione
scripts/autoload/comandi.gd   comandi per tocco, tastiera e controller
scripts/autoload/termini.gd   i nomi mostrati (Psyche, Aither, Vigore, Homonoia, elementi...)
scripts/regole.gd    numeri e formule: danno, elementi, veleno, Aither per forma, Homonoia
scripts/astro.gd     un Astro: forma, esperienza, mosse conosciute e attive
scripts/battaglia/   battaglia, tracciato del patto, riquadri di stato
scripts/mondo/       mappa, giocatore, Astri selvatici, Aither
scripts/ui/          menu, sprite segnaposto degli Astri, pannello della squadra
```

### Aggiungere una mossa

Aggiungi una voce a `data/mosse.json` con un id nuovo, poi mettilo tra gli `apprendibili` degli Astri che possono impararla. Gli effetti già pronti, da combinare nella lista `effetti`:

| tipo | Cosa fa | Campi |
|---|---|---|
| `altera` | Cambia una qualità del bersaglio | `qualita` (caldo, freddo, secco, umido), `turni` |
| `veleno` | Aggiunge cariche di veleno | `cariche` |
| `potenzia` | Cambia Offensiva, Difensiva o Istinto in percentuale | `offensiva`, `difensiva`, `istinto`, `turni`, `su: "bersaglio"` per indebolire il nemico |
| `cura` | Cura una percentuale del Vigore | `percentuale` |
| `ricarica_psyche` | Ridà Psyche | `quantita` |
| `volo` | Non colpibile in mischia, poi agisce per primo | `turni` |
| `guardia` | Riduce il danno ricevuto nel turno | `riduzione` |
| `protezione` | Prende il colpo al posto dell'alleato | `riduzione`, `cura` |
| `giuramento` | Il bersaglio non può cambiare fila | `turni` |
| `critico_prossimo` | La prossima mossa del bersaglio è un critico | |
| `cancella_alterazioni` | Toglie tutte le Alterazioni in campo | |
| `contraccolpo` | Chi attacca perde Vigore | `percentuale` |
| `bonus_vigore_basso` | Più danno se il bersaglio è sotto una soglia | `soglia`, `bonus` |
| `bonus_per_veleno` | Più danno per ogni carica di veleno | `bonus` |
| `critico_se_piu_veloce` | Critico sicuro se ha più Istinto | |
| `ignora_difesa_aumentata` | Ignora gli aumenti di Difensiva | |

Per colpire tutti i nemici di una fila si aggiunge `"area": "fila_davanti"`.

### Aggiungere un Astro

Aggiungi una voce a `data/astri.json`. Le stelle della costellazione sono coordinate da 0 a 1 (x verso destra, y verso il basso) con la grandezza della stella; il `tracciato` è l'ordine delle linee della figura. `punti_patto` è la combinazione fissa nella griglia del patto: un punto `[colonna, riga]` (da 0 a 7) per ogni stella, da 4 a 10 punti. La dimensione della griglia sta in `scripts/regole.gd` (`GRIGLIA_PATTO`). L'Astro compare subito nel menu iniziale e sulla mappa.

### Modificare la mappa

Apri `data/mappe/kyanea.txt` con un editor di testo: ogni carattere è una tessera. `.` erba, `,` erba alta, `*` fiori, `=` sentiero, `:` sabbia, `~` mare, `w` mare profondo, `T` ulivo, `C` cipresso, `R` roccia, `M` muro, `r` tetto, `D` porta, `I` colonna, `_` marmo, `A` altare, `P` punto di partenza. Gli Astri selvatici compaiono solo su `,` e `:`.

### Sostituire la grafica

Per il mondo non serve toccare il codice: salva il tileset in `assets/tileset/tileset_grecia.png` e il protagonista in `assets/personaggi/protagonista.png` (formati in `assets/README.md`, prompt in `docs/prompt-pixellab.md`). Gli Astri sono ancora sfere disegnate in `scripts/ui/astro_sprite.gd`; aure e colori delle forme Ascesa e Alpha restano applicati in gioco anche con gli sprite veri.

## Esportare il gioco

I preset di esportazione per **Android, Windows, macOS e Linux** sono già in `export_presets.cfg`. Prima di esportare, una volta sola:

1. In Godot: **Editor → Manage Export Templates → Download and Install**.
2. Solo per Android: installa Android Studio (o l'SDK e il JDK 17) e indica i percorsi in **Editor → Editor Settings → Export → Android**.

Poi **Project → Export**, scegli la piattaforma e premi **Export Project**. I file finiscono nella cartella `export/`, che non viene caricata su GitHub. Su Android puoi anche collegare il telefono con il debug USB attivo e usare il pulsante di esecuzione remota in alto a destra.

Il progetto usa il renderer Compatibility (il più adatto ai telefoni e ai PC meno recenti), l'orientamento orizzontale e una risoluzione di base di 480 × 270 che si scala esatta a 1920 × 1080 (×4) e 3840 × 2160 (×8). Per pubblicare su Steam serviranno poi l'SDK di Steamworks e le firme del codice per Windows e macOS, ma non servono per provare il gioco.
