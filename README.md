# DOOM Mod Manager

Installer e gestore di mod per **Doom / Doom II** su Windows, basato sul source port [UZDoom](https://github.com/UZDoom/UZDoom).

*English summary at the bottom.*

📖 **[Guida completa passo passo, con screenshot](docs/GUIDA.md)**

## ❤️ Why this project exists, and a big thank you

The Doom community has spent three decades doing something remarkable: keeping the **original Doom**, the very game
so many of us grew up with, alive, fresh and surprising. New monsters, new weapons, whole new campaigns and total
conversions are released every year, for free, by talented people who do it purely out of passion.

DOOM Mod Manager was created for fans who love that work but are **less comfortable with the technical side**:
finding the right source port, locating the WAD files, extracting archives and writing command lines.
It takes care of those steps so that anyone can simply double-click and enjoy what the modders have built.

**This tool does not contain or redistribute anyone's work.** Every mod is downloaded from its author's official page,
so the creators keep full control and receive the downloads, views and feedback they deserve.

Our heartfelt thanks go to:

- **Every mod, map and megawad author** whose work is published on [ModDB](https://www.moddb.com/games/doom-ii/mods),
  [idgames / Doomworld](https://www.doomworld.com/idgames/) and GitHub. You are the reason Doom never died.
- **TheBlueSavior**, creator of [Project Malice](https://github.com/TheBlueSavior/Project-Malice).
- **The [UZDoom](https://github.com/UZDoom/UZDoom) developers**, and everyone who worked on ZDoom and GZDoom before them.
- **The [Freedoom](https://freedoom.github.io/) project**, for giving everyone a free way to play.
- **id Software**, for creating Doom and releasing its source code in 1997.

If you enjoy a mod, please visit its page, leave a comment or a rating, and support its author. 🤘

![Finestra delle novità](docs/img/03-finestra-aggiornamenti.jpg)

## Cosa fa

- **Installa UZDoom** (ultima versione ufficiale da GitHub) in una cartella portatile.
- **Trova i WAD originali** che possiedi già (Steam, GOG, Xbox / Game Pass, Epic) e li copia nella cartella `IWAD`.
  Se non li trova usa [Freedoom](https://freedoom.github.io/), l'alternativa gratuita.
- Crea una **cartella sul desktop** con un collegamento per ogni mod.
- **Controlla le novità** con una finestra grafica:
  - aggiornamenti di UZDoom e delle mod su GitHub (scaricati e installati da soli);
  - aggiornamenti delle mod installate da **ModDB** e mod nuove per Doom II;
  - nuove WAD caricate su **idgames** (Doomworld), installate da sole.
  - Le voci che parlano di mostri o nemici nuovi sono segnate con `[mostri]`.
- **Installa le mod con un clic**: estrae l'archivio, trova i file `.wad` / `.pk3`, crea il `.bat` di avvio e il collegamento.
  Gli aggiornamenti sostituiscono il file vecchio, che finisce in `_Archivi\vecchie versioni`.
- Facoltativo: controllo automatico all'accensione del PC, una volta al giorno.

> ModDB è protetto contro i download automatici. Per i file di ModDB il programma apre la pagina nel browser:
> premi **Download** e il programma installa il file appena arriva nella cartella Download.

## Dove trovare i WAD originali

`DOOM.WAD` e `DOOM2.WAD` si ottengono comprando **DOOM + DOOM II**:
[Steam](https://store.steampowered.com/app/2280/DOOM__DOOM_II/) ·
[GOG](https://www.gog.com/en/game/doom_doom_ii) ·
[Xbox / PC Game Pass](https://www.xbox.com/games/store/doom-doom-ii/9P46M5JQ2PTF) ·
[tutti i negozi, Epic compreso (Bethesda)](https://doom.bethesda.net/doom_doomii).
Basta installare il gioco: l'installer trova i WAD da solo. Alternativa gratuita: [Freedoom](https://freedoom.github.io/download.html).

## Installazione

1. Scarica il repository: pulsante verde **Code → Download ZIP**, poi estrai lo zip.
2. Fai doppio clic su **`Installa.bat`**.
3. Rispondi alle domande: cartella di installazione, Project Malice sì/no, controllo automatico sì/no.

Requisiti: Windows 10 (1803 o più recente) o Windows 11. Non serve installare altro.
Per gli archivi `.rar` / `.7z` più nuovi conviene avere [7-Zip](https://www.7-zip.org/).

Installazione senza domande:

```powershell
powershell -ExecutionPolicy Bypass -File installer\Installa.ps1 -Cartella "D:\DOOM MOD" -NonInterattivo -ProjectMalice -AvvioAutomatico
```

## Struttura dopo l'installazione

```
DOOM MOD\
  UZDoom\           motore (portatile: impostazioni in uzdoom_portable.ini)
  IWAD\             doom.wad, doom2.wad (i tuoi) oppure Freedoom
  Mods\Gameplay\    mod che cambiano mostri e armi
  Mods\Campagne\    megawad e campagne
  Mods\Conversioni\ conversioni totali
  Mods\Nuove\       mod installate dal controllo aggiornamenti
  Launcher\         un .bat per ogni mod
  Aggiornamenti\    Controlla-Mod.ps1, fonti.json (fonti seguite), stato.json, registro.txt
  _Archivi\         archivi scaricati e versioni vecchie
```

Per seguire gli aggiornamenti di una mod che hai installato a mano, aggiungila a `Aggiornamenti\fonti.json`:

```json
{ "nome": "Helleruption", "slug": "helleruption", "cartella": "Mods\\Gameplay\\Helleruption", "launcher": "Helleruption" }
```

`slug` è la parte dell'indirizzo ModDB dopo `/mods/`. Le mod installate dalla finestra vengono aggiunte da sole.

## Disinstallazione

Cancella la cartella di installazione, la cartella `DOOM MOD` sul desktop e, se l'hai attivato,
il collegamento `DOOM MOD - controllo aggiornamenti` nella cartella Esecuzione automatica (`shell:startup`).

## Note legali

Questo progetto **non contiene** file di gioco commerciali né mod di altri autori: scarica tutto dalle fonti ufficiali
(GitHub, ModDB, idgames) al momento dell'installazione. I WAD originali di Doom vanno acquistati (Steam, GOG, Xbox...).
Doom è un marchio di id Software / ZeniMax; questo progetto non è affiliato con loro.

---

## English

Windows installer and mod manager for Doom / Doom II built on UZDoom. It installs the latest UZDoom, finds the IWADs you
already own (Steam, GOG, Xbox, Epic; falls back to Freedoom), creates desktop shortcuts, and opens a window that lists
updates and new releases from GitHub, ModDB and idgames. GitHub and idgames files install automatically. For ModDB, the
page opens in your browser: press Download and the file installs as soon as it lands in your Downloads folder.
Run `Installa.bat` to install. MIT licensed. No commercial game data or third-party mods are included.
