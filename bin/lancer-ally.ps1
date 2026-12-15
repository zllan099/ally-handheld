# Ally Handheld — lanceur console (sans fenêtre). Le lanceur avec fenêtre est launcher.ps1.
#
# Démarré par Ally Handheld Console.cmd. Lit options.ini et game-dir.txt, vérifie la RAM libre, écrit le profil Ally
# dans settings.ini, sauvegarde les parties, lance bin\jaxe.exe et affiche le bilan de la partie à la fin.
#
# -Bilan [-Log <fichier .log.err>] : affiche seulement le bilan d'une partie (la dernière par défaut).
# -SansJeu : fait tout sauf la vérification de la RAM et le lancement du jeu, et affiche ce qui serait lancé.
param([switch]$Bilan, [string]$Log = '', [switch]$SansJeu)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'ally-commun.ps1')

function Show-AllyBilan([string]$errLog) {
    $couleurs = @{ Normal = 'Gray'; Bon = 'Green'; Moyen = 'Yellow'; Mauvais = 'Red' }
    Write-Host ''
    Write-Host '===== Bilan de la partie =====' -ForegroundColor Cyan
    foreach ($l in (Get-AllyBilan $errLog)) { Write-Host $l.Texte -ForegroundColor $couleurs[$l.Couleur] }
    Write-Host '==============================' -ForegroundColor Cyan
}

if ($Bilan) {
    if (-not $Log) { $Log = Get-AllyDernierJournal; if (-not $Log) { throw "aucune partie dans $AllyLogs" } }
    if (-not (Test-Path -LiteralPath $Log -PathType Leaf)) { throw "pas de journal à $Log" }
    Show-AllyBilan $Log
    exit 0
}

Write-Host "$AllyNom $AllyVersion — par $AllyAuteur" -ForegroundColor Cyan
$lu = Read-AllyOptions
foreach ($w in $lu.Avertissements) { Write-Warning $w }
$opt = $lu.Options
Test-AllyOptions $opt

if ($opt.verif_ram -eq 'on' -and -not $SansJeu) {
    $ram = Get-AllyRam
    Write-Host ('RAM libre : {0:N1} Go' -f $ram.LibreGo)
    if ($ram.Alerte) {
        Write-Host 'Attention : ces applis prennent de la RAM au jeu (grosses saccades sur l''Ally) :' -ForegroundColor Yellow
        foreach ($a in $ram.Applis) { Write-Host ("  {0,-20} {1,6} Mo" -f $a.Nom, $a.Mo) -ForegroundColor Yellow }
        Write-Host 'Ferme-les, puis appuie sur Entrée. (Entrée tout de suite = lancer quand même.)' -ForegroundColor Yellow
        [void](Read-Host)
    }
}

$partie = Start-AllyPartie $opt -SansJeu:$SansJeu
Write-Host "Series S, 720p, FSR $($opt.upscaler), $($opt.images_par_seconde) images/s, génération d'images $($opt.generation_images)"
Write-Host "Textures : budget $($opt.budget_textures) Mo, $($AllyChoix.textures_en_dessous[$opt.textures_en_dessous]), distance $($opt.distance)"
Write-Host "journal : $($partie.Journal)"
if ($SansJeu) {
    Write-Host "essai sans jeu : $($partie.Commande)"
    foreach ($k in $partie.Variables.Keys) { Write-Host "  $k=$($partie.Variables[$k])" }
    exit 0
}
$partie.Process.WaitForExit()
Write-Host "fin du jeu (code $($partie.Process.ExitCode))"
Show-AllyBilan "$($partie.Journal).err"
exit $partie.Process.ExitCode
