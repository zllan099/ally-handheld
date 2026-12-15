# Ally Handheld — lanceur console (sans fenêtre). Le lanceur avec fenêtre est launcher.ps1.
#
# Démarré par Ally Handheld Console.cmd. Lit options.ini et game-dir.txt, vérifie la RAM libre, écrit le profil Ally
# dans settings.ini, sauvegarde les parties, lance bin\jaxe.exe et affiche le bilan de la partie à la fin.
#
# -Bilan [-Log <fichier .log.err>] : affiche seulement le bilan d'une partie (la dernière par défaut).
# -SansJeu : fait tout sauf la vérification de la RAM et le lancement du jeu, et affiche ce qui serait lancé.
# -Langue fr|en : cette langue pour cette fois (sinon celle d'options.ini).
param([switch]$Bilan, [string]$Log = '', [switch]$SansJeu, [ValidateSet('', 'auto', 'fr', 'en')][string]$Langue = '')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ally-commun.ps1')

$lu = Read-AllyOptions
$opt = $lu.Options
if ($Langue) { Set-AllyLangue $Langue }

function Show-AllyBilan([string]$errLog) {
    $couleurs = @{ Normal = 'Gray'; Bon = 'Green'; Moyen = 'Yellow'; Mauvais = 'Red' }
    $titre = T 'console.bilan'
    Write-Host ''
    Write-Host $titre -ForegroundColor Cyan
    foreach ($l in (Get-AllyBilan $errLog)) { Write-Host $l.Texte -ForegroundColor $couleurs[$l.Couleur] }
    Write-Host ('=' * $titre.Length) -ForegroundColor Cyan
}

if ($Bilan) {
    if (-not $Log) { $Log = Get-AllyDernierJournal; if (-not $Log) { throw (T 'console.aucune' $AllyLogs) } }
    if (-not (Test-Path -LiteralPath $Log -PathType Leaf)) { throw (T 'console.pasjournal' $Log) }
    Show-AllyBilan $Log
    exit 0
}

Write-Host (T 'console.titre' $AllyNom $AllyVersion $AllyAuteur) -ForegroundColor Cyan
foreach ($w in $lu.Avertissements) { Write-Warning $w }
Test-AllyOptions $opt

if ($opt.verif_ram -eq 'on' -and -not $SansJeu) {
    $ram = Get-AllyRam
    Write-Host (T 'console.ram' $ram.LibreGo)
    if ($ram.Alerte) {
        Write-Host (T 'console.attention') -ForegroundColor Yellow
        foreach ($a in $ram.Applis) { Write-Host (T 'console.appli' $a.Nom $a.Mo) -ForegroundColor Yellow }
        Write-Host (T 'console.ferme') -ForegroundColor Yellow
        [void](Read-Host)
    }
}

$partie = Start-AllyPartie $opt -SansJeu:$SansJeu
Write-Host (T 'console.resume' $opt.upscaler $opt.images_par_seconde $opt.generation_images $opt.anti_lag)
Write-Host (T 'console.textures' $opt.budget_textures $AllyChoix.textures_en_dessous[$opt.textures_en_dessous] $opt.distance)
Write-Host (T 'console.journal' $partie.Journal)
if ($SansJeu) {
    Write-Host (T 'console.essai' $partie.Commande)
    foreach ($k in $partie.Variables.Keys) { Write-Host "  $k=$($partie.Variables[$k])" }
    exit 0
}
$partie.Process.WaitForExit()
Write-Host (T 'console.fin' $partie.Process.ExitCode)
Show-AllyBilan "$($partie.Journal).err"
exit $partie.Process.ExitCode
