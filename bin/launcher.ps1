# Ally Handheld — lanceur avec fenêtre (démarré par « Ally Handheld Launcher.cmd »).
# Réglages, dossier du jeu, RAM libre, bilan de la dernière partie et bouton JOUER. Le travail est fait par
# ally-commun.ps1, comme pour le lanceur console.
#
# -Test : construit la fenêtre hors de l'écran, en fait une image (-Capture <fichier.png>) et se ferme.
param([switch]$Test, [string]$Capture = '')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
. (Join-Path $PSScriptRoot 'ally-commun.ps1')

# Net sur l'écran de l'Ally (mise à l'échelle 150 %) : la fenêtre gère elle-même sa taille.
Add-Type -Namespace AllyNative -Name Dpi -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
[void][AllyNative.Dpi]::SetProcessDPIAware()
[System.Windows.Forms.Application]::EnableVisualStyles()

function Show-AllyErreur([string]$msg) { [void][System.Windows.Forms.MessageBox]::Show($msg, $AllyNom, 'OK', 'Error') }

try {
    # ---------- Apparence ----------
    # Taille : celle de la mise à l'échelle de Windows, réduite si la fenêtre (1000 x 730) ne tient pas à l'écran
    # (l'Ally en 150 % n'a que 672 points de haut sous la barre des tâches). Les polices suivent la même réduction.
    $g = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero); $dpi = $g.DpiX / 96; $g.Dispose()
    $zone = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $script:echelle = [math]::Min($dpi, [math]::Min(($zone.Height - 10) / 730, ($zone.Width - 10) / 1010))
    $police = $script:echelle / $dpi
    function S([double]$px) { [int][math]::Round($px * $script:echelle) }
    function Couleur($r, $v, $b) { [System.Drawing.Color]::FromArgb($r, $v, $b) }
    function Police([string]$nom, [double]$taille) { New-Object System.Drawing.Font($nom, [float]($taille * $police)) }
    $cFond = Couleur 22 23 28; $cPanneau = Couleur 34 36 43; $cChamp = Couleur 46 48 57
    $cTexte = Couleur 236 236 240; $cDiscret = Couleur 150 154 166; $cAccent = Couleur 255 106 61
    $cBon = Couleur 90 205 125; $cMoyen = Couleur 240 190 70; $cMauvais = Couleur 240 85 85
    $fTitre = Police 'Segoe UI Black' 24
    $fSousTitre = Police 'Segoe UI' 10
    $fSection = Police 'Segoe UI Semibold' 12
    $fNormal = Police 'Segoe UI' 10.5
    $fGros = Police 'Segoe UI Semibold' 18
    $fBouton = Police 'Segoe UI Black' 20
    $fBilan = Police 'Segoe UI' 9.5

    function New-Label($parent, [string]$texte, $x, $y, $w, $h, $font = $fNormal, $couleur = $cTexte) {
        $l = New-Object System.Windows.Forms.Label
        $l.Text = $texte; $l.Font = $font; $l.ForeColor = $couleur; $l.BackColor = [System.Drawing.Color]::Transparent
        $l.Location = New-Object System.Drawing.Point((S $x), (S $y)); $l.Size = New-Object System.Drawing.Size((S $w), (S $h))
        $l.TextAlign = 'MiddleLeft'
        $parent.Controls.Add($l); $l
    }
    function New-Bouton($parent, [string]$texte, $x, $y, $w, $h, $font = $fNormal, $fond = $cChamp) {
        $b = New-Object System.Windows.Forms.Button
        $b.Text = $texte; $b.Font = $font; $b.ForeColor = $cTexte; $b.BackColor = $fond
        $b.FlatStyle = 'Flat'; $b.FlatAppearance.BorderSize = 0; $b.Cursor = 'Hand'
        $b.Location = New-Object System.Drawing.Point((S $x), (S $y)); $b.Size = New-Object System.Drawing.Size((S $w), (S $h))
        $parent.Controls.Add($b); $b
    }
    function New-Panneau($x, $y, $w, $h, [string]$titre) {
        $p = New-Object System.Windows.Forms.Panel
        $p.BackColor = $cPanneau
        $p.Location = New-Object System.Drawing.Point((S $x), (S $y)); $p.Size = New-Object System.Drawing.Size((S $w), (S $h))
        $form.Controls.Add($p)
        [void](New-Label $p $titre 18 10 ($w - 36) 30 $fSection $cAccent)
        $p
    }
    # Liste déroulante : $items = texte affiché -> valeur dans options.ini.
    function New-Choix($parent, [string]$libelle, $y, $items, [string]$valeur, [string]$aide) {
        [void](New-Label $parent $libelle 18 $y 200 34)
        $c = New-Object System.Windows.Forms.ComboBox
        $c.DropDownStyle = 'DropDownList'; $c.Font = $fNormal; $c.FlatStyle = 'Flat'
        $c.BackColor = $cChamp; $c.ForeColor = $cTexte
        $c.Location = New-Object System.Drawing.Point((S 220), (S ($y + 2))); $c.Width = S 330
        $valeurs = New-Object System.Collections.Generic.List[string]
        foreach ($t in $items.Keys) { [void]$c.Items.Add($t); $valeurs.Add([string]$items[$t]) }
        if ($valeurs -notcontains $valeur) { [void]$c.Items.Add("$valeur (de options.ini)"); $valeurs.Add($valeur) }
        $c.Tag = $valeurs
        $c.SelectedIndex = $valeurs.IndexOf($valeur)
        if ($aide) { $script:bulles.SetToolTip($c, $aide) }
        $parent.Controls.Add($c); $c
    }
    function Get-Valeur($c) { $c.Tag[$c.SelectedIndex] }

    # ---------- Fenêtre ----------
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "$AllyNom $AllyVersion"
    $form.BackColor = $cFond; $form.ForeColor = $cTexte
    $form.FormBorderStyle = 'FixedSingle'; $form.MaximizeBox = $false
    $form.ClientSize = New-Object System.Drawing.Size((S 1000), (S 690))
    $form.StartPosition = 'CenterScreen'
    # Icône : ally-handheld.ico à côté du lanceur, sinon dessinée ici (un « A » blanc sur la couleur du lanceur).
    $ico = Join-Path $AllyRacine 'ally-handheld.ico'
    try { $form.Icon = New-Object System.Drawing.Icon($ico) } catch {
        $bmp = New-Object System.Drawing.Bitmap(64, 64)
        $gi = [System.Drawing.Graphics]::FromImage($bmp); $gi.SmoothingMode = 'AntiAlias'; $gi.TextRenderingHint = 'AntiAlias'
        $gi.FillEllipse((New-Object System.Drawing.SolidBrush($cAccent)), 2, 2, 60, 60)
        $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
        $gi.DrawString('A', (New-Object System.Drawing.Font('Segoe UI Black', 30, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)), [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF(0, 2, 64, 64)), $sf)
        $gi.Dispose()
        $form.Icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
    }
    $script:bulles = New-Object System.Windows.Forms.ToolTip
    $script:bulles.AutoPopDelay = 15000

    # En-tête
    [void](New-Label $form 'ALLY HANDHELD' 30 14 520 52 $fTitre $cAccent)
    [void](New-Label $form "version $AllyVersion  ·  par $AllyAuteur" 33 62 520 24 $fSousTitre $cDiscret)
    $l = New-Label $form "ROG Ally Z1 Extreme  ·  Xbox Series S  ·  720p" 560 30 410 30 $fSousTitre $cDiscret
    $l.TextAlign = 'MiddleRight'

    # ---------- Réglages ----------
    $lu = Read-AllyOptions
    $opt = $lu.Options
    $pR = New-Panneau 30 100 570 470 'RÉGLAGES'
    [void](New-Label $pR 'Dossier du jeu' 18 48 200 34)
    $tJeu = New-Object System.Windows.Forms.TextBox
    $tJeu.ReadOnly = $true; $tJeu.Font = $fNormal; $tJeu.BackColor = $cChamp; $tJeu.ForeColor = $cTexte; $tJeu.BorderStyle = 'FixedSingle'
    $tJeu.Location = New-Object System.Drawing.Point((S 220), (S 52)); $tJeu.Width = S 225
    $tJeu.Text = Get-AllyJeuDossier
    $pR.Controls.Add($tJeu)
    $bJeu = New-Bouton $pR 'Choisir…' 452 50 98 32
    $budgets = [ordered]@{ '1600 Mo' = '1600'; '1800 Mo' = '1800'; '2000 Mo (conseillé)' = '2000'; '2200 Mo' = '2200'; '2500 Mo' = '2500' }
    $cBudget = New-Choix $pR 'Budget de textures' 92 $budgets $opt.budget_textures `
        "Mémoire gardée pour les textures. Plus haut = moins de textures en retard, mais plus de RAM prise à Windows (grosses saccades au-delà de 2500)."
    $cTextures = New-Choix $pR 'Détail des textures' 136 ([ordered]@{ '2 niveaux en dessous (conseillé)' = '2'; '1 niveau en dessous' = '1'; 'Pleine qualité' = '0' }) $opt.textures_en_dessous `
        "Chaque niveau en dessous retire environ les trois quarts de la mémoire des textures les plus proches."
    $cDistance = New-Choix $pR "Distance d'affichage" 180 ([ordered]@{ '0.5 (conseillé)' = '0.5'; '0.75' = '0.75'; '1 (celle du jeu)' = '1' }) $opt.distance `
        "Plus court = moins d'objets au loin, donc moins de textures à charger. Plus long = les objets changent de détail plus loin de toi."
    $cFps = New-Choix $pR 'Images par seconde' 224 ([ordered]@{ '30 (conseillé)' = '30'; '40' = '40'; '60' = '60' }) $opt.images_par_seconde `
        "Le maximum visé par le jeu. Sur l'Ally, il calcule environ 18 images/s dans le monde."
    $cFg = New-Choix $pR "Génération d'images" 268 ([ordered]@{ 'Off' = 'off'; 'FSR 2x (plus fluide à l''œil)' = '2x' }) $opt.generation_images `
        "FSR invente une image entre deux vraies : environ deux fois plus d'images affichées. Les commandes restent au rythme des vraies images."
    $cFsr = New-Choix $pR 'Qualité FSR' 312 ([ordered]@{ 'Performance (conseillé)' = 'performance'; 'Équilibré' = 'balanced'; 'Qualité' = 'quality'; 'Ultra performance' = 'ultra-performance' }) $opt.upscaler `
        "Taille de l'image calculée avant d'être agrandie en 720p. Performance = le meilleur compromis sur l'Ally."
    $cAmd = New-Choix $pR 'Correctif plantage AMD' 356 ([ordered]@{ 'Off (conseillé)' = 'off'; 'On (reconstruit les shaders une fois)' = 'on' }) $opt.correctif_amd `
        "Correctif de jaxe pour certains plantages des cartes AMD. Le changer reconstruit tous les shaders une fois (20 à 30 minutes)."
    $kRam = New-Object System.Windows.Forms.CheckBox
    $kRam.Text = 'Vérifier la RAM avant de jouer'; $kRam.Font = $fNormal; $kRam.ForeColor = $cTexte
    $kRam.Location = New-Object System.Drawing.Point((S 18), (S 408)); $kRam.Size = New-Object System.Drawing.Size((S 520), (S 34))
    $kRam.Checked = ($opt.verif_ram -eq 'on')
    $pR.Controls.Add($kRam)

    # ---------- Mémoire ----------
    $pM = New-Panneau 620 100 350 215 'MÉMOIRE'
    $lRam = New-Label $pM 'RAM libre : …' 18 44 320 40 $fGros
    $lApplis = New-Label $pM 'Applis qui prennent de la RAM au jeu :' 18 86 320 24 $fSousTitre $cDiscret
    $lbApplis = New-Object System.Windows.Forms.ListBox
    $lbApplis.Font = $fSousTitre; $lbApplis.BackColor = $cPanneau; $lbApplis.ForeColor = $cMoyen; $lbApplis.BorderStyle = 'None'
    $lbApplis.Location = New-Object System.Drawing.Point((S 18), (S 112)); $lbApplis.Size = New-Object System.Drawing.Size((S 314), (S 90))
    $pM.Controls.Add($lbApplis)

    # ---------- Dernière partie ----------
    $pB = New-Panneau 620 330 350 240 'DERNIÈRE PARTIE'
    $rtBilan = New-Object System.Windows.Forms.RichTextBox
    $rtBilan.ReadOnly = $true; $rtBilan.BorderStyle = 'None'; $rtBilan.Font = $fBilan
    $rtBilan.BackColor = $cPanneau; $rtBilan.ForeColor = $cTexte
    $rtBilan.Location = New-Object System.Drawing.Point((S 18), (S 44)); $rtBilan.Size = New-Object System.Drawing.Size((S 316), (S 184))
    $pB.Controls.Add($rtBilan)

    # ---------- Bas ----------
    $bJouer = New-Bouton $form 'JOUER' 30 588 570 70 $fBouton $cAccent
    $bJournaux = New-Bouton $form 'Journaux' 620 588 170 70 $fNormal
    $bAide = New-Bouton $form 'Aide' 800 588 170 70 $fNormal
    $lEtat = New-Label $form '' 30 660 940 28 $fSousTitre $cDiscret

    # ---------- Comportement ----------
    function Update-AllyRam {
        try {
            $ram = Get-AllyRam
            $lRam.Text = ('RAM libre : {0:N1} Go' -f $ram.LibreGo)
            $lRam.ForeColor = $(if ($ram.LibreGo -lt 5) { $cMoyen } else { $cBon })
            $lbApplis.Items.Clear()
            if ($ram.Applis.Count) { foreach ($a in $ram.Applis) { [void]$lbApplis.Items.Add(('{0}  —  {1} Mo' -f $a.Nom, $a.Mo)) }; $lbApplis.ForeColor = $cMoyen }
            else { [void]$lbApplis.Items.Add('aucune, parfait'); $lbApplis.ForeColor = $cBon }
        } catch { $lRam.Text = 'RAM libre : ?' }
    }
    function Show-AllyBilanFenetre([string]$journal) {
        $rtBilan.Clear()
        if (-not $journal -or -not (Test-Path -LiteralPath $journal)) { $rtBilan.SelectionColor = $cDiscret; $rtBilan.AppendText("Pas encore de partie.`nAppuie sur JOUER !"); return }
        $teintes = @{ Normal = $cTexte; Bon = $cBon; Moyen = $cMoyen; Mauvais = $cMauvais }
        foreach ($l in (Get-AllyBilan $journal)) { $rtBilan.SelectionColor = $teintes[$l.Couleur]; $rtBilan.AppendText($l.Texte + "`n") }
    }
    function Get-AllyOptionsFenetre {
        $o = [ordered]@{}
        $o.budget_textures = Get-Valeur $cBudget; $o.textures_en_dessous = Get-Valeur $cTextures; $o.distance = Get-Valeur $cDistance
        $o.images_par_seconde = Get-Valeur $cFps; $o.generation_images = Get-Valeur $cFg; $o.upscaler = Get-Valeur $cFsr
        $o.correctif_amd = Get-Valeur $cAmd; $o.verif_ram = $(if ($kRam.Checked) { 'on' } else { 'off' })
        $o
    }
    function Update-AllyEtat {
        $ok = Test-AllyJeuDossier $tJeu.Text
        $bJouer.Enabled = $ok -and -not $script:partie
        $bJouer.BackColor = $(if ($bJouer.Enabled) { $cAccent } else { $cChamp })
        if ($script:partie) { return }
        if (-not $ok) { $lEtat.Text = "Choisis le dossier du jeu (celui qui contient $AllyJeuExe)."; $lEtat.ForeColor = $cMoyen }
        elseif (-not (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'jaxe\cache\pipelines'))) { $lEtat.Text = 'Première partie : le jeu prépare ses shaders une fois, 20 à 30 minutes sur l''écran de départ. Laisse-le finir.'; $lEtat.ForeColor = $cMoyen }
        else { $lEtat.Text = "Prêt. Moteur : $AllyMoteur."; $lEtat.ForeColor = $cDiscret }
    }

    $bJeu.Add_Click({
        $d = New-Object System.Windows.Forms.FolderBrowserDialog
        $d.Description = "Choisis le dossier du jeu (celui qui contient $AllyJeuExe)"
        if ($tJeu.Text -and (Test-Path -LiteralPath $tJeu.Text)) { $d.SelectedPath = $tJeu.Text }
        if ($d.ShowDialog($form) -eq 'OK') {
            if (Test-AllyJeuDossier $d.SelectedPath) { Set-AllyJeuDossier $d.SelectedPath; $tJeu.Text = $d.SelectedPath }
            else { Show-AllyErreur "Pas de $AllyJeuExe dans ce dossier.`n$($d.SelectedPath)" }
        }
        Update-AllyEtat
    })
    $bJournaux.Add_Click({ New-Item -ItemType Directory -Force $AllyLogs | Out-Null; Start-Process explorer.exe $AllyLogs })
    $bAide.Add_Click({ $f = Join-Path $AllyRacine 'LISEZ-MOI.txt'; if (Test-Path -LiteralPath $f) { Start-Process notepad.exe "`"$f`"" } })

    $bJouer.Add_Click({
        try {
            $o = Get-AllyOptionsFenetre
            Save-AllyOptions $o
            if ($o.verif_ram -eq 'on') {
                $ram = Get-AllyRam
                if ($ram.Alerte) {
                    $liste = ($ram.Applis | ForEach-Object { "  •  $($_.Nom) : $($_.Mo) Mo" }) -join "`n"
                    $msg = ('RAM libre : {0:N1} Go.' -f $ram.LibreGo) + "`n`n"
                    if ($liste) { $msg += "Ces applis prennent de la RAM au jeu :`n$liste`n`n" }
                    $msg += "Ferme-les pour éviter les grosses saccades.`n`nLancer quand même ?"
                    if ([System.Windows.Forms.MessageBox]::Show($form, $msg, $AllyNom, 'YesNo', 'Warning') -ne 'Yes') { Update-AllyRam; return }
                }
            }
            $script:partie = Start-AllyPartie $o
            foreach ($c in $pR.Controls) { $c.Enabled = $false }
            Update-AllyEtat
            $lEtat.Text = 'Le jeu tourne… Le bilan s''affichera ici à la fin de la partie.'; $lEtat.ForeColor = $cAccent
            $form.WindowState = 'Minimized'
        } catch { $script:partie = $null; Show-AllyErreur "Impossible de lancer le jeu :`n$($_.Exception.Message)"; Update-AllyEtat }
    })

    $minuterie = New-Object System.Windows.Forms.Timer
    $minuterie.Interval = 1000
    $script:tic = 0
    $minuterie.Add_Tick({
        if ($script:partie) {
            if ($script:partie.Process.HasExited) {
                $journal = "$($script:partie.Journal).err"
                $script:partie = $null
                foreach ($c in $pR.Controls) { $c.Enabled = $true }
                $form.WindowState = 'Normal'; $form.Activate()
                Show-AllyBilanFenetre $journal
                Update-AllyRam; Update-AllyEtat
            }
            return
        }
        $script:tic++
        if ($script:tic % 5 -eq 0) { Update-AllyRam }
    })

    $form.Add_Shown({
        $form.ActiveControl = $bJouer
        $tJeu.SelectionStart = 0; $tJeu.SelectionLength = 0
        Update-AllyRam
        Show-AllyBilanFenetre (Get-AllyDernierJournal)
        Update-AllyEtat
        if ($lu.Avertissements.Count) { $lEtat.Text = $lu.Avertissements[0]; $lEtat.ForeColor = $cMoyen }
        $minuterie.Start()
        if ($Test) {
            if ($Capture) {
                $img = New-Object System.Drawing.Bitmap($form.Width, $form.Height)
                $form.DrawToBitmap($img, (New-Object System.Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
                $img.Save($Capture, [System.Drawing.Imaging.ImageFormat]::Png); $img.Dispose()
            }
            $form.Close()
        }
    })
    $form.Add_FormClosing({
        if ($script:partie -and -not $Test) {
            if ([System.Windows.Forms.MessageBox]::Show($form, 'Le jeu tourne encore. Fermer le lanceur quand même ? (le jeu continue)', $AllyNom, 'YesNo', 'Question') -ne 'Yes') { $_.Cancel = $true }
        }
    })

    if ($Test) {
        # Hors de l'écran : rien ne s'affiche chez l'utilisateur.
        $form.StartPosition = 'Manual'; $form.Location = New-Object System.Drawing.Point(-5000, -5000); $form.ShowInTaskbar = $false
    }
    $script:partie = $null
    [void]$form.ShowDialog()
    $minuterie.Stop()
    if ($Test) {
        Write-Output ('fenêtre OK : échelle {0:N2}, {1} éléments dans Réglages, budget {2}, génération {3}, bouton JOUER actif : {4}' -f $script:echelle, $pR.Controls.Count, (Get-Valeur $cBudget), (Get-Valeur $cFg), $bJouer.Enabled)
        Write-Output "bilan affiché :"; $rtBilan.Lines | ForEach-Object { Write-Output "  $_" }
        Write-Output "état : $($lEtat.Text)"
    }
} catch {
    if ($Test) { throw }
    Show-AllyErreur "Le lanceur a rencontré une erreur :`n$($_.Exception.Message)`n`nTu peux jouer avec Ally Handheld Console.cmd en attendant."
}
