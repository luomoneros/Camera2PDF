# camera2pdf

App iOS che trasforma la foto di un documento in PDF. Mette in scala le planimetrie e ne rileva distanze e aree. Funziona senza rete: le foto restano sul telefono.

```
App/            app nativa: finestra, fotocamera, menu Condividi, icona
Web/index.html  scanner: bordi, prospettiva, filtri, scala, misure, PDF
project.yml     progetto Xcode (generato con XcodeGen)
codemagic.yaml  build Ad Hoc su Codemagic
```

Bundle ID: `it.eros.camera2pdf`. Versione minima: iOS 16.4.

## Prima build (una volta sola)

**Apple, su developer.apple.com**
1. Identifiers › ＋ › App IDs › App: bundle ID esplicito `it.eros.camera2pdf`. Non serve nessuna capability.
2. Devices: controlla che ci sia il tuo iPhone. Se hai già installato un'app Ad Hoc, c'è già.
3. Profiles › ＋ › Distribution › **Ad Hoc** › App ID `it.eros.camera2pdf` › il certificato Apple Distribution usato per Meteo › il tuo iPhone › nome "camera2pdf AdHoc" › Generate.

**Codemagic**
1. Code signing identities › iOS provisioning profiles › **Fetch profiles** › seleziona "camera2pdf AdHoc" › Download selected.
2. Add application › repository `camera2pdf` › tipo iOS App › usa **codemagic.yaml**.

Il certificato già presente su Codemagic va bene: deve essere lo stesso scelto nel profilo.

## A ogni build

Codemagic › Start new build › branch `main` › workflow **camera2pdf › Ad Hoc**. Alla fine apri il file .ipa dalla pagina della build, su Safari, e installalo.

Se cambi iPhone, aggiungilo in Devices, aggiorna il profilo e scaricalo di nuovo su Codemagic.

## Errori comuni

- **No matching profiles found**: manca il profilo Ad Hoc per `it.eros.camera2pdf` su Codemagic.
- **No signing certificate**: il profilo è stato creato con un certificato diverso da quello su Codemagic.
- L'app non si installa: l'iPhone non è nel profilo.
- All'apertura iOS chiede la Modalità sviluppatore: Impostazioni › Privacy e sicurezza › Modalità sviluppatore.
