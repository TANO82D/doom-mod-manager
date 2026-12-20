# Installa-Mod.ps1 - funzioni di installazione usate da Controlla-Mod.ps1 e dall'installer
# Richiede: $Root, $Download, $Desktop, $Stato, $Fonti (opzionale), $UA

$Archivi = Join-Path $Root '_Archivi'
$EstGioco = '.pk3','.wad','.pk7','.ipk3','.deh','.bex'

function Get-NomePulito($s) { (($s -replace '[^\w\s\-\.\(\)]', '') -replace '\s+', ' ').Trim().TrimEnd('.') }

# Crea un pk3 (zip) da una cartella con i percorsi interni scritti con "/" come vuole il motore
function New-Pk3($cartella, $pk3) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    if (Test-Path $pk3) { Remove-Item $pk3 -Force }
    $zip = [IO.Compression.ZipFile]::Open($pk3, 'Create')
    try {
        $base = (Resolve-Path $cartella).Path.TrimEnd('\') + '\'
        foreach ($f in Get-ChildItem $cartella -Recurse -File) {
            $nome = $f.FullName.Substring($base.Length).Replace('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $nome, 'Fastest')
        }
    } finally { $zip.Dispose() }
}

function Expand-Archivio($file, $dest) {
    New-Item -ItemType Directory -Force $dest | Out-Null
    $ext = [IO.Path]::GetExtension($file).ToLower()
    if ($EstGioco -contains $ext) { Copy-Item $file $dest; return }
    tar -xf $file -C $dest 2>$null
    if ($LASTEXITCODE -ne 0) {
        $unrar = 'C:\Program Files\WinRAR\UnRAR.exe'
        $sevenz = 'C:\Program Files\7-Zip\7z.exe'
        if (Test-Path $sevenz) { & $sevenz x -y "-o$dest" $file | Out-Null; if ($LASTEXITCODE -eq 0) { return } }
        if ($ext -eq '.rar' -and (Test-Path $unrar)) { & $unrar x -o+ -inul $file "$dest\"; if ($LASTEXITCODE -eq 0) { return } }
        throw "non riesco a estrarre $([IO.Path]::GetFileName($file)) (installa 7-Zip e riprova)"
    }
}

# File di gioco al livello meno profondo che ne contiene (salta extra/addon opzionali e i file del motore)
function Get-FileGioco($dir) {
    $dir = (Resolve-Path $dir).Path.TrimEnd('\')
    $all = @(Get-ChildItem $dir -Recurse -File | Where-Object {
        $EstGioco -contains $_.Extension.ToLower() -and
        $_.FullName -notmatch '\\(addons?|optional|extras?|not official[^\\]*|dev[^\\]*|source|resources)\\' -and
        $_.Name -notmatch '^(freedoom\d?|doom2?|tnt|plutonia|heretic|hexen|gzdoom|uzdoom|lights|brightmaps|game_support|game_widescreen_gfx)\.(wad|pk3)$'
    })
    if ($all.Count -eq 0) { return @() }
    $prof = { param($f) ($f.FullName.Substring($dir.Length) -split '\\').Count }
    $min = ($all | ForEach-Object { & $prof $_ } | Measure-Object -Minimum).Minimum
    @($all | Where-Object { (& $prof $_) -eq $min } | Sort-Object Name)
}

function Get-ProssimoNumero {
    $n = Get-ChildItem (Join-Path $Root 'Launcher') -Filter *.bat | ForEach-Object { if ($_.Name -match '^(\d+)') { [int]$Matches[1] } } | Measure-Object -Maximum
    '{0:D2}' -f ([int]$n.Maximum + 1)
}

function New-Collegamento($destinazione, $titolo, $argomenti, $icona) {
    New-Item -ItemType Directory -Force $Desktop | Out-Null
    $sh = New-Object -ComObject WScript.Shell
    $l = $sh.CreateShortcut((Join-Path $Desktop "$titolo.lnk"))
    $l.TargetPath = $destinazione
    if ($argomenti) { $l.Arguments = $argomenti }
    $l.WorkingDirectory = Split-Path $destinazione
    if ($destinazione -like '*.bat') { $l.WindowStyle = 7 }
    $l.IconLocation = if ($icona) { $icona } else { "$(Join-Path $Root 'UZDoom\uzdoom.exe'),0" }
    $l.Save()
}

function New-Launcher($titolo, $corpo, $numero) {
    if (-not $numero) { $numero = Get-ProssimoNumero }
    $bat = Join-Path (Join-Path $Root 'Launcher') "$numero $titolo.bat"
    "@echo off`r`nrem $titolo - creato il $(Get-Date -f 'dd/MM/yyyy')`r`ncd /d `"%~dp0..`"`r`n$corpo`r`n" | Set-Content $bat -Encoding ASCII
    New-Collegamento $bat $titolo
    $bat
}

# Installa un archivio come mod nuova in Mods\Nuove\<nome>. Restituisce un testo; in $script:Ultima i dettagli.
function Install-Archivio($file, $nome, $iwad) {
    if (-not $iwad) { $iwad = 'doom2.wad' }
    $nome = Get-NomePulito $nome
    $dest = Join-Path $Root "Mods\Nuove\$nome"
    if (Test-Path $dest) { $nome = "$nome $(Get-Date -f 'yyyyMMdd-HHmm')"; $dest = Join-Path $Root "Mods\Nuove\$nome" }
    Expand-Archivio $file $dest
    $script:Ultima = @{ cartella = "Mods\Nuove\$nome"; launcher = $nome; standalone = $false }
    $files = Get-FileGioco $dest
    if ($files.Count -eq 0) {
        $script:Ultima.standalone = $true
        $b = Get-ChildItem $dest -Recurse -Filter *.bat | Select-Object -First 1
        if ($b) {
            New-Launcher $nome "cd /d `"$($b.DirectoryName)`"`r`ncall `"$($b.Name)`"" | Out-Null
            return "standalone, installata in Mods\Nuove\$nome"
        }
        New-Launcher $nome "start `"`" explorer `"$dest`"" | Out-Null
        return "scaricata in Mods\Nuove\$nome; non ho trovato cosa avviare, il collegamento apre la cartella"
    }
    $rel  = { param($f) $f.FullName.Substring($Root.Length).TrimStart('\') }
    $wads = @($files | Where-Object { '.deh','.bex' -notcontains $_.Extension.ToLower() } | ForEach-Object { "`"$(& $rel $_)`"" })
    $dehs = @($files | Where-Object { '.deh','.bex' -contains $_.Extension.ToLower() } | ForEach-Object { "-deh `"$(& $rel $_)`"" })
    $cmd = "start `"`" `"UZDoom\uzdoom.exe`" -iwad `"IWAD\$iwad`""
    if ($wads.Count) { $cmd += " -file $($wads -join ' ')" }
    if ($dehs.Count) { $cmd += " $($dehs -join ' ')" }
    New-Launcher $nome $cmd | Out-Null
    "installata in Mods\Nuove\$nome ($($files.Count) file)"
}

function Get-Radice($nomeFile) { ([IO.Path]::GetFileNameWithoutExtension($nomeFile).ToLower() -replace '[\s_\-\.\(\)\[\]]*v?\d+([._]\d+)*[a-z]?\b', '' -replace '[^a-z]', '') }

# Aggiorna una mod gia' installata sostituendo i file con lo stesso nome base
function Update-ModEsistente($file, $mod) {
    if ($mod.standalone -or -not $mod.cartella) { return (Install-Archivio $file "$($mod.nome) $(Get-Date -f 'yyyy-MM-dd')") + ' (versione nuova messa accanto alla vecchia)' }
    $tmp = Join-Path $env:TEMP "doommod_$(Get-Random)"
    Expand-Archivio $file $tmp
    $nuovi = Get-FileGioco $tmp
    $cart = Join-Path $Root $mod.cartella
    $bat  = Get-ChildItem (Join-Path $Root 'Launcher') -Filter "*$($mod.launcher).bat" | Select-Object -First 1
    $sostituiti = 0
    foreach ($n in $nuovi) {
        $vec = Get-ChildItem $cart -File | Where-Object { (Get-Radice $_.Name) -eq (Get-Radice $n.Name) -and $_.Extension -eq $n.Extension } | Select-Object -First 1
        if (-not $vec) { continue }
        $old = Join-Path $Archivi 'vecchie versioni'
        New-Item -ItemType Directory -Force $old | Out-Null
        Move-Item $vec.FullName $old -Force
        Copy-Item $n.FullName $cart -Force
        if ($bat) { (Get-Content $bat.FullName -Raw).Replace($vec.Name, $n.Name) | Set-Content $bat.FullName -Encoding ASCII -NoNewline }
        $sostituiti++
    }
    Remove-Item $tmp -Recurse -Force
    if ($sostituiti -eq 0) { return (Install-Archivio $file "$($mod.nome) $(Get-Date -f 'yyyy-MM-dd')") + ' (non riconosciuta come aggiornamento, messa accanto)' }
    "aggiornati $sostituiti file, launcher sistemato"
}

# Aspetta un file nuovo nella cartella Download (fino a 20 minuti)
function Wait-Download($dopo) {
    $limite = (Get-Date).AddMinutes(20)
    while ((Get-Date) -lt $limite) {
        $f = Get-ChildItem $Download -File | Where-Object {
            $_.CreationTime -gt $dopo -and '.zip','.rar','.7z','.pk3','.wad','.pk7' -contains $_.Extension.ToLower() } |
            Sort-Object CreationTime | Select-Object -First 1
        if ($f) { $s1 = $f.Length; Start-Sleep 3; $f.Refresh(); if ($f.Length -eq $s1) { return $f.FullName } }
        [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 700
    }
    throw 'nessun file arrivato in Download entro 20 minuti'
}

function Save-InArchivi($file) {
    New-Item -ItemType Directory -Force $Archivi | Out-Null
    $t = Join-Path $Archivi ([IO.Path]::GetFileName($file))
    Move-Item $file $t -Force; $t
}

function Get-File($url, $dest) {
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    curl.exe -sSL -A 'doom-mod-manager' -o $dest $url
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $dest)) { throw "download fallito: $url" }
}

function Install-Novita($n) {
    $a = $n.Azione
    switch ($a.modo) {
        'github-release' {
            if (Get-Process uzdoom -ErrorAction SilentlyContinue) { throw 'chiudi UZDoom prima di aggiornarlo' }
            $z = Join-Path $Archivi "UZDoom-$($a.ver).zip"; Get-File $a.url $z
            $tmp = Join-Path $env:TEMP "uzd_$(Get-Random)"; Expand-Archivio $z $tmp
            Copy-Item "$tmp\*" (Join-Path $Root 'UZDoom') -Recurse -Force; Remove-Item $tmp -Recurse -Force
            $Stato.versioni[$a.fonte.nome] = $a.ver
            return "UZDoom aggiornato alla $($a.ver)"
        }
        'github-branch' {
            $g = $a.fonte
            $z = Join-Path $Archivi "$($g.nome -replace '\W','_')-$($a.ver.Substring(0,7)).zip"
            Get-File "https://github.com/$($g.repo)/archive/refs/heads/$($g.ramo).zip" $z
            $tmp = Join-Path $env:TEMP "gh_$(Get-Random)"; Expand-Archivio $z $tmp
            $src = (Get-ChildItem $tmp -Directory | Select-Object -First 1).FullName
            New-Item -ItemType Directory -Force (Join-Path $Root $g.cartella) | Out-Null
            New-Pk3 $src (Join-Path $Root "$($g.cartella)\$($g.pk3)")
            Remove-Item $tmp -Recurse -Force
            $Stato.versioni[$g.nome] = $a.ver
            return "$($g.nome) aggiornato all'ultima versione"
        }
        'idgames' {
            $f = Join-Path $Archivi $a.file; Get-File $a.url $f
            $iw = if ($a.dir -match '^levels/doom/') { 'doom.wad' } else { 'doom2.wad' }
            return Install-Archivio $f $a.titolo $iw
        }
        'moddb' {
            $inizio = Get-Date
            Start-Process $a.pagina
            $f = Save-InArchivi (Wait-Download $inizio)
            if ($a.mod) { return Update-ModEsistente $f $a.mod }
            $r = Install-Archivio $f $n.Nome
            # da ora in poi segue anche gli aggiornamenti di questa mod
            if ($a.slug -and $Fonti -and -not ($Fonti.moddb | Where-Object { $_.slug -eq $a.slug })) {
                $nuova = [pscustomobject]@{ nome = $script:Ultima.launcher; slug = $a.slug; cartella = $script:Ultima.cartella; launcher = $script:Ultima.launcher; standalone = $script:Ultima.standalone; nuova = $true }
                $Fonti.moddb = @($Fonti.moddb) + $nuova
                Save-Fonti
            }
            return $r
        }
    }
}
