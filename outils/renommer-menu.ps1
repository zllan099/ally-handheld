# Ally Handheld — renomme le titre du menu F10 du moteur : « jaxe  Paramètres » devient « Ally  Paramètres ».
#
# Seul changement fait à bin\jaxe.exe (jaxe 2026.12.11.1, licence GPL-3.0 ou ultérieure) : les 7 titres du menu F10,
# un par langue, où les 4 octets « jaxe » sont remplacés par les 4 octets « Ally ». Même longueur : rien d'autre ne bouge.
# Code source de jaxe : https://git.gtahub.st/MrEikka/jaxe ; ce script est la modification (voir licences\MOTEUR.txt).
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File outils\renommer-menu.ps1 [-Exe <chemin de jaxe.exe>]
#
# Le moteur original est gardé à côté (jaxe.exe.bak, jamais publié). Refuse tout autre fichier que jaxe 2026.12.11.1.
param([string]$Exe = '')
$ErrorActionPreference = 'Stop'
if (-not $Exe) { $Exe = Join-Path (Split-Path -Parent $PSScriptRoot) 'bin\jaxe.exe' }
$original = '2f2ce2c8a1dc18ee0045a0529815dfd3c11a48de698feb70bd6c538b988518bf'
$renomme = '155d415e835b3fe647ab869cbbc86e940790d2892cb569ba797b75942ebbd30c'
$avant = [Text.Encoding]::ASCII.GetBytes('jaxe  ')
$apres = [Text.Encoding]::ASCII.GetBytes('Ally  ')

function Find-Octets([byte[]]$data, [byte[]]$motif) {
    $trouves = New-Object System.Collections.Generic.List[long]
    $i = 0
    while (($i = [Array]::IndexOf($data, $motif[0], $i)) -ge 0) {
        if ($i + $motif.Length -le $data.Length) {
            $ok = $true
            for ($k = 1; $k -lt $motif.Length; $k++) { if ($data[$i + $k] -ne $motif[$k]) { $ok = $false; break } }
            if ($ok) { $trouves.Add($i) }
        }
        $i++
    }
    , $trouves
}

if (Get-Process jaxe -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq (Resolve-Path -LiteralPath $Exe).Path }) { throw 'le jeu tourne : ferme-le avant de renommer le menu' }
$hash = (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash.ToLowerInvariant()
$data = [IO.File]::ReadAllBytes($Exe)
if ($hash -eq $renomme) { Write-Host "menu déjà renommé ($Exe)"; return }
if ($hash -ne $original) {
    throw "ce n'est pas jaxe 2026.12.11.1 original (SHA-256 $hash) : rien n'est changé"
}
$places = Find-Octets $data $avant
if ($places.Count -ne 7) { throw "7 titres attendus, $($places.Count) trouvés : rien n'est changé" }
foreach ($p in $places) { [Array]::Copy($apres, 0, $data, $p, $apres.Length) }

$copie = "$Exe.bak"
if (-not (Test-Path -LiteralPath $copie)) { Copy-Item -LiteralPath $Exe -Destination $copie }
$tmp = "$Exe.tmp"
[IO.File]::WriteAllBytes($tmp, $data)
Move-Item -LiteralPath $tmp -Destination $Exe -Force
$nouveau = (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host "menu F10 renommé : 7 titres « jaxe » -> « Ally » aux octets $($places -join ', ')"
Write-Host "original gardé : $copie"
Write-Host "SHA-256 du moteur renommé : $nouveau"
