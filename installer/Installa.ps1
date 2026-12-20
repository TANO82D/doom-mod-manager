# Installa.ps1 - installer di DOOM Mod Manager
# Prepara una cartella con UZDoom, i WAD originali che hai gia', il controllo aggiornamenti
# e i collegamenti sul desktop. Funziona con Windows PowerShell 5.1 e PowerShell 7.
#
# Uso normale: doppio clic su Installa.bat
# Senza domande: Installa.ps1 -Cartella "D:\DOOM MOD" -NonInterattivo [-ProjectMalice] [-AvvioAutomatico]
param(
    [string]$Cartella,
    [string]$CartellaWad,
    [switch]$NonInterattivo,
    [switch]$ProjectMalice,
    [switch]$AvvioAutomatico,
    [switch]$SenzaCollegamenti
)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Sorgente = Split-Path $PSScriptRoot -Parent
$UA = @{ 'User-Agent' = 'doom-mod-manager' }

function Write-Passo($t) { Write-Host ''; Write-Host "==> $t" -ForegroundColor Red }
function Read-SiNo($domanda, $default) {
    if ($NonInterattivo) { return $default }
    $d = if ($default) { 'S/n' } else { 's/N' }
    $r = Read-Host "$domanda [$d]"
    if (-not $r) { return $default }
    return $r -match '^[sSyY]'
}

Write-Host ''
Write-Host '  ____   ___   ___  __  __   __  __  ___  ____  ' -ForegroundColor Red
Write-Host ' |  _ \ / _ \ / _ \|  \/  | |  \/  |/ _ \|  _ \ ' -ForegroundColor Red
Write-Host ' | | | | | | | | | | |\/| | | |\/| | | | | | | |' -ForegroundColor Red
Write-Host ' | |_| | |_| | |_| | |  | | | |  | | |_| | |_| |' -ForegroundColor Red
Write-Host ' |____/ \___/ \___/|_|  |_| |_|  |_|\___/|____/ ' -ForegroundColor Red
Write-Host '        DOOM Mod Manager - installazione'
Write-Host ''

foreach ($t in 'curl.exe','tar.exe') { if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { throw "Manca ${t}: serve Windows 10 (1803) o piu' recente." } }

# ---------- cartella ----------
if (-not $Cartella) {
    $def = Join-Path $env:USERPROFILE 'DOOM MOD'
    $Cartella = if ($NonInterattivo) { $def } else { $r = Read-Host "Dove installo? [$def]"; if ($r) { $r.Trim('"') } else { $def } }
}
$Root = [IO.Path]::GetFullPath($Cartella)
Write-Passo "Cartella: $Root"
foreach ($d in 'UZDoom','IWAD','Mods\Gameplay','Mods\Campagne','Mods\Conversioni','Mods\Nuove','Launcher','_Archivi','Aggiornamenti') {
    New-Item -ItemType Directory -Force (Join-Path $Root $d) | Out-Null
}

# ---------- funzioni comuni ----------
$Download = Join-Path $env:USERPROFILE 'Downloads'
$Desktop  = Join-Path ([Environment]::GetFolderPath('Desktop')) 'DOOM MOD'
$Stato = @{ visti = @{}; versioni = @{} }
$Fonti = $null
Add-Type -AssemblyName System.Windows.Forms
. (Join-Path $Sorgente 'Aggiornamenti\Installa-Mod.ps1')
if ($SenzaCollegamenti) { function New-Collegamento { } }

# ---------- UZDoom ----------
Write-Passo 'Scarico UZDoom (ultima versione ufficiale da GitHub)'
$rel = Invoke-RestMethod 'https://api.github.com/repos/UZDoom/UZDoom/releases/latest' -Headers $UA
$asset = $rel.assets | Where-Object { $_.name -eq 'Windows-UZDoom-Release-x86_64.zip' } | Select-Object -First 1
if (-not $asset) { throw 'Non trovo il pacchetto Windows di UZDoom nella release.' }
$z = Join-Path $Root "_Archivi\UZDoom-$($rel.tag_name).zip"
Get-File $asset.browser_download_url $z
Expand-Archivio $z (Join-Path $Root 'UZDoom')
$ini = Join-Path $Root 'UZDoom\uzdoom_portable.ini'
if (-not (Test-Path $ini)) { "[GlobalSettings]`r`nqueryiwad=false`r`n" | Set-Content $ini -Encoding ASCII }
Write-Host "    UZDoom $($rel.tag_name) installato."

# ---------- IWAD ----------
Write-Passo 'Cerco i WAD originali di Doom sul PC (Steam, GOG, Xbox, Epic...)'
$nomiIwad = 'doom.wad','doom2.wad','plutonia.wad','tnt.wad','doom2f.wad','doom1.wad'
$radici = New-Object System.Collections.ArrayList
if ($CartellaWad) { [void]$radici.Add($CartellaWad) }
try {
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath
    if ($steam) {
        [void]$radici.Add((Join-Path $steam 'steamapps\common'))
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) { [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"') | ForEach-Object { [void]$radici.Add((Join-Path ($_.Groups[1].Value -replace '\\\\','\') 'steamapps\common')) } }
    }
} catch { }
foreach ($drv in (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -ne $null })) {
    foreach ($sub in 'XboxGames','GOG Games','Program Files (x86)\GOG Galaxy\Games','Program Files\Epic Games','Program Files (x86)\Steam\steamapps\common','Games') {
        $p = Join-Path $drv.Root $sub; if (Test-Path $p) { [void]$radici.Add($p) }
    }
}
$trovati = @{}
foreach ($r in ($radici | Select-Object -Unique)) {
    if (-not (Test-Path $r)) { continue }
    Get-ChildItem $r -Recurse -Depth 5 -File -ErrorAction SilentlyContinue | Where-Object { $nomiIwad -contains $_.Name.ToLower() -and $_.Length -gt 1MB } |
        ForEach-Object { $k = $_.Name.ToLower(); if (-not $trovati[$k] -or $_.FullName -match 'rerelease|Content') { $trovati[$k] = $_.FullName } }
}
if ($trovati.Count -eq 0 -and -not $NonInterattivo) {
    $p = Read-Host 'Non ho trovato DOOM.WAD/DOOM2.WAD. Scrivi la cartella dove li hai (oppure Invio per usare Freedoom, gratuito)'
    if ($p) { Get-ChildItem $p.Trim('"') -Recurse -Depth 3 -File -ErrorAction SilentlyContinue | Where-Object { $nomiIwad -contains $_.Name.ToLower() } | ForEach-Object { $trovati[$_.Name.ToLower()] = $_.FullName } }
}
foreach ($k in $trovati.Keys) { Copy-Item $trovati[$k] (Join-Path $Root "IWAD\$k") -Force; Write-Host "    $k  <-  $($trovati[$k])" }
if (-not $trovati['doom2.wad']) {
    Write-Host '    DOOM2.WAD non trovato: scarico Freedoom (alternativa gratuita e legale) come ripiego.'
    $fr = Invoke-RestMethod 'https://api.github.com/repos/freedoom/freedoom/releases/latest' -Headers $UA
    $fa = $fr.assets | Where-Object { $_.name -match '^freedoom-[\d\.]+\.zip$' } | Select-Object -First 1
    $fz = Join-Path $Root "_Archivi\$($fa.name)"; Get-File $fa.browser_download_url $fz
    $ft = Join-Path $env:TEMP "freedoom_$(Get-Random)"; Expand-Archivio $fz $ft
    Get-ChildItem $ft -Recurse -Filter 'freedoom*.wad' | ForEach-Object { Copy-Item $_.FullName (Join-Path $Root 'IWAD') -Force }
    Remove-Item $ft -Recurse -Force
    Copy-Item (Join-Path $Root 'IWAD\freedoom2.wad') (Join-Path $Root 'IWAD\doom2.wad') -Force
    if (-not $trovati['doom.wad']) { Copy-Item (Join-Path $Root 'IWAD\freedoom1.wad') (Join-Path $Root 'IWAD\doom.wad') -Force }
    Write-Host '    Quando avrai i WAD originali, mettili nella cartella IWAD al posto di quelli di Freedoom.'
}

# ---------- script di aggiornamento ----------
Write-Passo 'Installo il controllo aggiornamenti'
Copy-Item (Join-Path $Sorgente 'Aggiornamenti\Controlla-Mod.ps1'), (Join-Path $Sorgente 'Aggiornamenti\Installa-Mod.ps1') (Join-Path $Root 'Aggiornamenti') -Force
Get-ChildItem (Join-Path $Root 'Aggiornamenti') -Filter *.ps1 | Unblock-File
$fontiF = Join-Path $Root 'Aggiornamenti\fonti.json'
if (Test-Path $fontiF) { $Fonti = Get-Content $fontiF -Raw | ConvertFrom-Json }
else { $Fonti = [pscustomobject]@{ cartellaDesktop = 'DOOM MOD'; github = @(); moddb = @() } }
$Fonti.github = @($Fonti.github | Where-Object { $_.nome -ne 'UZDoom' }) + [pscustomobject]@{ nome='UZDoom'; tipo='release'; repo='UZDoom/UZDoom'; asset='Windows-UZDoom-Release-x86_64.zip'; versione=$rel.tag_name }

# ---------- launcher base ----------
$launch = Join-Path $Root 'Launcher'
if (-not (Get-ChildItem $launch -Filter '00 *')) {
    New-Launcher 'Doom II' 'start "" "UZDoom\uzdoom.exe" -iwad "IWAD\doom2.wad"' '00' | Out-Null
    if (Test-Path (Join-Path $Root 'IWAD\doom.wad')) { New-Launcher 'Ultimate Doom' 'start "" "UZDoom\uzdoom.exe" -iwad "IWAD\doom.wad"' '00' | Out-Null }
}

# ---------- Project Malice (facoltativo) ----------
$conMalice = if ($ProjectMalice) { $true } else { Read-SiNo 'Vuoi installare anche Project Malice (randomizer di mostri, da GitHub)?' $false }
if ($conMalice) {
    Write-Passo 'Scarico Project Malice'
    $c = Invoke-RestMethod 'https://api.github.com/repos/TheBlueSavior/Project-Malice/commits/main' -Headers $UA
    $g = [pscustomobject]@{ nome='Project Malice'; tipo='branch'; repo='TheBlueSavior/Project-Malice'; ramo='main'; versione=$c.sha; cartella='Mods\Gameplay\Project_Malice'; pk3='Project_Malice.pk3' }
    [void](Install-Novita ([pscustomobject]@{ Nome='Project Malice'; Azione=@{ modo='github-branch'; ver=$c.sha; fonte=$g } }))
    $Fonti.github = @($Fonti.github | Where-Object { $_.nome -ne 'Project Malice' }) + $g
    if (-not (Get-ChildItem $launch -Filter '*Project Malice.bat')) {
        New-Launcher 'Project Malice' 'start "" "UZDoom\uzdoom.exe" -iwad "IWAD\doom2.wad" -file "Mods\Gameplay\Project_Malice\Project_Malice.pk3"' | Out-Null
    }
}
$Fonti | ConvertTo-Json -Depth 6 | Set-Content $fontiF -Encoding UTF8

# ---------- collegamenti ----------
if (-not $SenzaCollegamenti) {
    Write-Passo "Creo i collegamenti nella cartella del desktop '$(Split-Path $Desktop -Leaf)'"
    $ps = (Get-Command powershell.exe).Source
    $argsCheck = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$(Join-Path $Root 'Aggiornamenti\Controlla-Mod.ps1')`""
    New-Collegamento $ps 'Controlla aggiornamenti' $argsCheck
    $sh = New-Object -ComObject WScript.Shell
    $l = $sh.CreateShortcut((Join-Path $Desktop 'Cartella mod.lnk')); $l.TargetPath = $Root; $l.Save()

    $avvio = if ($AvvioAutomatico) { $true } else { Read-SiNo "Vuoi che all'accensione del PC controlli le novita' (una volta al giorno, finestra solo se c'e' qualcosa)?" $true }
    $startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'DOOM MOD - controllo aggiornamenti.lnk'
    if ($avvio) {
        $l = $sh.CreateShortcut($startup); $l.TargetPath = $ps; $l.Arguments = "$argsCheck -Silenzioso"; $l.Save()
        Write-Host '    Controllo automatico attivato (si toglie cancellando il collegamento dalla cartella Esecuzione automatica).'
    }
}

# ---------- prima lettura delle fonti ----------
Write-Passo 'Registro lo stato attuale delle fonti (le novita'' arriveranno dal prossimo controllo)'
& (Join-Path $Root 'Aggiornamenti\Controlla-Mod.ps1') -SoloElenco | Out-Null

Write-Host ''
Write-Host "Fatto! Trovi tutto in $Root e sul desktop nella cartella DOOM MOD." -ForegroundColor Green
if (-not $NonInterattivo) { Read-Host 'Premi Invio per chiudere' | Out-Null }
