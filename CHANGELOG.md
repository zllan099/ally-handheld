# Nouveautés · Changelog

## 2.1

### Bugs corrigés

- **Contours bleus autour des objets la nuit.** Le parasol, les rambardes, les arbres et la végétation au loin avaient un liseré bleu lumineux. La cause : l'illumination globale était réglée sur *low* dans le profil Ally. À ce niveau, la lumière qui rebondit sur les surfaces se casse au bord des objets. Elle passe en *medium*, comme dans le profil petites configs du moteur. Sur la partie de test, la mémoire vidéo n'a pas augmenté (5,8 Go au plus haut, contre 6,1 Go avant).
- **Anti-Lag AMD impossible à couper dans le menu F10.** Le lanceur l'activait aussi par une variable du moteur, et le moteur l'allume dès que le réglage *ou* cette variable le demande : le couper dans F10 restait sans effet. Il passe maintenant seulement par les réglages du jeu, et le menu F10 peut l'activer ou le couper en pleine partie.
- **Panneau « Dernière partie ».** Une barre blanche s'affichait, et le texte du bilan pouvait dépasser du panneau.

### Nouveautés

- **Anglais.** Choix *Langue* en haut à droite du lanceur : Auto (celle de Windows), Français ou English. La langue suit partout : le lanceur, le bilan, le lanceur console et le menu F10 du jeu. Notice anglaise : `READ-ME.txt`.
- **Menu F10 aux couleurs d'Ally.** Le menu F10 et le panneau F9 du jeu prennent le fond graphite et l'orange du lanceur, au lieu du violet et doré du moteur. Le titre du menu est « Ally ».
- **Option Anti-Lag AMD** dans le lanceur (On conseillé). Le jeu prépare chaque image le plus tard possible, pour que tes commandes s'affichent plus vite.
- **Mémoire dans le bilan.** Mémoire vidéo utilisée (part réservée à la carte et part prise sur la RAM) et RAM utilisée par le jeu, relevées toutes les 5 secondes pendant la partie.

## 2.0

Première version publique : lanceur avec fenêtre, profil mémoire pour la ROG Ally Z1 Extreme, budget de textures de 2000 Mo, bilan de partie.

---

## 2.1 (English)

### Fixed

- **Blue outlines around objects at night.** Umbrellas, railings, trees and distant foliage had a glowing blue edge. The cause: global illumination was set to *low* in the Ally profile. At that level, the light bouncing off surfaces breaks up at object edges. It is now *medium*, as in the engine's own low-end profile. In the test session, video memory did not go up (5.8 GB peak, vs 6.1 GB before).
- **AMD Anti-Lag could not be turned off in the F10 menu.** The launcher also turned it on through an engine variable, and the engine turns it on as soon as the setting *or* that variable asks: turning it off in F10 did nothing. It now goes only through the game's settings, so the F10 menu can turn it on or off mid-game.
- **"Last session" panel.** A white bar showed up, and the summary text could run past the panel.

### New

- **English.** *Language* picker at the top right of the launcher: Auto (Windows' language), Français or English. It applies everywhere: the launcher, the summary, the console launcher and the in-game F10 menu. English notice: `READ-ME.txt`.
- **F10 menu in Ally colours.** The game's F10 menu and F9 panel use the launcher's graphite background and orange accent instead of the engine's purple and gold. The menu title reads "Ally".
- **AMD Anti-Lag option** in the launcher (On recommended). The game prepares each frame as late as it can, so your inputs show sooner.
- **Memory in the summary.** Video memory used (the part reserved for the GPU and the part taken from RAM) and RAM used by the game, sampled every 5 seconds during the session.
