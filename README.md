# Agenda iPad

Agenda settimanale nativa per iPad, pensata per Apple Pencil e tastiera.
Scritta in SwiftUI con **PencilKit**: la penna ha la stessa resa delle app Apple
(Note, Freeform) e usa la stessa tavolozza strumenti di sistema.

## Funzioni

- Vista settimana: lunedì–venerdì a tutta larghezza, sabato e domenica affiancati al mini calendario
- Appunti per ogni giorno, a penna o con la tastiera (Scribble: scrivendo con la Pencil in modalità Tastiera il testo viene convertito)
- Eventi con orario e colore, uno per riga nella colonna "Eventi"
- Pannello **Punti** della settimana (12 righe) con "Copia precedente"
- Mini calendario con festività italiane, tocca un giorno per andare alla sua settimana
- Backup e ripristino in JSON (menu `…`)
- Scorciatoie: ⌘← / ⌘→ settimana precedente/successiva, ⌘T oggi, ⌘Z / ⇧⌘Z annulla/ripristina

## Compilazione

Non serve un Mac. A ogni push su `main`, GitHub Actions compila l'app su un runner macOS
(senza firma) e pubblica `AgendaIPad.ipa` nella release **latest**.

Il progetto Xcode è generato con [XcodeGen](https://github.com/yonaskolb/XcodeGen) da `project.yml`.

## Installazione

Scarica `AgendaIPad.ipa` dalla pagina Releases e installala con SideStore
(Apple ID gratuito, rinnovo ogni 7 giorni).
