# Prompt per la grafica con PixelLab

Questi prompt servono a generare la prima grafica vera del mondo: il tileset greco e il protagonista. Le opzioni esatte di PixelLab possono cambiare nome; scegli quelle più vicine a quanto scritto qui (vista dall'alto, dimensione, numero di direzioni).

Lo stile cercato è quello dei giochi di ruolo a tessere per console portatili dei primi anni 2000: vista dall'alto leggermente inclinata, tessere da 16 × 16 pixel, colori vivi, contorni netti. È un riferimento di stile e di livello di dettaglio, non qualcosa da copiare: l'ambientazione è la Grecia antica, luminosa e mediterranea.

## Prompt di stile comune

Da incollare in fondo a ogni prompt, sempre uguale, così tutto sembra dello stesso gioco:

> top-down 3/4 view, 16x16 pixel art tiles, handheld console RPG style from the early 2000s, bright mediterranean palette, crisp 1px dark outlines, no anti-aliasing, no dithering gradients, ancient greek setting, sunny, limited palette of about 32 colors

**Palette** (la stessa dei segnaposto): erba `#8fbf5a`, erba alta `#4f8f3e`, sentiero `#dcbf8e`, sabbia `#f2e0ac`, mare turchese `#3fb8c9`, mare profondo `#257fa6`, ulivo `#8aa676`, cipresso `#2f5a3a`, muri bianchi `#f4efe4`, tegole di terracotta `#c8643c`, porte e finestre blu `#2f62b0`, marmo `#ebe4d4`, bronzo `#b08a3c`. Il giallo delle stelle `#f6d97a` è riservato agli Astri e alle costellazioni.

## 1. Tileset greco (16 tessere)

Dimensione di ogni tessera: **16 × 16 pixel**. Puoi generarle una alla volta o a gruppi; poi vanno messe in un'unica immagine.

| # | Tessera | Prompt |
|---|---|---|
| 0 | Erba | short bright green grass tile, seamless, a few small darker blades |
| 1 | Erba alta | tall wild grass tile where wild creatures hide, dark green V-shaped tufts, seamless |
| 2 | Fiori | grass tile with small red, white and yellow wildflowers, seamless |
| 3 | Sentiero | packed sandy dirt path tile, small pebbles, seamless |
| 4 | Sabbia | light golden beach sand tile, seamless |
| 5 | Mare | shallow turquoise aegean sea water tile, small white wave lines, seamless |
| 6 | Mare profondo | deep blue sea water tile, darker, subtle waves, seamless |
| 7 | Ulivo | small olive tree on grass, silvery green round canopy, twisted brown trunk, shadow |
| 8 | Cipresso | tall slender dark green cypress tree on grass, shadow |
| 9 | Roccia | grey limestone boulder on grass, shadow |
| 10 | Muro | whitewashed cycladic house wall tile with a small blue window |
| 11 | Tetto | terracotta roof tiles, orange-red, rows of curved tiles, seamless |
| 12 | Porta | whitewashed wall with a blue wooden door and bronze handle |
| 13 | Colonna | white doric marble column on a marble floor, front view |
| 14 | Marmo | polished white marble floor slabs, seamless |
| 15 | Altare | small greek stone altar with a bronze rim and a sacred flame, on marble floor |

**Come montarle:** un'unica immagine PNG di **128 × 32 pixel**, 8 tessere per riga, nell'ordine della tabella (riga 1: tessere 0-7, riga 2: tessere 8-15). Salvala come `assets/tileset/tileset_grecia.png`: il gioco la usa al posto dei segnaposto senza cambiare codice. In `docs/riferimenti/tileset_segnaposto.png` c'è l'atlante segnaposto con lo stesso ordine, da usare come modello.

Se più avanti serviranno bordi morbidi tra erba, sabbia e mare (le transizioni), si aggiungono come nuove tessere e passiamo al sistema dei "terreni" di Godot.

## 2. Il protagonista, con camminata in 4 direzioni

> young ancient greek astronomer apprentice, about 14 years old, short dark curly hair with a small laurel wreath, white chiton tunic with a blue sash and a short blue cloak, a small bronze astrolabe hanging from the belt, leather sandals, friendly face, top-down 3/4 view RPG overworld sprite, walking animation, 4 directions (down, left, right, up), 4 frames per direction, 32x32 pixel canvas, character about 16 pixels wide and 24 pixels tall, feet at the bottom of the canvas, transparent background

Impostazioni: **tela 32 × 32**, **4 direzioni**, **animazione di camminata a 4 fotogrammi**, sfondo trasparente.

**Come montarlo:** un unico PNG di **128 × 128 pixel**: 4 righe (giù, sinistra, destra, su) e 4 colonne (i fotogrammi della camminata; il primo è anche la posa da fermo). Salvalo come `assets/personaggi/protagonista.png`. Il modello è in `docs/riferimenti/protagonista_segnaposto.png`. Se PixelLab dà la direzione sinistra ma non la destra (o viceversa), si può ottenere l'altra rispecchiando i fotogrammi.

## 3. Gli Astri (più avanti)

Per ora restano sfere colorate con la costellazione disegnata dentro. Quando sistema di combattimento, lore e meccaniche saranno definiti, faremo le schede di design e i prompt per ogni Astro, con un solo sprite per Astro: le forme Ascesa e Alpha si distinguono con aura e colori applicati in gioco.

## Dopo la generazione

1. Controlla che ogni tessera sia esattamente 16 × 16 e senza sfocature (filtro "nearest", niente anti-aliasing).
2. Riduci i colori alla palette sopra (in Aseprite: Sprite → Color Mode → Indexed, con la palette caricata).
3. Ritocca a mano bordi e contorni: l'IA dà la base, la pulizia a mano fa sembrare tutto dello stesso gioco.
4. Prima di pubblicare il gioco, verifica le condizioni d'uso di PixelLab e le regole di Google Play sui contenuti generati con l'IA.
