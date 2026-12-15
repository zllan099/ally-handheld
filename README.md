# Ally Handheld

**Jouer en mode Xbox Series S sur ROG Ally Z1 Extreme, sans débordement de mémoire.**

Un lanceur et un profil de réglages pour le moteur [jaxe](https://git.gtahub.st/MrEikka/jaxe), pensés pour les 16 Go que l'Ally partage entre Windows et sa carte graphique. Les textures restent dans leur budget et Windows ne reprend plus la mémoire du jeu, donc plus de grosses saccades.

![Le lanceur Ally Handheld](docs/launcher.png)

### [⬇ Télécharger la dernière version](../../releases/latest)

> Aucun fichier du jeu n'est fourni : il te faut ta propre copie (le dossier qui contient `game_scarlett_master.exe`, titre `7952987A`).

---

## Sommaire

- [Installation](#installation)
- [Les réglages](#les-réglages)
- [Le bilan de partie](#le-bilan-de-partie)
- [Comment ça marche](#comment-ça-marche)
- [Résultats mesurés](#résultats-mesurés)
- [En cas de problème](#en-cas-de-problème)
- [Pour les développeurs](#pour-les-développeurs)
- [Licences](#licences)

---

## Installation

**Il te faut :** une ROG Ally Z1 Extreme (ou un PC portable avec Radeon 780M et 16 Go), Windows 11 et le pilote AMD à jour, et ta copie du jeu.

1. Télécharge `ally-handheld-v2.0.zip` dans les [Releases](../../releases/latest).
2. Clic droit sur le zip, **Propriétés**, coche **Débloquer**, puis OK. Sinon Windows peut bloquer les fichiers extraits.
3. Clic droit, **Extraire tout**, dans un dossier à toi. Pas dans le dossier du jeu.
4. Double-clique sur **`Ally Handheld Launcher.cmd`**.
5. **Choisir…** : sélectionne le dossier du jeu.
6. Ferme Chrome, Discord, Steam et les autres applis lourdes (le lanceur te montre lesquelles sont ouvertes), puis appuie sur **JOUER**.

> **Première partie :** le moteur prépare les shaders une seule fois, **20 à 30 minutes** sur l'écran de départ. Laisse-le finir. Les parties suivantes démarrent vite.

Vérifier le téléchargement (facultatif) : compare le résultat de cette commande avec `SHA256SUMS.txt` de la Release.

```powershell
Get-FileHash .\ally-handheld-v2.0.zip -Algorithm SHA256
```

Conseillé : mode **Turbo** sur secteur dans Armoury Crate.

---

## Les réglages

Tout se règle dans le lanceur. Les choix sont gardés dans `options.ini` et réappliqués à chaque partie.

| Réglage | Conseillé | Ce que ça change |
|---|---|---|
| Budget de textures | **2000 Mo** | Mémoire gardée pour les textures. Plus haut = moins de textures en retard, mais plus de RAM prise à Windows. |
| Détail des textures | **2 niveaux en dessous** | Chaque niveau en dessous retire environ les trois quarts de la mémoire des textures proches. |
| Distance d'affichage | **0.5** | Plus court = moins d'objets détaillés au loin, donc moins de textures à charger. |
| Images par seconde | **30** | Le maximum visé par le jeu. |
| Génération d'images | Off | **FSR 2x** invente une image entre deux vraies : environ deux fois plus d'images affichées. Les commandes restent au rythme des vraies images. |
| Qualité FSR | **Performance** | Taille de l'image calculée avant d'être agrandie en 720p. |
| Correctif plantage AMD | Off | Correctif de jaxe pour certains plantages AMD. Le changer reconstruit les shaders une fois. |
| Vérifier la RAM | On | Prévient avant de lancer si la RAM libre est basse ou si des applis lourdes sont ouvertes. |

Le menu **F10** du jeu peut changer les réglages pendant une partie ; ceux du lanceur reviennent à la partie suivante.

---

## Le bilan de partie

À la fin de chaque partie, le lanceur lit le journal du moteur et affiche :

- les **images par seconde** calculées dans le monde (les menus et chargements ne comptent pas) ;
- combien de fois le **budget de textures** a été plein ;
- les **grosses saccades** (images de plus d'une demi-seconde) et la pire ;
- la **mémoire du jeu en RAM**, et si Windows lui en a repris ;
- les plantages de la carte graphique et les réglages ignorés par le moteur.

Comment l'utiliser :
- budget souvent plein, textures en retard : monte le budget à 2200 ;
- grosses saccades qui reviennent : redescends à 1800 et ferme les autres applis.

---

## Comment ça marche

### Le problème

Sur l'Ally, il n'y a qu'une seule mémoire de 16 Go. Une partie est réservée à la carte graphique et le reste va à Windows. Le moteur garde les textures dans un **budget** (`--stream-budget`) :

- **budget trop petit** : le jeu demande plus de textures que le budget, elles arrivent en retard (flou, objets qui apparaissent tard) ;
- **budget trop grand** : le jeu prend la RAM dont Windows a besoin, Windows lui reprend de la mémoire en pleine partie, et ça donne des saccades de plusieurs secondes.

Monter le budget ne règle donc rien. Ce pack fait l'inverse : il **réduit ce que le jeu demande**, puis règle le budget juste à cette demande.

### Ce que fait le lanceur à chaque partie

```
Ally Handheld Launcher.cmd ──► bin/launcher.ps1    (fenêtre)
Ally Handheld Console.cmd  ──► bin/lancer-ally.ps1 (console)
                                     │
                                     ▼
                           bin/ally-commun.ps1  (tout le travail)
                                     │
        ┌────────────────────────────┼───────────────────────────┐
        ▼                            ▼                           ▼
data/7952987A/settings.ini   variables JAXE_*           bin/jaxe.exe run <jeu>
(profil Ally)                (seulement celles-ci)      --console series-s
                                                        --stream-budget 2000
```

1. **Lit `options.ini`** et vérifie chaque valeur.
2. **Écrit le profil Ally dans `settings.ini`** : 720p, textures 2 niveaux en dessous, distance 0.5, et une quarantaine de réglages au minimum :
   - textures des personnages, véhicules, accessoires et cheveux ;
   - ombres, lumière volumétrique, structures du ray tracing ;
   - arbres, eau, particules, décalques.
   Le ray tracing ne peut pas être coupé (l'éclairage devient noir) : sa qualité est mise au minimum.
3. **Copie les sauvegardes** dans `data/7952987A/auto-backups` (les 3 dernières).
4. **Prépare les variables du moteur.** Il efface tous les `JAXE_*` hérités et ne garde que les siens :
   - `JAXE_BARRIER_DEDUP=0` : la Radeon 780M (RDNA 3) plante si des barrières GPU sont fusionnées ;
   - `JAXE_DSTORAGE_WORKERS=8`, `JAXE_WAIT_SPIN_US=50`, `JAXE_JOIN_WAKE=1` : réglés pour les 16 fils du Z1 Extreme ;
   - `JAXE_NO_MODS=1` : pas de mods injectés, moins de RAM ;
   - `JAXE_SHADER_OPT=200959` : fait partie de la clé du cache de shaders, ne pas changer ;
   - avec la génération d'images : `JAXE_FRAME_GENERATION=2x`, FSR 3.1, `JAXE_EVEN_PACING=1`.
5. **Lance `jaxe.exe`** en mode Series S avec le budget choisi, et enregistre un journal par partie dans `logs/`, avec un fichier `reglages-*.txt` qui note exactement ce qui a été lancé.
6. **Lit le journal** à la fin et affiche le bilan.

Le cache de shaders est celui du moteur, dans `%LOCALAPPDATA%\jaxe\cache` : il est partagé avec une installation de jaxe 2026.12.11.1.

---

## Résultats mesurés

Sur une ROG Ally Z1 Extreme, 720p, FSR Performance, dans le monde ouvert :

| Configuration | Images/s calculées | Ce qui se passe |
|---|---|---|
| Budget 6000 Mo | ~10 | Windows reprend la mémoire du jeu en continu |
| Budget 3000 Mo | variable | 38 saccades de plus d'une demi-seconde |
| Budget 1600 Mo + profil | ~18 | budget toujours plein, textures en retard |
| **Budget 2000 Mo + profil Ally** | **18,3** | **budget plein 1 fois (écran de chargement), mémoire du jeu jamais reprise** |

Avec la génération d'images FSR 2x, l'écran affiche environ deux fois plus d'images.

---

## En cas de problème

| Problème | Solution |
|---|---|
| Le lanceur ne s'ouvre pas | Utilise `Ally Handheld Console.cmd` : mêmes réglages, sans fenêtre. |
| « Windows a protégé votre ordinateur » | Débloque le zip avant de l'extraire (étape 2 de l'installation). |
| Bloqué longtemps sur l'écran de départ | Normal la première fois : les shaders sont préparés (20 à 30 min). |
| Grosses saccades | Ferme les applis listées dans le panneau Mémoire ; baisse le budget à 1800. |
| Textures floues ou en retard | Si le bilan dit que le budget est souvent plein, monte-le à 2200 (tant que les grosses saccades ne reviennent pas). |
| `bin\jaxe.exe manque` | Ton antivirus l'a mis en quarantaine : restaure-le ou ajoute une exclusion pour le dossier. |

Les journaux sont dans `logs/` (bouton **Journaux** du lanceur). Les sauvegardes sont dans `data/7952987A/saves`.

---

## Pour les développeurs

### Structure du dépôt

```
Ally Handheld Launcher.cmd   lance la fenêtre
Ally Handheld Console.cmd    lance sans fenêtre (-Bilan pour revoir le dernier bilan)
ally-handheld.ico            icône du lanceur (pour un raccourci sur le bureau)
bin/launcher.ps1             la fenêtre (WinForms)
bin/lancer-ally.ps1          le lanceur console
bin/ally-commun.ps1          options, profil Ally, variables, lancement, bilan
outils/faire-release.ps1     fabrique le zip publié
outils/faire-icone.ps1       dessine ally-handheld.ico
outils/options.modele.ini    options.ini par défaut de la version publiée
licences/                    licences des composants livrés dans le zip
LISEZ-MOI.txt                notice livrée dans le zip
```

Le dépôt contient seulement le code. Le moteur et ses bibliothèques sont livrés dans le zip des Releases.

### Fabriquer le zip

1. Clone le dépôt.
2. Mets dans `bin/` les fichiers de **jaxe 2026.12.11.1** : `jaxe.exe`, `D3D12/`, `fsr/`, `shader-replace/`, `profiles/`, `SDL3.dll`, `msvcp140.dll`, `vcruntime140.dll`, `vcruntime140_1.dll`, `bindings.ini`.
3. Lance :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File outils\faire-release.ps1
```

Le script copie le pack sans `data/`, `logs/` ni `game-dir.txt`. Il vérifie que chaque fichier de `bin/` est identique à l'original et qu'aucun chemin ni nom d'utilisateur n'est resté, puis crée le zip et `SHA256SUMS.txt` dans `../Ally-Handheld-release/`.

### Tester sans jouer

```powershell
# Prépare tout et affiche la commande et les variables, sans lancer le jeu
powershell -NoProfile -ExecutionPolicy Bypass -File bin\lancer-ally.ps1 -SansJeu
# Construit la fenêtre hors de l'écran et en fait une image
powershell -NoProfile -ExecutionPolicy Bypass -STA -File bin\launcher.ps1 -Test -Capture fenetre.png
```

---

## Licences

- **Lanceur, scripts et profil Ally** : © 2026 VramZero, licence [MIT](LICENSE).
- **Composants livrés dans le zip** :
  - le moteur jaxe 2026.12.11.1, non modifié, sous licence GPL-3.0 ou ultérieure ([code source](https://git.gtahub.st/MrEikka/jaxe)) ;
  - les bibliothèques AMD FidelityFX, Microsoft DirectX Agility SDK, Visual C++ et SDL3.
  Ils gardent leurs propres licences : voir [`licences/`](licences/).
- Aucun fichier du jeu n'est fourni ni nécessaire au téléchargement. Ce projet n'est affilié ni à l'éditeur du jeu, ni à Microsoft, ni à ASUS.

---

<sub>English: Ally Handheld is a launcher and memory profile for running the Xbox Series S mode of title 7952987A with the jaxe engine on a ROG Ally Z1 Extreme. It lowers texture and effect demand so streaming fits a 2000 MB budget and Windows never trims the game's memory. Download the zip from Releases, run `Ally Handheld Launcher.cmd`, pick your game folder, press JOUER. MIT for the launcher; bundled components keep their own licences.</sub>
