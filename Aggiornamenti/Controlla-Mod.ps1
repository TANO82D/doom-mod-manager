# Controlla-Mod.ps1 - cerca aggiornamenti e mod nuove per Doom e le installa
# Fonti: GitHub (UZDoom e altre mod), feed RSS di ModDB, archivio idgames di Doomworld.
# Funziona con Windows PowerShell 5.1 e PowerShell 7.
# Uso:  Controlla-Mod.ps1              mostra sempre la finestra
#       Controlla-Mod.ps1 -Silenzioso  una volta al giorno, finestra solo se c'e' qualcosa di nuovo
#       Controlla-Mod.ps1 -SoloElenco  stampa le novita' senza finestra
param([switch]$Silenzioso, [switch]$SoloElenco)

$ErrorActionPreference = 'Stop'
$Here     = $PSScriptRoot
$Root     = Split-Path $Here -Parent
$FontiF   = Join-Path $Here 'fonti.json'
$StatoF   = Join-Path $Here 'stato.json'
$LogF     = Join-Path $Here 'registro.txt'
$Fonti    = Get-Content $FontiF -Raw | ConvertFrom-Json
if (-not $Fonti.github) { $Fonti | Add-Member -Force github @() }
if (-not $Fonti.moddb)  { $Fonti | Add-Member -Force moddb  @() }
$Download = Join-Path $env:USERPROFILE 'Downloads'
$NomeDesk = if ($Fonti.cartellaDesktop) { $Fonti.cartellaDesktop } else { 'DOOM MOD' }
$Desktop  = Join-Path ([Environment]::GetFolderPath('Desktop')) $NomeDesk
$UA       = @{ 'User-Agent' = 'doom-mod-manager' }
$Parole   = 'monster|monsters|enemy|enemies|bestiary|randomi[sz]er|demon|creature|new weapons|total conversion|megawad|campaign'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Write-Log($t) { "$(Get-Date -f 'yyyy-MM-dd HH:mm')  $t" | Add-Content $LogF -Encoding UTF8 }
function ConvertTo-Hash($o) {
    if ($o -is [System.Management.Automation.PSCustomObject]) { $h = @{}; foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = ConvertTo-Hash $p.Value }; return $h }
    return $o
}
function Save-Fonti { $Fonti | ConvertTo-Json -Depth 6 | Set-Content $FontiF -Encoding UTF8 }

# ---------- stato ----------
if (Test-Path $StatoF) { $Stato = ConvertTo-Hash (Get-Content $StatoF -Raw | ConvertFrom-Json) }
else { $Stato = @{ visti = @{}; versioni = @{}; primoAvvio = $true } }
foreach ($k in 'visti','versioni') { if (-not $Stato[$k]) { $Stato[$k] = @{} } }
function Save-Stato { $Stato | ConvertTo-Json -Depth 6 | Set-Content $StatoF -Encoding UTF8 }

$oggi = Get-Date -f 'yyyy-MM-dd'
if ($Silenzioso -and $Stato.ultimoControllo -eq $oggi) { exit 0 }
$Stato.ultimoControllo = $oggi

# ---------- raccolta novita' ----------
$Novita = New-Object System.Collections.ArrayList
function Add-Novita($tipo, $nome, $dettaglio, $chiave, $azione) {
    if ($Stato.visti.ContainsKey($chiave)) { return }
    [void]$Novita.Add([pscustomobject]@{ Tipo=$tipo; Nome=$nome; Dettaglio=$dettaglio; Chiave=$chiave; Azione=$azione })
}

# GitHub
foreach ($g in $Fonti.github) {
    try {
        if ($g.tipo -eq 'release') {
            $r = Invoke-RestMethod "https://api.github.com/repos/$($g.repo)/releases/latest" -Headers $UA
            $ver = $r.tag_name
            $asset = $r.assets | Where-Object { $_.name -eq $g.asset } | Select-Object -First 1
            if (-not $Stato.versioni[$g.nome]) { $Stato.versioni[$g.nome] = $g.versione }
            if ($Stato.versioni[$g.nome] -ne $ver -and $asset) {
                Add-Novita 'Aggiornamento' $g.nome "Nuova versione $ver (installata: $($Stato.versioni[$g.nome]))" "gh:$($g.repo):$ver" @{ modo='github-release'; url=$asset.browser_download_url; ver=$ver; fonte=$g }
            }
        } else {
            $c = Invoke-RestMethod "https://api.github.com/repos/$($g.repo)/commits/$($g.ramo)" -Headers $UA
            if (-not $Stato.versioni[$g.nome]) { $Stato.versioni[$g.nome] = $g.versione }
            if ($Stato.versioni[$g.nome] -ne $c.sha) {
                $msg = ($c.commit.message -split "`n")[0]
                Add-Novita 'Aggiornamento' $g.nome "Modifica del $(([datetime]$c.commit.author.date).ToString('dd/MM')): $msg" "gh:$($g.repo):$($c.sha)" @{ modo='github-branch'; ver=$c.sha; fonte=$g }
            }
        }
    } catch { Write-Log "GitHub $($g.nome): $($_.Exception.Message)" }
}

function Get-Feed($url) {
    $raw = (curl.exe -s -A 'Mozilla/5.0' $url) -join "`n"
    if (-not $raw.TrimStart().StartsWith('<?xml')) { throw "feed non leggibile: $url" }
    ([xml]$raw).rss.channel.item
}

# ModDB: aggiornamenti delle mod installate
foreach ($m in $Fonti.moddb) {
    try {
        foreach ($it in (Get-Feed "https://rss.moddb.com/mods/$($m.slug)/downloads/feed/rss.xml" | Select-Object -First 5)) {
            if ($Stato.primoAvvio -or $m.nuova) { $Stato.visti[$it.link] = 1; continue }
            Add-Novita 'Aggiornamento' $m.nome "File nuovo su ModDB: $($it.title)" $it.link @{ modo='moddb'; pagina=$it.link; mod=$m }
        }
        if ($m.nuova) { $m.PSObject.Properties.Remove('nuova'); Save-Fonti }
    } catch { Write-Log "ModDB $($m.nome): $($_.Exception.Message)" }
}

# ModDB: mod nuove per Doom II
try {
    $own = @($Fonti.moddb | ForEach-Object { $_.slug })
    foreach ($it in (Get-Feed 'https://rss.moddb.com/games/doom-ii/downloads/feed/rss.xml')) {
        if ($Stato.primoAvvio) { $Stato.visti[$it.link] = 1; continue }
        $slug = if ($it.link -match '/mods/([^/]+)/') { $Matches[1] } else { $null }
        if ($slug -and $own -contains $slug) { continue }
        $stella = if ($it.title -match $Parole) { '[mostri] ' } else { '' }
        Add-Novita 'Nuova mod' $it.title "$stella ModDB, $(if ($slug) { $slug } else { 'doom-ii' }), $(([datetime]$it.pubDate).ToString('dd/MM'))" $it.link @{ modo='moddb'; pagina=$it.link; mod=$null; slug=$slug }
    }
} catch { Write-Log "ModDB Doom II: $($_.Exception.Message)" }

# idgames (Doomworld)
try {
    $lst = (curl.exe -s 'https://www.doomworld.com/idgames/api/api.php?action=latestfiles&limit=15&out=json' | Out-String | ConvertFrom-Json).content.file
    foreach ($f in $lst) {
        $k = "idgames:$($f.id)"
        if ($Stato.primoAvvio) { $Stato.visti[$k] = 1; continue }
        if ($Stato.visti.ContainsKey($k)) { continue }
        $d = (curl.exe -s "https://www.doomworld.com/idgames/api/api.php?action=get&id=$($f.id)&out=json" | Out-String | ConvertFrom-Json).content
        if ($d.dir -notmatch '^levels/doom2?/') { $Stato.visti[$k] = 1; continue }
        $stella = if ("$($d.title) $($f.description)" -match $Parole) { '[mostri] ' } else { '' }
        Add-Novita 'Nuova mod' $d.title "$stella idgames, $($d.dir), $([math]::Round($d.size/1MB,1)) MB" $k @{ modo='idgames'; url="https://youfailit.net/pub/idgames/$($d.dir)$($d.filename)"; file=$d.filename; titolo=$d.title; dir=$d.dir }
    }
} catch { Write-Log "idgames: $($_.Exception.Message)" }

if ($Stato.primoAvvio) { $Stato.primoAvvio = $false; Write-Log 'Primo avvio: registrate le versioni attuali.' }
Save-Stato
if ($Novita.Count -eq 0) { Write-Log 'Nessuna novita.'; if ($Silenzioso -or $SoloElenco) { exit 0 } }
else { Write-Log "Trovate $($Novita.Count) novita'." }
if ($SoloElenco) { $Novita | Format-Table Tipo, Nome, Dettaglio -AutoSize | Out-String -Width 250; exit 0 }

# ---------- installazione ----------
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
. (Join-Path $Here 'Installa-Mod.ps1')

# ---------- finestra ----------
[Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object Windows.Forms.Form -Property @{ Text="DOOM MOD - novita'"; Width=920; Height=580; StartPosition='CenterScreen'; TopMost=$true }
$testo = if ($Novita.Count) { "Trovate $($Novita.Count) novita'. Spunta quelle da installare e premi 'Installa selezionati'. Per i file di ModDB si apre la pagina nel browser: premi Download e lo script installa il file appena arriva nella cartella Download." } else { "Nessuna novita' trovata. E' tutto aggiornato." }
$lab  = New-Object Windows.Forms.Label -Property @{ Left=10; Top=10; Width=880; Height=40; Text=$testo }
$list = New-Object Windows.Forms.ListView -Property @{ Left=10; Top=55; Width=880; Height=410; View='Details'; CheckBoxes=$true; FullRowSelect=$true }
[void]$list.Columns.Add('Tipo',110); [void]$list.Columns.Add('Nome',290); [void]$list.Columns.Add('Dettagli',460)
foreach ($n in $Novita) { $li = New-Object Windows.Forms.ListViewItem($n.Tipo); [void]$li.SubItems.Add($n.Nome); [void]$li.SubItems.Add($n.Dettaglio); $li.Tag = $n; [void]$list.Items.Add($li) }
$bInst  = New-Object Windows.Forms.Button -Property @{ Left=10;  Top=480; Width=200; Height=35; Text='Installa selezionati' }
$bIgn   = New-Object Windows.Forms.Button -Property @{ Left=220; Top=480; Width=250; Height=35; Text='Segna tutto come visto' }
$bClose = New-Object Windows.Forms.Button -Property @{ Left=790; Top=480; Width=100; Height=35; Text='Chiudi' }
$bInst.Add_Click({
    $form.Cursor = 'WaitCursor'
    foreach ($li in @($list.CheckedItems)) {
        $n = $li.Tag
        $li.SubItems[2].Text = 'Installazione in corso...'; [Windows.Forms.Application]::DoEvents()
        try { $res = Install-Novita $n; $li.SubItems[2].Text = "OK: $res"; $Stato.visti[$n.Chiave] = 1; $li.Checked = $false; Write-Log "Installato $($n.Nome): $res" }
        catch { $li.SubItems[2].Text = "ERRORE: $($_.Exception.Message)"; Write-Log "Errore $($n.Nome): $($_.Exception.Message)" }
        Save-Stato; [Windows.Forms.Application]::DoEvents()
    }
    $form.Cursor = 'Default'
})
$bIgn.Add_Click({ foreach ($n in $Novita) { $Stato.visti[$n.Chiave] = 1 }; Save-Stato; $form.Close() })
$bClose.Add_Click({ $form.Close() })
$form.Add_Shown({ $form.WindowState = 'Normal'; $form.Activate() })
$form.Controls.AddRange([Windows.Forms.Control[]]@($lab, $list, $bInst, $bIgn, $bClose))
[void]$form.ShowDialog()
Save-Stato
