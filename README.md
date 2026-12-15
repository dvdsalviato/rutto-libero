# Album Targhe

Un album di figurine per le targhe: ogni casella è una coppia di lettere iniziali (HA, HB, FC, DJ…), 484 in tutto (22 lettere × 22, senza I, O, Q, U).

- **Scatta**: apre la fotocamera del telefono (zoom 5x/10x compreso), legge la targa e te la fa confermare.
- **Carica foto**: stessa cosa partendo dalla galleria.
- La targa letta è sempre **modificabile**: se lo scanner sbaglia la correggi, e la foto va nella casella giusta.
- Tocchi una casella piena e vedi la foto a schermo intero; puoi correggere la targa, cambiare foto, condividerla o toglierla.
- Tocchi una casella vuota per aggiungere proprio quella coppia.
- La barra delle lettere parte dalla più recente (H, G, F…); le lettere future stanno in fondo, tratteggiate.

Tutto resta sul telefono (foto + `album.json` nella cartella dell'app).

## Build

Ogni push su `main` avvia GitHub Actions, che genera l'APK e lo pubblica nelle **Releases** del repo.
