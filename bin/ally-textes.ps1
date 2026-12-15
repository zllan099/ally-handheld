# Ally Handheld — textes du lanceur, du bilan et du lanceur console, en français et en anglais.
# Chargé par ally-commun.ps1. Chaque clé donne deux textes : français, puis anglais.
# T 'clé' [valeurs...] rend le texte de la langue choisie (options.ini : langue = auto, fr ou en), les valeurs mises à
# la place de {0}, {1}... avec les nombres écrits comme dans cette langue (2,4 Go / 2.4 GB).

$AllyTextes = @{
    # ---- Options et lancement ----
    'opt.inconnue'      = 'options.ini : ligne ignorée (option inconnue) : {0}', 'options.ini: line skipped (unknown option): {0}'
    'opt.budget'        = 'budget_textures vaut un nombre de Mo entre 1200 et 3000, pas « {0} »', 'budget_textures takes a number of MB from 1200 to 3000, not "{0}"'
    'opt.valeur'        = '{0} vaut {1}, pas « {2} »', '{0} takes {1}, not "{2}"'
    'jeu.pasexe'        = 'pas de {0} dans {1}', 'no {0} in {1}'
    'jeu.introuvable'   = 'dossier du jeu introuvable ou sans {0} : choisis-le dans le lanceur', 'game folder not found or without {0}: pick it in the launcher'
    'jeu.moteur'        = 'bin\jaxe.exe manque (un antivirus l''a mis en quarantaine ?)', 'bin\jaxe.exe is missing (did an antivirus quarantine it?)'
    'jeu.dejala'        = 'le jeu tourne déjà', 'the game is already running'

    # ---- Bilan d'une partie ----
    'bilan.partie'      = 'Partie : {0}', 'Session: {0}'
    'bilan.monde'       = 'Dans le monde : {0:N1} images/s calculées par le jeu ({1:N0} min de jeu), préparation {2:N1} ms par image', 'In the world: {0:N1} frames/s rendered by the game ({1:N0} min of play), {2:N1} ms to prepare each frame'
    'bilan.monde.aucun' = 'Dans le monde : pas de mesure (la partie n''est pas arrivée dans le monde).', 'In the world: no figures (the session never reached the world).'
    'bilan.budget.ok'   = 'Budget de textures : jamais plein (les textures tiennent dans le budget)', 'Texture budget: never full (the textures fit in the budget)'
    'bilan.budget.plein' = 'Budget de textures plein : {0} fois (le jeu a demandé plus de textures que le budget)', 'Texture budget full: {0} time(s) (the game asked for more textures than the budget)'
    'bilan.longues'     = 'Images de plus d''une demi-seconde : {0} (la pire : {1:N1} s)', 'Frames longer than half a second: {0} (worst: {1:N1} s)'
    'bilan.go'          = '{0:N1} Go', '{0:N1} GB'
    'bilan.video.na'    = 'Mémoire vidéo utilisée : pas disponible (Windows ne donne pas ce chiffre sur ce PC)', 'Video memory used: not available (Windows does not report it on this PC)'
    'bilan.video'       = 'Mémoire vidéo utilisée : {0} en moyenne, {1} au plus haut ({2} réservés à la carte + {3} pris sur la RAM)', 'Video memory used: {0} on average, {1} at peak ({2} reserved for the GPU + {3} taken from RAM)'
    'bilan.video.pasreleve' = 'Mémoire vidéo utilisée : pas relevée pour cette partie (relevée à partir de la prochaine partie)', 'Video memory used: not measured for this session (measured from the next session on)'
    'bilan.ram'         = 'RAM utilisée par le jeu : {0} en moyenne, {1} au plus haut{2}', 'RAM used by the game: {0} on average, {1} at peak{2}'
    'bilan.ram.journal' = 'RAM utilisée par le jeu : de {0} à {1}{2}', 'RAM used by the game: from {0} to {1}{2}'
    'bilan.repris'      = ' (Windows lui a repris de la RAM : ferme les autres applis)', ' (Windows took RAM back from it: close other apps)'
    'bilan.plantage'    = 'Plantage de la carte graphique (device removed) dans ce journal.', 'Graphics card crash (device removed) in this log.'
    'bilan.ignores'     = 'Réglages ignorés par le moteur : {0}', 'Settings the engine ignored: {0}'

    # ---- Lanceur console ----
    'console.titre'     = '{0} {1} — par {2}', '{0} {1} — by {2}'
    'console.bilan'     = '===== Bilan de la partie =====', '===== Session summary ====='
    'console.aucune'    = 'aucune partie dans {0}', 'no session in {0}'
    'console.pasjournal' = 'pas de journal à {0}', 'no log at {0}'
    'console.ram'       = 'RAM libre : {0:N1} Go', 'Free RAM: {0:N1} GB'
    'console.attention' = 'Attention : ces applis prennent de la RAM au jeu (grosses saccades sur l''Ally) :', 'Warning: these apps take RAM from the game (big stutters on the Ally):'
    'console.appli'     = '  {0,-20} {1,6} Mo', '  {0,-20} {1,6} MB'
    'console.ferme'     = 'Ferme-les, puis appuie sur Entrée. (Entrée tout de suite = lancer quand même.)', 'Close them, then press Enter. (Enter right away = start anyway.)'
    'console.resume'    = 'Series S, 720p, FSR {0}, {1} images/s, génération d''images {2}, Anti-Lag AMD {3}', 'Series S, 720p, FSR {0}, {1} fps, frame generation {2}, AMD Anti-Lag {3}'
    'console.textures'  = 'Textures : budget {0} Mo, {1}, distance {2}', 'Textures: budget {0} MB, {1}, distance {2}'
    'console.journal'   = 'journal : {0}', 'log: {0}'
    'console.essai'     = 'essai sans jeu : {0}', 'dry run: {0}'
    'console.fin'       = 'fin du jeu (code {0})', 'game ended (code {0})'

    # ---- Lanceur avec fenêtre ----
    'f.version'         = 'version {0}  ·  par {1}', 'version {0}  ·  by {1}'
    'f.langue'          = 'Langue', 'Language'
    'f.langue.aide'     = 'Langue du lanceur, du bilan et du menu F10 du jeu.', 'Language of the launcher, the summary and the in-game F10 menu.'
    'f.reglages'        = 'RÉGLAGES', 'SETTINGS'
    'f.dossier'         = 'Dossier du jeu', 'Game folder'
    'f.choisir'         = 'Choisir…', 'Browse…'
    'f.mo'              = '{0} Mo', '{0} MB'
    'f.conseille'       = '{0} (conseillé)', '{0} (recommended)'
    'f.deoptions'       = '{0} (de options.ini)', '{0} (from options.ini)'
    'f.budget'          = 'Budget de textures', 'Texture budget'
    'f.budget.aide'     = 'Mémoire gardée pour les textures. Plus haut = moins de textures en retard, mais plus de RAM prise à Windows (grosses saccades au-delà de 2500).', 'Memory kept for textures. Higher = fewer late textures, but more RAM taken from Windows (big stutters above 2500).'
    'f.textures'        = 'Détail des textures', 'Texture detail'
    'f.tex2'            = '2 niveaux en dessous', '2 levels down'
    'f.tex1'            = '1 niveau en dessous', '1 level down'
    'f.tex0'            = 'Pleine qualité', 'Full quality'
    'f.textures.aide'   = 'Chaque niveau en dessous retire environ les trois quarts de la mémoire des textures les plus proches.', 'Each level down removes about three quarters of the memory of the closest textures.'
    'f.distance'        = 'Distance d''affichage', 'Draw distance'
    'f.dist1'           = '1 (celle du jeu)', '1 (the game''s own)'
    'f.distance.aide'   = 'Plus court = moins d''objets au loin, donc moins de textures à charger. Plus long = les objets changent de détail plus loin de toi.', 'Shorter = fewer objects far away, so fewer textures to load. Longer = objects change detail further from you.'
    'f.fps'             = 'Images par seconde', 'Frames per second'
    'f.fps.aide'        = 'Le maximum visé par le jeu. Sur l''Ally, il calcule environ 18 images/s dans le monde.', 'The cap the game aims for. On the Ally it renders about 18 fps in the world.'
    'f.fg'              = 'Génération d''images', 'Frame generation'
    'f.fg2x'            = 'FSR 2x (plus fluide à l''œil)', 'FSR 2x (looks smoother)'
    'f.fg.aide'         = 'FSR invente une image entre deux vraies : environ deux fois plus d''images affichées. Les commandes restent au rythme des vraies images.', 'FSR makes up a frame between two real ones: about twice as many frames on screen. The controls still answer at the real frame rate.'
    'f.fsr'             = 'Qualité FSR', 'FSR quality'
    'f.fsr.bal'         = 'Équilibré', 'Balanced'
    'f.fsr.qual'        = 'Qualité', 'Quality'
    'f.fsr.aide'        = 'Taille de l''image calculée avant d''être agrandie en 720p. Performance = le meilleur compromis sur l''Ally.', 'Size of the picture rendered before it is scaled up to 720p. Performance = the best trade-off on the Ally.'
    'f.lag'             = 'Anti-Lag AMD', 'AMD Anti-Lag'
    'f.lag.aide'        = 'AMD Anti-Lag 2 : le jeu prépare chaque image le plus tard possible, pour que tes commandes s''affichent plus vite. Cartes AMD seulement. Tu peux aussi le changer en pleine partie dans le menu F10 (ligne Anti-Lag 2) ; le choix d''ici revient à la partie suivante.', 'AMD Anti-Lag 2: the game prepares each frame as late as it can, so your inputs show sooner. AMD cards only. You can also change it mid-game in the F10 menu (Anti-Lag 2 line); the choice made here comes back next session.'
    'f.amd'             = 'Correctif plantage AMD', 'AMD crash fix'
    'f.amd.on'          = 'On (reconstruit les shaders une fois)', 'On (rebuilds the shaders once)'
    'f.amd.aide'        = 'Correctif de jaxe pour certains plantages des cartes AMD. Le changer reconstruit tous les shaders une fois (20 à 30 minutes).', 'jaxe''s fix for some AMD card crashes. Changing it rebuilds every shader once (20 to 30 minutes).'
    'f.verifram'        = 'Vérifier la RAM avant de jouer', 'Check the RAM before playing'
    'f.memoire'         = 'MÉMOIRE', 'MEMORY'
    'f.ramlibre'        = 'RAM libre : {0:N1} Go', 'Free RAM: {0:N1} GB'
    'f.ramlibre.attente' = 'RAM libre : …', 'Free RAM: …'
    'f.ramlibre.inconnue' = 'RAM libre : ?', 'Free RAM: ?'
    'f.applis'          = 'Applis qui prennent de la RAM au jeu :', 'Apps taking RAM from the game:'
    'f.appli'           = '{0} {1:N1} Go', '{0} {1:N1} GB'
    'f.aucune'          = 'aucune, parfait', 'none, perfect'
    'f.derniere'        = 'DERNIÈRE PARTIE', 'LAST SESSION'
    'f.pasdepartie'     = "Pas encore de partie.`nAppuie sur JOUER !", "No session yet.`nPress PLAY!"
    'f.jouer'           = 'JOUER', 'PLAY'
    'f.journaux'        = 'Journaux', 'Logs'
    'f.aide'            = 'Aide', 'Help'
    'f.etat.dossier'    = 'Choisis le dossier du jeu (celui qui contient {0}).', 'Pick the game folder (the one with {0} in it).'
    'f.etat.shaders'    = 'Première partie : le jeu prépare ses shaders une fois, 20 à 30 minutes sur l''écran de départ. Laisse-le finir.', 'First session: the game builds its shaders once, 20 to 30 minutes on the start screen. Let it finish.'
    'f.etat.pret'       = 'Prêt. Moteur : {0}.', 'Ready. Engine: {0}.'
    'f.dialogue'        = 'Choisis le dossier du jeu (celui qui contient {0})', 'Pick the game folder (the one with {0} in it)'
    'f.pasexe'          = "Pas de {0} dans ce dossier.`n{1}", "No {0} in this folder.`n{1}"
    'f.alerte.ram'      = 'RAM libre : {0:N1} Go.', 'Free RAM: {0:N1} GB.'
    'f.alerte.applis'   = 'Ces applis prennent de la RAM au jeu :', 'These apps take RAM from the game:'
    'f.alerte.appli'    = '  •  {0} : {1} Mo', '  •  {0}: {1} MB'
    'f.alerte.fin'      = "Ferme-les pour éviter les grosses saccades.`n`nLancer quand même ?", "Close them to avoid big stutters.`n`nStart anyway?"
    'f.tourne'          = 'Le jeu tourne… Le bilan s''affichera ici à la fin de la partie.', 'The game is running… The summary will show here when the session ends.'
    'f.erreur.lancer'   = "Impossible de lancer le jeu :`n{0}", "Could not start the game:`n{0}"
    'f.fermer'          = 'Le jeu tourne encore. Fermer le lanceur quand même ? (le jeu continue)', 'The game is still running. Close the launcher anyway? (the game keeps running)'
    'f.erreur'          = "Le lanceur a rencontré une erreur :`n{0}`n`nTu peux jouer avec Ally Handheld Console.cmd en attendant.", "The launcher hit an error:`n{0}`n`nYou can play with Ally Handheld Console.cmd meanwhile."
    'f.lisezmoi'        = 'LISEZ-MOI.txt', 'READ-ME.txt'
}

$script:AllyLangue = 'fr'

# auto : français si Windows est en français, sinon anglais.
function Set-AllyLangue([string]$langue) {
    if (-not $langue -or $langue -eq 'auto') { $langue = $(if ((Get-UICulture).TwoLetterISOLanguageName -eq 'fr') { 'fr' } else { 'en' }) }
    $script:AllyLangue = $(if ($langue -eq 'en') { 'en' } else { 'fr' })
}

function T([string]$cle) {
    $e = $AllyTextes[$cle]
    if (-not $e) { return $cle }
    $i = $(if ($script:AllyLangue -eq 'en') { 1 } else { 0 })
    if (-not $args.Count) { return $e[$i] }
    $culture = [Globalization.CultureInfo]::GetCultureInfo($(if ($i) { 'en-US' } else { 'fr-FR' }))
    [string]::Format($culture, $e[$i], [object[]]$args)
}
