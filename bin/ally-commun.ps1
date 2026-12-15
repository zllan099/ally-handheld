# Ally Handheld — code commun au lanceur avec fenêtre (launcher.ps1) et au lanceur console (lancer-ally.ps1).
# Chargé par « . ally-commun.ps1 » : il ne fait rien tout seul.

$AllyNom = 'Ally Handheld'
$AllyVersion = '2.1'
$AllyAuteur = 'VramZero'
$AllyMoteur = 'jaxe 2026.12.11.1'
$AllyTitre = '7952987A'
$AllyJeuExe = 'game_scarlett_master.exe'

$AllyBin = $PSScriptRoot
$AllyRacine = Split-Path -Parent $AllyBin
$AllyData = Join-Path $AllyRacine "data\$AllyTitre"
$AllyLogs = Join-Path $AllyRacine 'logs'
$AllyIni = Join-Path $AllyRacine 'options.ini'
$AllyJeuFichier = Join-Path $AllyRacine 'game-dir.txt'

# Textes en français et en anglais : T 'clé'.
. (Join-Path $AllyBin 'ally-textes.ps1')

# Couleurs du lanceur, données aussi au menu F10 et au panneau F9 du jeu (#RRGGBB).
$AllyCouleurAccent = '#FF6A3D'
$AllyCouleurFond = '#16171C'

# ---------- Options (options.ini) : valeur par défaut et valeurs permises ----------
$AllyDefauts = [ordered]@{
    budget_textures = '2000'; textures_en_dessous = '2'; distance = '0.5'; images_par_seconde = '30'
    generation_images = 'off'; upscaler = 'performance'; anti_lag = 'on'; correctif_amd = 'off'; verif_ram = 'on'
    langue = 'auto'
}
$AllyChoix = [ordered]@{
    textures_en_dessous = [ordered]@{ '2' = '2 levels down'; '1' = '1 level down'; '0' = 'full' }
    distance = @('0.5', '0.75', '1')
    images_par_seconde = @('30', '40', '60')
    generation_images = @('off', '2x')
    upscaler = [ordered]@{ 'performance' = 'performance'; 'balanced' = 'balanced'; 'quality' = 'quality'; 'ultra-performance' = 'ultra performance' }
    anti_lag = @('on', 'off')
    correctif_amd = @('off', 'on')
    verif_ram = @('on', 'off')
    langue = @('auto', 'fr', 'en')
}

# Réglages du jeu fixés pour la ROG Ally (Z1 Extreme, Radeon 780M, 16 Go partagés avec Windows), écrits dans
# settings.ini à chaque partie. Ils réduisent ce que le jeu demande en mémoire, pour que les textures tiennent
# dans le budget sans prendre la RAM de Windows.
$AllyProfil = [ordered]@{
    resolution = '1280x720'; display_mode = 'borderless'; fsr_version = '3.1'; ultrawide = 'off'
    upscaler_sharpening = '0.3'; motion_blur = 'off'; grass_lod = '0.5'
    texture_quality = 'low'; texture_streaming_quality = 'low'; ped_max_texture_quality = 'low'
    ped_prop_max_texture_quality = 'low'; vehicle_max_texture_quality = 'low'; hair_gpu_memory_budget = 'low'
    bvh_quality = 'low'; rt_dynamic_shadows = 'off'; directional_shadow_quality = 'low'; local_shadow_quality = 'low'
    shadow_soft_shadows = 'low'; world_height_shadow_quality = '0'; directional_screen_space_shadow_quality = '0'
    # Illumination globale : medium, comme le profil Low end de jaxe (en low, la lumière qui rebondit scintille ;
    # test du 2026-12-15 : contours bleus autour des objets la nuit avec low).
    global_illumination_quality = 'medium'; lighting_quality = 'low'; reflection_quality = 'low'; mirror_quality = 'low'
    volumetrics_quality = 'low'; volumetrics_lighting_quality = 'low'; particle_quality = 'low'
    subsurface_scatter_quality = 'low'; alpha_transmission = 'low'; decal_quality = 'low'; deepsurface_quality = 'low'
    fur_display_quality = 'low'; pom_quality = 'low'; tree_quality = 'low'; tree_tessellation_enabled = 'off'
    timecycle_quality = 'low'; ssro_sample_count = '1'; map_msaa = 'off'; transfer_queues_enabled = 'off'
    water_lighting_quality = 'low'; water_simulation_quality = 'low'; water_surface_wave_sim_quality = 'low'
}

function Read-AllyOptions {
    $opt = [ordered]@{}
    foreach ($k in $AllyDefauts.Keys) { $opt[$k] = $AllyDefauts[$k] }
    $inconnues = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $AllyIni) {
        foreach ($line in [IO.File]::ReadAllLines($AllyIni)) {
            $t = ($line -replace ';.*$', '').Trim()
            if (-not $t) { continue }
            $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
            if ($null -eq $v -or -not $opt.Contains($k)) { $inconnues.Add($line); continue }
            $opt[$k] = $v
        }
    }
    # La langue d'abord : les avertissements sont écrits dans celle-ci.
    Set-AllyLangue $opt.langue
    $warn = New-Object System.Collections.Generic.List[string]
    foreach ($line in $inconnues) { $warn.Add((T 'opt.inconnue' $line)) }
    [pscustomobject]@{ Options = $opt; Avertissements = $warn }
}

# Lève une erreur (dans la langue choisie) si une valeur n'est pas permise.
function Test-AllyOptions($opt) {
    $b = "$($opt.budget_textures)"
    if ($b -notmatch '^\d+$' -or [int]$b -lt 1200 -or [int]$b -gt 3000) { throw (T 'opt.budget' $b) }
    foreach ($k in $AllyChoix.Keys) {
        $c = $AllyChoix[$k]
        $permis = if ($c -is [System.Collections.IDictionary]) { @($c.Keys) } else { @($c) }
        if ($permis -notcontains "$($opt[$k])") { throw (T 'opt.valeur' $k ($permis -join ', ') $opt[$k]) }
    }
}

# Réécrit les valeurs dans options.ini en gardant ses commentaires (une option absente est ajoutée à la fin).
function Save-AllyOptions($opt) {
    Test-AllyOptions $opt
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $AllyIni) { foreach ($l in [IO.File]::ReadAllLines($AllyIni)) { $lines.Add($l) } }
    foreach ($k in $opt.Keys) {
        $i = -1
        for ($n = $lines.Count - 1; $n -ge 0; $n--) { if ($lines[$n] -match "^[ \t]*$([regex]::Escape($k))[ \t]*=") { $i = $n; break } }
        if ($i -ge 0) { $lines[$i] = "$k = $($opt[$k])" } else { $lines.Add("$k = $($opt[$k])") }
    }
    [IO.File]::WriteAllText($AllyIni, (($lines -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding $false))
}

# ---------- Le jeu ----------
function Get-AllyJeuDossier {
    if (-not (Test-Path -LiteralPath $AllyJeuFichier)) { return '' }
    "$(Get-Content -LiteralPath $AllyJeuFichier -TotalCount 1)".Trim()
}
function Test-AllyJeuDossier([string]$dir) {
    $dir -and (Test-Path -LiteralPath (Join-Path $dir $AllyJeuExe) -PathType Leaf)
}
function Set-AllyJeuDossier([string]$dir) {
    if (-not (Test-AllyJeuDossier $dir)) { throw (T 'jeu.pasexe' $AllyJeuExe $dir) }
    [IO.File]::WriteAllText($AllyJeuFichier, "$dir`r`n", (New-Object System.Text.UTF8Encoding $false))
}

# ---------- RAM : sur l'Ally, la RAM de Windows et celle de la carte graphique sont les mêmes ----------
$AllyApplisGourmandes = 'chrome', 'msedge', 'firefox', 'opera', 'brave', 'discord', 'steam', 'steamwebhelper',
    'epicgameslauncher', 'claude', 'luatools', 'spotify', 'parsecd', 'ms-teams', 'teams'
function Get-AllyRam {
    $libre = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
    $applis = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $AllyApplisGourmandes -contains $_.ProcessName.ToLowerInvariant() } |
        Group-Object ProcessName | ForEach-Object { [pscustomobject]@{ Nom = $_.Name; Mo = [int](($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB) } } |
        Sort-Object Mo -Descending)
    [pscustomobject]@{ LibreGo = $libre; Applis = $applis; Alerte = ($applis.Count -gt 0 -or $libre -lt 5) }
}

# ---------- Préparation d'une partie ----------
# Écrit le profil Ally et les options dans settings.ini (le menu F10 peut les changer pendant la partie).
function Set-AllyReglagesJeu($opt) {
    $fg = $opt.generation_images -eq '2x'
    $want = [ordered]@{}
    foreach ($k in $AllyProfil.Keys) { $want[$k] = $AllyProfil[$k] }
    $want.upscaler_mode = $AllyChoix.upscaler[$opt.upscaler]
    $want.frame_rate = $opt.images_par_seconde
    $want.texture_detail = $AllyChoix.textures_en_dessous[$opt.textures_en_dessous]
    $want.lod_scale = $opt.distance
    $want.frame_generator = 'fsr'
    $want.frame_generation = $(if ($fg) { '2x' } else { 'off' })
    $want.frame_gen = $(if ($fg) { 'fsr 3.1 2x' } else { 'off' })
    # AMD Anti-Lag 2 : seulement par settings.ini (pas de JAXE_ANTILAG2), pour que le menu F10 puisse le changer en partie.
    $want.anti_lag = $opt.anti_lag
    # Langue du menu F10 du jeu : celle du lanceur (le menu peut la changer en partie).
    $want.language = $script:AllyLangue
    $file = Join-Path $AllyData 'settings.ini'
    New-Item -ItemType Directory -Force $AllyData | Out-Null
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $file) { foreach ($l in [IO.File]::ReadAllLines($file)) { $lines.Add($l) } }
    if (-not $lines.Count) { $lines.Add('[untested]') }
    foreach ($k in $want.Keys) {
        $i = -1
        for ($n = $lines.Count - 1; $n -ge 0; $n--) { if ($lines[$n] -match "^[ \t]*$([regex]::Escape($k))[ \t]*=") { $i = $n; break } }
        if ($i -ge 0) { $lines[$i] = "$k = $($want[$k])" } else { $lines.Add("$k = $($want[$k])") }
    }
    [IO.File]::WriteAllText($file, (($lines -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding $false))
    $want
}

# Copie des sauvegardes avant chaque partie (les 3 plus récentes sont gardées).
function Backup-AllySauvegardes {
    $saves = Join-Path $AllyData 'saves'
    if (-not (Test-Path -LiteralPath $saves -PathType Container) -or -not @(Get-ChildItem -LiteralPath $saves -Force).Count) { return }
    $bk = Join-Path $AllyData 'auto-backups'
    New-Item -ItemType Directory -Force $bk | Out-Null
    Copy-Item -LiteralPath $saves -Destination (Join-Path $bk "save-$(Get-Date -Format 'yyyyMMdd-HHmmss')") -Recurse -Force
    Get-ChildItem -LiteralPath $bk -Directory -Filter 'save-*' | Sort-Object Name -Descending | Select-Object -Skip 3 | Remove-Item -Recurse -Force
}

# Variables du moteur pour cette partie : seulement celles-ci, rien d'hérité.
function Set-AllyVariables($opt, [string]$gameDir) {
    Get-ChildItem env: | Where-Object Name -match '^JAXE_' | ForEach-Object { Remove-Item "env:$($_.Name)" }
    $v = [ordered]@{
        JAXE_GAME_DIR = $gameDir
        # Le cache de shaders par défaut du moteur : partagé avec une installation de jaxe 12.11.1.
        JAXE_CACHE_DIR = Join-Path $env:LOCALAPPDATA 'jaxe\cache'
        JAXE_DATA_DIR = Join-Path $AllyRacine 'data'
        JAXE_FSR_PATH = Join-Path $AllyBin 'fsr'; JAXE_DLSS_PATH = Join-Path $AllyBin 'dlss'; JAXE_XESS_PATH = Join-Path $AllyBin 'xess'
        JAXE_RELEASE = '2026.12.11.1'
        JAXE_DISPLAY_MODE = 'borderless'; JAXE_CONTROLS = 'auto'; JAXE_UPSCALER = 'fsr'
        # Radeon 780M = RDNA 3 : chaque barrière envoyée comme le jeu la demande (plantages 0x887A0005).
        JAXE_BARRIER_DEDUP = '0'
        # 16 fils sur le Z1 Extreme.
        JAXE_WAIT_SPIN_US = '50'; JAXE_JOIN_WAKE = '1'; JAXE_DSTORAGE_WORKERS = '8'
        JAXE_MEMORY_ORPHANS = '1'
        # Fait partie de la clé du cache de shaders.
        JAXE_SHADER_OPT = '200959'; JAXE_FEED_DIRECT = '1'
        JAXE_LOAD_RESET = '0'; JAXE_PIPELINE_SMOOTH = '1'
        # Pas de mods injectés : moins de RAM.
        JAXE_NO_MODS = '1'
        # Menu F10 et panneau F9 aux couleurs d'Ally : aspect sombre du moteur, accent orange, fond graphite.
        JAXE_THEME = 'red'; JAXE_THEME_ACCENT = $AllyCouleurAccent; JAXE_THEME_BG = $AllyCouleurFond
    }
    # Correctif plantage AMD : change les shaders traduits, donc les reconstruit une fois.
    if ($opt.correctif_amd -eq 'on') { $v.JAXE_HEAP_FIRST_LANE = '1'; $v.JAXE_MESH_COUNTS = 'exact' } else { $v.JAXE_HEAP_FIRST_LANE = '0' }
    if ($opt.generation_images -eq '2x') {
        $v.JAXE_FRAME_GENERATION = '2x'; $v.JAXE_FRAME_GENERATOR = 'fsr'; $v.JAXE_FSR_FG_VERSION = '3.1'; $v.JAXE_EVEN_PACING = '1'
    }
    foreach ($k in $v.Keys) { Set-Item "env:$k" ([string]$v[$k]) }
    $v
}

# Prépare tout et lance le moteur sans attendre. Rend le processus et le journal.
function Start-AllyPartie($opt, [switch]$SansJeu) {
    Test-AllyOptions $opt
    $gameDir = Get-AllyJeuDossier
    if (-not (Test-AllyJeuDossier $gameDir)) { throw (T 'jeu.introuvable' $AllyJeuExe) }
    $exe = Join-Path $AllyBin 'jaxe.exe'
    if (-not (Test-Path -LiteralPath $exe)) { throw (T 'jeu.moteur') }
    if (Get-Process jaxe -ErrorAction SilentlyContinue) { throw (T 'jeu.dejala') }
    New-Item -ItemType Directory -Force $AllyLogs | Out-Null
    $want = Set-AllyReglagesJeu $opt
    if (-not $SansJeu) { Backup-AllySauvegardes }
    $vars = Set-AllyVariables $opt $gameDir
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $log = Join-Path $AllyLogs "partie-$stamp.log"
    $title = Join-Path $gameDir $AllyJeuExe
    $argsJeu = @('run', "`"$title`"", '--execute', '--console', 'series-s', '--stream-budget', $opt.budget_textures, '--', '-skipToIIS')
    @("$AllyNom $AllyVersion | moteur $AllyMoteur | $(Get-Date -Format 'yyyy-MM-dd HH:mm')", "commande : $($argsJeu -join ' ')") +
        ($want.GetEnumerator() | ForEach-Object { "jeu : $($_.Key) = $($_.Value)" }) +
        ($vars.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) |
        Set-Content -LiteralPath (Join-Path $AllyLogs "reglages-$stamp.txt") -Encoding UTF8
    if ($SansJeu) { return [pscustomobject]@{ Process = $null; Journal = $log; Commande = "$exe $($argsJeu -join ' ')"; Variables = $vars } }
    $p = Start-Process -FilePath $exe -WorkingDirectory $AllyRacine -ArgumentList $argsJeu -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    $null = $p.Handle
    # Relevé de la mémoire vidéo et de la RAM du jeu pendant la partie (fenêtre cachée, s'arrête avec le jeu).
    $releve = Join-Path $AllyBin 'mesure-memoire.ps1'
    if (Test-Path -LiteralPath $releve) {
        try {
            Start-Process -FilePath 'powershell.exe' -WindowStyle Hidden -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass',
                '-File', "`"$releve`"", '-ProcessId', $p.Id, '-Fichier', "`"$(Get-AllyFichierMemoire "$log.err")`"") | Out-Null
        } catch { }
    }
    [pscustomobject]@{ Process = $p; Journal = $log; Commande = "$exe $($argsJeu -join ' ')"; Variables = $vars }
}

# logs\partie-<date>.log.err -> logs\partie-<date>.memoire.csv
function Get-AllyFichierMemoire([string]$errLog) { $errLog -replace '\.log(\.err)?$', '.memoire.csv' }

# Résumé du relevé : moyenne et plus haut, en Mo. $null si la partie n'a pas été relevée.
function Get-AllyMemoire([string]$errLog) {
    $csv = Get-AllyFichierMemoire $errLog
    if (-not (Test-Path -LiteralPath $csv -PathType Leaf)) { return $null }
    $rel = @(Import-Csv -LiteralPath $csv -Delimiter ';' | ForEach-Object {
        $d = [int]$_.video_dediee_mo; $s = [int]$_.video_partagee_mo
        [pscustomobject]@{ Dediee = $d; Partagee = $s; Video = $d + $s; Ram = [int]$_.ram_privee_mo }
    })
    if (-not $rel.Count) { return $null }
    $pic = $rel | Sort-Object Video -Descending | Select-Object -First 1
    [pscustomobject]@{
        Releves = $rel.Count
        VideoMoy = ($rel | Measure-Object Video -Average).Average; VideoMax = $pic.Video; VideoMaxDediee = $pic.Dediee; VideoMaxPartagee = $pic.Partagee
        RamMoy = ($rel | Measure-Object Ram -Average).Average; RamMax = ($rel | Measure-Object Ram -Maximum).Maximum
    }
}

# ---------- Bilan d'une partie, lu dans le journal du moteur ----------
function Get-AllyDernierJournal {
    $last = Get-ChildItem -LiteralPath $AllyLogs -Filter 'partie-*.log.err' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($last) { $last.FullName } else { '' }
}

# Rend des lignes { Texte; Couleur } (Couleur : Normal, Bon, Moyen, Mauvais).
function Get-AllyBilan([string]$errLog) {
    $esc = [char]27
    $fps = New-Object System.Collections.Generic.List[double]
    $prep = New-Object System.Collections.Generic.List[double]
    $resident = New-Object System.Collections.Generic.List[int]
    $long = 0; $worst = 0.0; $full = 0; $crash = $false
    foreach ($raw in [IO.File]::ReadLines($errLog)) {
        $line = $raw -replace "$esc\[[0-9;]*m", ''
        if ($line -match 'jaxe_gpu::host: ([\d.]+) fps, [\d.]+ ms/frame \(([\d.]+) ms preparing.*\), (\d+) draws/frame') {
            # Plus de 1000 objets dessinés : le monde est à l'écran (pas un menu ni un chargement).
            if ([int]$Matches[3] -gt 1000) { $fps.Add([double]$Matches[1]); $prep.Add([double]$Matches[2]) }
        } elseif ($line -match 'times between presents .*longest ([\d.]+);') {
            $v = [double]$Matches[1]
            if ($v -gt 500) { $long++ }
            if ($v -gt $worst) { $worst = $v }
        } elseif ($line -match 'streamed memory: .*pool full at') {
            $full++
        } elseif ($line -match 'process (\d+) MB private and resident') {
            $resident.Add([int]$Matches[1])
        } elseif ($line -match 'device removed|host GPU failure') {
            $crash = $true
        }
    }
    $out = New-Object System.Collections.Generic.List[object]
    function Add-Ligne($t, $c = 'Normal') { $out.Add([pscustomobject]@{ Texte = $t; Couleur = $c }) }
    Add-Ligne (T 'bilan.partie' ([IO.Path]::GetFileName($errLog) -replace '\.log\.err$', ''))
    if ($fps.Count) {
        $f = ($fps | Measure-Object -Average).Average
        $p = ($prep | Measure-Object -Average).Average
        Add-Ligne (T 'bilan.monde' $f ($fps.Count * 5 / 60) $p)
    } else {
        Add-Ligne (T 'bilan.monde.aucun') 'Moyen'
    }
    if ($full -eq 0) { Add-Ligne (T 'bilan.budget.ok') 'Bon' }
    else { Add-Ligne (T 'bilan.budget.plein' $full) 'Moyen' }
    $c = if ($long -eq 0) { 'Bon' } elseif ($long -le 5) { 'Moyen' } else { 'Mauvais' }
    Add-Ligne (T 'bilan.longues' $long ($worst / 1000)) $c
    # Windows a repris de la RAM au jeu si sa mémoire en RAM (journal du moteur) est tombée sous 500 Mo.
    $repris = $resident.Count -and ($resident | Measure-Object -Minimum).Minimum -lt 500
    $note = $(if ($repris) { T 'bilan.repris' } else { '' })
    $go = { param($mo) T 'bilan.go' ($mo / 1024) }
    $mem = Get-AllyMemoire $errLog
    if ($mem) {
        if ($mem.VideoMax -le 0) { Add-Ligne (T 'bilan.video.na') 'Normal' }
        else { Add-Ligne (T 'bilan.video' (& $go $mem.VideoMoy) (& $go $mem.VideoMax) (& $go $mem.VideoMaxDediee) (& $go $mem.VideoMaxPartagee)) }
        $c = if ($repris) { 'Mauvais' } else { 'Normal' }
        Add-Ligne (T 'bilan.ram' (& $go $mem.RamMoy) (& $go $mem.RamMax) $note) $c
    } else {
        Add-Ligne (T 'bilan.video.pasreleve') 'Normal'
        if ($resident.Count) {
            $min = ($resident | Measure-Object -Minimum).Minimum
            $max = ($resident | Measure-Object -Maximum).Maximum
            $c = if ($repris) { 'Mauvais' } else { 'Normal' }
            Add-Ligne (T 'bilan.ram.journal' (& $go $min) (& $go $max) $note) $c
        }
    }
    if ($crash) { Add-Ligne (T 'bilan.plantage') 'Mauvais' }
    # Une valeur de settings.ini que le moteur ne connaît pas est ignorée : il le dit dans ses journaux.
    $ignored = @(foreach ($f in @(($errLog -replace '\.err$', ''), $errLog) | Select-Object -Unique) {
        if (Test-Path -LiteralPath $f -PathType Leaf) { Select-String -LiteralPath $f -Pattern 'settings.*ignored' | ForEach-Object { ($_.Line -replace "$esc\[[0-9;]*m", '').Trim() } }
    })
    if ($ignored.Count) {
        Add-Ligne (T 'bilan.ignores' $ignored.Count) 'Moyen'
        $ignored | Select-Object -First 8 | ForEach-Object { Add-Ligne "  $_" 'Moyen' }
    }
    , $out
}
