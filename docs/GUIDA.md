# Guida a DOOM Mod Manager

Questa guida spiega, passo per passo, come installare DOOM Mod Manager, come avviare le mod
e come usare il controllo aggiornamenti per scaricare mod nuove e aggiornamenti.

> Questo progetto esiste grazie ai creatori di mod della community di Doom: leggi i
> ringraziamenti nel [README](../README.md).

**Indice**
1. [Cosa serve](#1-cosa-serve)
2. [Scaricare il programma](#2-scaricare-il-programma)
3. [Installazione](#3-installazione)
4. [Giocare](#4-giocare)
5. [Controllare novità e aggiornamenti](#5-controllare-novità-e-aggiornamenti)
6. [Installare una mod da ModDB](#6-installare-una-mod-da-moddb)
7. [Configurazione](#7-configurazione)
8. [Problemi frequenti](#8-problemi-frequenti)
9. [Disinstallare](#9-disinstallare)

---

## 1. Cosa serve

- **Windows 10** (versione 1803 o più recente) oppure **Windows 11**.
- Una connessione a Internet.
- **Facoltativo ma consigliato:** una copia originale di *DOOM* / *DOOM II* (Steam, GOG, Xbox / Game Pass, Epic).
  Se non ce l'hai, il programma usa **Freedoom**, un'alternativa gratuita e legale: funziona con quasi tutte le mod.
- **Facoltativo:** [7-Zip](https://www.7-zip.org/), utile per alcune mod distribuite in formato `.rar` o `.7z` recente.

### Dove trovare i WAD di Doom

I file `DOOM.WAD` e `DOOM2.WAD` sono il gioco originale: sono a pagamento e **non** si possono scaricare gratis
né condividere. Si ottengono comprando **DOOM + DOOM II**, che li contiene entrambi, più *Final Doom*
(`TNT.WAD`, `PLUTONIA.WAD`) e altri episodi. Il prezzo è di circa 10 €, e spesso è in sconto.

| Dove | Link |
|---|---|
| Steam | [store.steampowered.com/app/2280](https://store.steampowered.com/app/2280/DOOM__DOOM_II/) |
| GOG | [gog.com/game/doom_doom_ii](https://www.gog.com/en/game/doom_doom_ii) |
| Xbox / Microsoft Store (incluso anche in **PC Game Pass**) | [xbox.com/games/store/doom-doom-ii](https://www.xbox.com/games/store/doom-doom-ii/9P46M5JQ2PTF) |
| Pagina ufficiale Bethesda (con i link a tutti i negozi, Epic Games compreso) | [doom.bethesda.net/doom_doomii](https://doom.bethesda.net/doom_doomii) |

Dopo l'acquisto basta **installare il gioco dal negozio**: l'installer di DOOM Mod Manager trova da solo i WAD
nelle cartelle di Steam, GOG, Xbox ed Epic. Non serve aprire il gioco né cercare i file a mano.

**Alternativa gratuita:** [Freedoom](https://freedoom.github.io/download.html) è un gioco libero compatibile con Doom.
L'installer lo scarica da solo se non trova i WAD originali. Va bene per provare le mod, ma la grafica, i mostri e i livelli
sono diversi da quelli originali.

Non serve installare nient'altro: il programma usa solo strumenti già presenti in Windows.

---

## 2. Scaricare il programma

1. Apri la pagina del progetto su GitHub.
2. Premi il pulsante verde **Code** e poi **Download ZIP**.
3. Apri la cartella *Download*, fai clic destro sullo zip e scegli **Estrai tutto...**.

> Se Windows mostra l'avviso *"Windows ha protetto il PC"* quando avvii l'installer, premi **Ulteriori informazioni**
> e poi **Esegui comunque**. Succede con tutti i file scaricati da Internet che non hanno una firma digitale a pagamento.
> Il codice è tutto leggibile nei file `.ps1`.

---

## 3. Installazione

1. Nella cartella estratta fai doppio clic su **`Installa.bat`**.
2. Rispondi alle domande (basta premere **Invio** per accettare la risposta proposta):

   | Domanda | Cosa significa |
   |---|---|
   | *Dove installo?* | La cartella dove andrà tutto. Proposta: `C:\Users\<tuo nome>\DOOM MOD` |
   | *Non ho trovato DOOM.WAD/DOOM2.WAD...* | Compare solo se i WAD originali non vengono trovati da soli. Scrivi la cartella dove li hai, oppure premi Invio per usare Freedoom |
   | *Vuoi installare anche Project Malice?* | Un randomizer gratuito che aggiunge decine di mostri nuovi. Consigliato |
   | *Vuoi che all'accensione del PC controlli le novità?* | Una volta al giorno, all'accensione, controlla le fonti e apre la finestra **solo** se c'è qualcosa di nuovo |

3. L'installer fa tutto da solo: scarica UZDoom, trova i tuoi WAD, prepara le cartelle e crea i collegamenti.
   Alla fine compare la scritta verde **Fatto!**

![Installer al lavoro](img/01-installer.png)

*Nell'esempio l'installer ha trovato i WAD della versione Xbox / Game Pass di DOOM + DOOM II.*

---

## 4. Giocare

Sul desktop trovi una cartella **DOOM MOD** con un collegamento per ogni mod.
Fai doppio clic su quello che vuoi e il gioco parte con la mod già caricata.

![Cartella DOOM MOD sul desktop](img/02-cartella-desktop.jpg)

*Esempio di cartella dopo aver installato diverse mod. All'inizio trovi solo* Doom II, Ultimate Doom
*(se hai il primo Doom),* Project Malice *(se l'hai scelto),* Controlla aggiornamenti *e* Cartella mod.

| Collegamento | Cosa fa |
|---|---|
| **Doom II** / **Ultimate Doom** | Il gioco base, senza mod |
| **Nome di una mod** | Avvia UZDoom con quella mod |
| **Controlla aggiornamenti** | Apre la finestra delle novità (vedi il punto 5) |
| **Cartella mod** | Apre la cartella di installazione |

![Una mod in gioco](img/05-in-gioco.jpg)

**Combinare due mod.** Per esempio, i mostri di Project Malice dentro una megawad:
apri la cartella `Launcher`, copia il `.bat` della megawad, aprilo con il Blocco note
e aggiungi in fondo alla riga `-file` il file della seconda mod:

```bat
start "" "UZDoom\uzdoom.exe" -iwad "IWAD\doom2.wad" -file "Mods\Nuove\Eviternity\Eviternity.wad" "Mods\Gameplay\Project_Malice\Project_Malice.pk3"
```

> Tieni premuto **Maiusc (Shift)** mentre avvii una mod per far comparire la finestra di scelta del WAD.

---

## 5. Controllare novità e aggiornamenti

Apri **Controlla aggiornamenti** dalla cartella sul desktop.
Se hai attivato il controllo automatico, la finestra si apre da sola all'accensione del PC quando c'è qualcosa di nuovo.

![Finestra delle novità](img/03-finestra-aggiornamenti.jpg)

Il programma controlla queste fonti:

| Fonte | Cosa cerca | Installazione |
|---|---|---|
| **GitHub** | Nuove versioni di UZDoom e di Project Malice | Automatica |
| **idgames** (Doomworld) | Nuove WAD per Doom e Doom II | Automatica |
| **ModDB** | Aggiornamenti delle mod che hai installato e mod nuove per Doom II | Un clic tuo (vedi punto 6) |

Le righe con **`[mostri]`** sono mod che parlano di mostri, nemici o campagne nuove.

**Come si usa:**
1. Metti la spunta sulle righe che ti interessano.
2. Premi **Installa selezionati**.
3. Nella colonna *Dettagli* compare **OK** quando l'installazione è finita, oppure **ERRORE** con il motivo.
4. Le mod nuove finiscono in `Mods\Nuove` e ricevono subito un collegamento nella cartella del desktop.

Gli altri pulsanti:
- **Segna tutto come visto**: nasconde le novità attuali, che non verranno più proposte.
- **Chiudi**: chiude la finestra. Le novità non installate verranno riproposte al prossimo controllo.

> La prima volta il programma si limita a *registrare* com'è la situazione: le novità compaiono dal controllo successivo.

---

## 6. Installare una mod da ModDB

ModDB blocca i download fatti da programmi automatici, quindi qui serve un clic tuo:

1. Nella finestra delle novità spunta la mod di ModDB e premi **Installa selezionati**.
2. Si apre la pagina della mod nel tuo browser.
3. Premi il pulsante rosso **Download Now** (riquadrato in giallo nell'immagine).
4. Il file arriva nella cartella *Download* e **il programma lo installa da solo**, entro 20 minuti dal clic.

![Pagina di download su ModDB](img/04-moddb-download.png)

> **Attenzione alla pubblicità:** su ModDB ci sono spesso pulsanti pubblicitari tipo *"Scarica"* o *"Download"* in grande.
> **Non sono il file della mod.** Premi solo il pulsante rosso **Download Now** nel riquadro del file.

Se il file è un **aggiornamento** di una mod che hai già, il programma sostituisce il file vecchio,
sistema il collegamento e mette la versione precedente in `_Archivi\vecchie versioni`.
Le mod nuove installate da ModDB vengono poi seguite da sole anche per gli aggiornamenti futuri.

---

## 7. Configurazione

### Cartelle

```
DOOM MOD\
  UZDoom\           il motore (impostazioni in uzdoom_portable.ini)
  IWAD\             i WAD del gioco: doom.wad, doom2.wad...
  Mods\Gameplay\    mod che cambiano mostri e armi
  Mods\Campagne\    megawad e campagne
  Mods\Conversioni\ conversioni totali
  Mods\Nuove\       mod installate dal controllo aggiornamenti
  Launcher\         un file .bat per ogni mod
  Aggiornamenti\    il programma di controllo e i suoi file
  _Archivi\         gli archivi scaricati e le versioni vecchie
```

### Sostituire Freedoom con i WAD originali

Se hai comprato Doom dopo l'installazione, copia `DOOM.WAD` e `DOOM2.WAD` nella cartella `IWAD`,
sovrascrivendo quelli presenti.

### Seguire gli aggiornamenti di una mod installata a mano

Apri `Aggiornamenti\fonti.json` con il Blocco note e aggiungi una riga nella sezione `"moddb"`:

```json
"moddb": [
  { "nome": "Helleruption", "slug": "helleruption", "cartella": "Mods\\Gameplay\\Helleruption", "launcher": "Helleruption" }
]
```

- **slug**: la parte dell'indirizzo ModDB dopo `/mods/`. Per esempio, `moddb.com/mods/helleruption` diventa `helleruption`.
- **cartella**: dove si trova la mod, con le barre doppie `\\`.
- **launcher**: il nome del `.bat` in `Launcher`, senza il numero iniziale.
- Per le mod che hanno un loro motore incluso aggiungi `"standalone": true`.

Separa le righe con una virgola. Se dopo la modifica la finestra non si apre più, c'è un errore di scrittura nel file:
di solito manca una virgola o una virgoletta.

### Attivare o disattivare il controllo all'accensione

- **Disattivare:** premi `Win + R`, scrivi `shell:startup`, premi Invio e cancella il collegamento
  *DOOM MOD - controllo aggiornamenti*.
- **Attivare dopo:** esegui di nuovo `Installa.bat` indicando la stessa cartella e rispondi **S** alla domanda.
  Le mod e le impostazioni restano al loro posto.

### Comandi per utenti esperti

```powershell
# installazione senza domande
powershell -ExecutionPolicy Bypass -File installer\Installa.ps1 -Cartella "D:\DOOM MOD" -NonInterattivo -ProjectMalice -AvvioAutomatico

# elenco delle novita' senza aprire la finestra
powershell -ExecutionPolicy Bypass -File "D:\DOOM MOD\Aggiornamenti\Controlla-Mod.ps1" -SoloElenco
```

---

## 8. Problemi frequenti

| Problema | Soluzione |
|---|---|
| *Windows ha protetto il PC* | **Ulteriori informazioni** e poi **Esegui comunque** (vedi il punto 2) |
| La mod parte ma dà *Script error* | La mod potrebbe aver bisogno di un file base. Per esempio, *Complex Doom LCA* richiede anche *Complex Doom*. Leggi la pagina della mod |
| *non riesco a estrarre ...* | Installa [7-Zip](https://www.7-zip.org/) e riprova |
| *nessun file arrivato in Download entro 20 minuti* | Il download da ModDB non è partito o è finito in un'altra cartella. Riprova e controlla che il browser salvi in *Download* |
| *chiudi UZDoom prima di aggiornarlo* | Chiudi il gioco e premi di nuovo **Installa selezionati** |
| La finestra delle novità non compare mai | Controlla `Aggiornamenti\registro.txt`: lì c'è scritto cosa è stato controllato e gli eventuali errori |

---

## 9. Disinstallare

1. Cancella la cartella di installazione (per esempio `DOOM MOD`).
2. Cancella la cartella **DOOM MOD** dal desktop.
3. Se avevi attivato il controllo automatico: `Win + R`, scrivi `shell:startup` e cancella *DOOM MOD - controllo aggiornamenti*.

Non resta nient'altro sul PC: il programma non scrive nel registro di sistema e non installa servizi.
