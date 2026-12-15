# Ally Handheld — fabrique la version à publier, à côté de ce pack : Ally-Handheld-release\
#   ally-handheld-v<version>\    le dossier propre (sans tes sauvegardes, journaux, chemins ni réglages perso)
#   ally-handheld-v<version>.zip le même, zippé
#   SHA256SUMS.txt                l'empreinte du zip, pour que les gens vérifient leur téléchargement
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File outils\faire-release.ps1
param([string]$Sortie = '')
$ErrorActionPreference = 'Stop'
$pack = Split-Path -Parent $PSScriptRoot
. (Join-Path $pack 'bin\ally-commun.ps1')
if (-not $Sortie) { $Sortie = Join-Path (Split-Path -Parent $pack) 'Ally-Handheld-release' }
if ($AllyAuteur -eq 'TON_PSEUDO') { Write-Warning "l'auteur est encore TON_PSEUDO : mets ton pseudo dans bin\ally-commun.ps1 et LISEZ-MOI.txt" }

$nom = "ally-handheld-v$AllyVersion"
$dest = Join-Path $Sortie $nom
$zip = Join-Path $Sortie "$nom.zip"
New-Item -ItemType Directory -Force $Sortie | Out-Null
# Seulement ce que ce script a fabriqué lui-même la fois d'avant.
if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
New-Item -ItemType Directory -Force $dest | Out-Null

# Le moteur livré doit être celui décrit dans licences\MOTEUR.txt : jaxe 2026.12.11.1 avec le menu F10 renommé.
$moteur = (Get-FileHash -LiteralPath (Join-Path $pack 'bin\jaxe.exe') -Algorithm SHA256).Hash.ToLowerInvariant()
if ($moteur -ne '155d415e835b3fe647ab869cbbc86e940790d2892cb569ba797b75942ebbd30c') { throw "bin\jaxe.exe n'est pas le moteur renommé décrit dans licences\MOTEUR.txt : lance d'abord outils\renommer-menu.ps1" }

# Ce qui part dans la version publique : rien de data\, logs\, game-dir.txt, des .bak ni de outils\.
Copy-Item -LiteralPath (Join-Path $pack 'bin') -Destination $dest -Recurse
# (Filtre par Where-Object : avec -LiteralPath, PowerShell 5.1 ignore -Include et prendrait tous les fichiers.)
Get-ChildItem -LiteralPath (Join-Path $dest 'bin') -Recurse -File | Where-Object { '.log', '.bak', '.tmp' -contains $_.Extension } | Remove-Item -Force
Copy-Item -LiteralPath (Join-Path $pack 'licences') -Destination $dest -Recurse
foreach ($f in 'Ally Handheld Launcher.cmd', 'Ally Handheld Console.cmd', 'ally-handheld.ico', 'LISEZ-MOI.txt', 'READ-ME.txt', 'CHANGELOG.md') { Copy-Item -LiteralPath (Join-Path $pack $f) -Destination $dest }
[IO.File]::WriteAllText((Join-Path $dest 'version.txt'), "$AllyVersion`r`n", (New-Object System.Text.UTF8Encoding $false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'options.modele.ini') -Destination (Join-Path $dest 'options.ini')
Copy-Item -LiteralPath (Join-Path $pack 'LICENSE') -Destination (Join-Path $dest 'LICENSE.txt')

# Contrôle : aucune donnée perso dans les fichiers texte (nom d'utilisateur, chemins de ce PC, dossier du jeu).
$perso = @([regex]::Escape($env:USERNAME), [regex]::Escape($env:USERPROFILE), 'C:\\Users\\', '\\Downloads\\')
$jeu = Get-AllyJeuDossier
if ($jeu) { $perso += [regex]::Escape((Split-Path -Leaf $jeu)) }
$trouve = @(Get-ChildItem -LiteralPath $dest -Recurse -File | Where-Object { '.ps1', '.cmd', '.txt', '.ini', '.md', '.json' -contains $_.Extension } |
    Select-String -Pattern ($perso -join '|') | ForEach-Object { "$($_.Path.Substring($dest.Length + 1)):$($_.LineNumber): $($_.Line.Trim())" })
if ($trouve.Count) { $trouve | ForEach-Object { Write-Host $_ -ForegroundColor Red }; throw "données perso trouvées dans la version publique ($($trouve.Count)) : rien n'est zippé" }
$interdit = @('data', 'logs', 'game-dir.txt', 'outils') | Where-Object { Test-Path -LiteralPath (Join-Path $dest $_) }
if ($interdit) { throw "présent dans la version publique : $($interdit -join ', ')" }
# Contrôle : chaque fichier de bin\ est identique à celui du pack.
$binPack = Join-Path $pack 'bin'
$manque = @(Get-ChildItem -LiteralPath $binPack -Recurse -File | Where-Object { '.log', '.bak', '.tmp' -notcontains $_.Extension } | Where-Object {
    $copie = Join-Path $dest ('bin' + $_.FullName.Substring($binPack.Length))
    -not (Test-Path -LiteralPath $copie) -or (Get-FileHash -LiteralPath $copie).Hash -ne (Get-FileHash -LiteralPath $_.FullName).Hash })
if ($manque.Count) { throw "fichiers de bin\ absents ou différents dans la version publique : $($manque.Count)" }

Compress-Archive -LiteralPath $dest -DestinationPath $zip -CompressionLevel Optimal
$h = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText((Join-Path $Sortie 'SHA256SUMS.txt'), "$h  $nom.zip`n", (New-Object System.Text.UTF8Encoding $false))

$taille = (Get-ChildItem -LiteralPath $dest -Recurse -File | Measure-Object Length -Sum).Sum
Write-Host "Version publique : $dest ($([math]::Round($taille / 1MB)) Mo, $(@(Get-ChildItem -LiteralPath $dest -Recurse -File).Count) fichiers)"
Write-Host "Zip : $zip ($([math]::Round((Get-Item -LiteralPath $zip).Length / 1MB)) Mo)"
Write-Host "SHA-256 : $h"
Write-Host "Auteur : $AllyAuteur   Contrôle données perso : OK"
