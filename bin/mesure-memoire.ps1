# Ally Handheld — relève la mémoire du jeu pendant la partie, toutes les 5 secondes, dans logs\partie-*.memoire.csv.
# Lancé en arrière-plan par Start-AllyPartie (ally-commun.ps1) ; s'arrête tout seul quand le jeu se ferme.
#
# Mêmes chiffres que le Gestionnaire des tâches :
#   - mémoire vidéo du jeu : la part réservée à la carte graphique (« dédiée ») et la part prise sur la RAM (« partagée ») ;
#   - RAM du jeu : sa mémoire privée en RAM (colonne Mémoire du Gestionnaire des tâches) et toute sa mémoire en RAM.
# -Max N : arrête après N relevés (pour les essais).
param([Parameter(Mandatory)][int]$ProcessId, [Parameter(Mandatory)][string]$Fichier, [int]$Intervalle = 5, [int]$Max = 0)
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding $false
[IO.File]::WriteAllText($Fichier, "heure;video_dediee_mo;video_partagee_mo;ram_privee_mo;ram_totale_mo`n", $enc)
$n = 0
while (Get-Process -Id $ProcessId -ErrorAction SilentlyContinue) {
    try {
        $gpu = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUProcessMemory -Filter "Name LIKE 'pid_$($ProcessId)_%'")
        $ram = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess = $ProcessId"
        if ($ram) {
            $ligne = '{0};{1};{2};{3};{4}' -f (Get-Date -Format 'HH:mm:ss'),
                [math]::Round(($gpu | Measure-Object DedicatedUsage -Sum).Sum / 1MB), [math]::Round(($gpu | Measure-Object SharedUsage -Sum).Sum / 1MB),
                [math]::Round($ram.WorkingSetPrivate / 1MB), [math]::Round($ram.WorkingSet / 1MB)
            [IO.File]::AppendAllText($Fichier, "$ligne`n", $enc)
            $n++
            if ($Max -gt 0 -and $n -ge $Max) { break }
        }
    } catch { }
    Start-Sleep -Seconds $Intervalle
}
