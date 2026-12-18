# Explication complète de la scène 2

Ce document explique les fichiers `.gd` et `.tscn` utilisés par la scène 2. Les lignes sont numérotées selon les fichiers actuels.

## 1. Parcours réel du jeu

1. `scene2.tscn` est la scène où Lucas arrive à l'arrêt de bus.
2. `arret_bus_controller.gd` joue les dialogues, fait marcher Lucas vers le receveur, puis ouvre `scene2_2.tscn`.
3. `scene2_2.tscn` charge `poursuite_manager.gd`, qui déplace Lucas, contrôle la fin du jeu et appelle le bus.
4. `voiture.gd` déplace les voitures et les empêche de se rentrer dedans.
5. `bus_cible.gd` déplace le bus et déclenche la victoire lorsque Lucas le touche.
6. `dialogue.gd` affiche les textes.
7. `transition.gd` affiche le fondu entre les scènes.
8. `game_state.gd` garde le nom du minijeu, les touches et les résultats.

`scene2(2).tscn` est une ancienne variante ou une scène de travail. Elle n'est pas utilisée par `arret_bus_controller.gd` dans le parcours actuel.

---

## 2. Fichiers globaux utilisés par la scène 2

### `project.godot`

- `config_version=5` : format de configuration Godot 4.
- `[application]` : paramètres du projet.
- `config/name="wanderway"` : nom du projet.
- `run/main_scene="uid://bc8qghrkhw0ca"` : scène principale du projet.
- `config/features=PackedStringArray("4.7", "Forward Plus")` : version Godot et moteur de rendu.
- `[autoload]` : ajoute les scripts globaux à toutes les scènes.
- `GameState="*uid://c42b3dmfw4u33"` : charge `game_state.gd`.
- `Dialogue="*uid://ym6vruw8ojyr"` : charge `dialogue.gd`.
- `Transition="*uid://cnr3itptk5nq5"` : charge `transition.gd`.
- `DialogueManager="*res://scripts/gestion_dialogue.gd"` : charge un second système de dialogue, mais la scène 2 utilise `Dialogue`, pas `DialogueManager`.
- `[display]` : taille de fenêtre 1280×720 et mode d'étirement.

### `scripts/dialogue.gd`

Ce fichier est l'autoload `Dialogue`. Il construit la boîte de dialogue directement dans le code.

- Ligne 1 `extends CanvasLayer` : le dialogue est une couche graphique qui reste au-dessus du jeu.
- Ligne 10 `signal dialogue_fini` : envoie un signal lorsque toutes les phrases sont terminées.
- Ligne 12 `const FICHIER := "res://assets/dialogues/dialogues.json"` : chemin du fichier de textes.
- Ligne 15 `var actif := false` : indique si une boîte de dialogue est ouverte.
- Ligne 17 `var _donnees: Dictionary = {}` : contient tous les dialogues lus depuis le JSON.
- Ligne 18 `var _lignes: Array = []` : contient les phrases du dialogue actuel.
- Ligne 19 `var _index := 0` : numéro de la phrase actuellement affichée.
- Ligne 20 `var _effets: Dictionary = {}` : effets optionnels du dialogue, comme poser un drapeau.
- Ligne 21 `_panneau: PanelContainer` : cadre de la boîte de dialogue.
- Ligne 22 `_label_nom: Label` : affiche le nom du personnage.
- Ligne 23 `_label_texte: Label` : affiche la phrase.
- Ligne 24 `_tween: Tween` : animation d'apparition progressive des lettres.
- Ligne 27 `_ready()` : fonction appelée au démarrage de l'autoload.
- Ligne 28 `layer = 50` : place la boîte au-dessus des scènes normales.
- Ligne 29 `_charger()` : lit le JSON.
- Ligne 30 `_construire()` : crée les contrôles graphiques.
- Ligne 31 `_panneau.visible = false` : cache la boîte au départ.
- Ligne 34 `jouer(id)` : démarre un dialogue identifié par son nom dans le JSON.
- Ligne 35 : si l'identifiant n'existe pas, affiche un avertissement.
- Ligne 38 `var d: Dictionary = _donnees[id]` : récupère le dialogue.
- Ligne 39 : lit le nom, les lignes et les effets du dialogue.
- Ligne 42 `dire(nom, texte)` : affiche une seule réplique sans utiliser le JSON.
- Ligne 43 : transforme la réplique en tableau puis appelle `_jouer_donnees`.
- Ligne 46 `_jouer_donnees()` : prépare l'affichage d'un dialogue.
- Ligne 47 : refuse de démarrer si un dialogue est déjà actif ou si aucune ligne n'existe.
- Ligne 49 `actif = true` : bloque les autres dialogues.
- Ligne 50 à 52 : copie les lignes, effets et remet l'index à zéro.
- Ligne 53 à 54 : écrit le nom du personnage et masque le nom si vide.
- Ligne 55 : affiche le panneau.
- Ligne 56 `_afficher_ligne()` : affiche la première phrase.
- Ligne 57 `await dialogue_fini` : attend la fin complète du dialogue.
- Ligne 60 `_afficher_ligne()` : prépare une phrase.
- Ligne 61 `var texte := str(_lignes[_index])` : transforme la phrase en texte.
- Ligne 62 : place le texte dans le label.
- Ligne 63 `visible_ratio = 0.0` : masque les lettres au début.
- Ligne 64 à 65 : arrête l'ancienne animation si elle existe.
- Ligne 66 `create_tween()` : crée une nouvelle animation.
- Ligne 67 : fait apparaître progressivement les lettres.
- Ligne 70 `_input(event)` : reçoit les touches.
- Ligne 71 : ignore les événements si aucun dialogue n'est actif.
- Ligne 73 : vérifie si la touche `interagir` est pressée.
- Ligne 74 : indique que la touche est utilisée par le dialogue.
- Ligne 75 : si le texte n'est pas encore entièrement visible, il est affiché immédiatement.
- Ligne 78 : sinon, passe à la phrase suivante.
- Ligne 79 à 82 : termine le dialogue après la dernière phrase.
- Ligne 85 `_terminer()` : ferme le dialogue.
- Ligne 86 à 87 : cache le panneau et rend le dialogue disponible.
- Ligne 89 à 92 : applique les effets optionnels du JSON.
- Ligne 93 `dialogue_fini.emit()` : prévient les fonctions qui attendent la fin.
- Ligne 96 `_charger()` : charge le JSON.
- Ligne 97 à 99 : avertit si le fichier n'existe pas.
- Ligne 100 `FileAccess.open` : ouvre le fichier.
- Ligne 101 `JSON.parse_string` : transforme le texte JSON en données Godot.
- Ligne 102 à 105 : garde les données seulement si elles sont bien un dictionnaire.
- Ligne 108 `_construire()` : crée graphiquement la boîte.
- Ligne 109 `PanelContainer.new()` : crée le cadre.
- Ligne 110 à 113 : crée un style couleur et arrondit les coins.
- Ligne 114 : applique le style au panneau.
- Ligne 115 : ajoute le panneau à l'autoload.
- Ligne 116 : place le panneau en bas de l'écran.
- Ligne 117 à 120 : règle les marges.
- Ligne 121 : fait grandir le panneau vers le haut.
- Ligne 123 : crée une boîte verticale pour empiler nom, texte et aide.
- Ligne 124 : ajoute un espace entre les éléments.
- Ligne 125 : place la boîte dans le panneau.
- Ligne 127 : crée le label du nom.
- Ligne 128 à 129 : règle sa taille et sa couleur.
- Ligne 130 : ajoute le nom dans la boîte.
- Ligne 132 : crée le label du texte.
- Ligne 133 à 136 : règle sa taille, couleur, retour à la ligne et hauteur minimale.
- Ligne 137 : ajoute le texte dans la boîte.
- Ligne 139 : crée l'aide pour appuyer sur E.
- Ligne 140 à 145 : écrit l'aide, règle sa taille/couleur et l'aligne à droite.
- Ligne 146 : ajoute l'aide dans la boîte.

### `scripts/transition.gd`

- Ligne 1 `extends CanvasLayer` : le fondu est une couche graphique globale.
- Ligne 6 `var occupe := false` : empêche deux transitions simultanées.
- Ligne 8 `_rideau: ColorRect` : rectangle couvrant tout l'écran.
- Ligne 11 `_ready()` : prépare le fondu.
- Ligne 12 `layer = 100` : place le rideau au-dessus de tout.
- Ligne 13 à 14 : crée le rectangle bleu.
- Ligne 15 : ignore les clics de souris.
- Ligne 16 : ajoute le rectangle.
- Ligne 17 : le fait remplir l'écran.
- Ligne 18 : le rend transparent au départ.
- Ligne 21 `aller_vers(chemin, duree)` : change de scène avec fondu.
- Ligne 22 à 23 : refuse si une transition est déjà en cours.
- Ligne 24 `occupe = true` : bloque les nouvelles transitions.
- Ligne 25 `create_tween()` : crée l'animation de fermeture.
- Ligne 26 : passe l'opacité de 0 à 1.
- Ligne 27 : attend la fin du fondu.
- Ligne 29 `change_scene_to_file(chemin)` : charge la nouvelle scène.
- Ligne 30 à 31 : affiche une erreur si le chemin est incorrect.
- Ligne 32 à 33 : attend deux images pour que la nouvelle scène soit prête.
- Ligne 35 : crée l'animation d'ouverture.
- Ligne 36 : rend le rideau transparent.
- Ligne 37 : attend la fin.
- Ligne 38 `occupe = false` : autorise une nouvelle transition.

### `scripts/game_state.gd`

- Ligne 1 `extends Node` : état global disponible partout.
- Ligne 10 `drapeaux: Dictionary` : mémorise les événements vrai/faux.
- Ligne 12 `inventaire: Array[String]` : liste les objets.
- Ligne 14 `minijeux: Dictionary` : mémorise les résultats des minijeux.
- Ligne 17 `point_arrivee` : repère d'arrivée utilisé par les scènes.
- Ligne 19 `lieu_retour` : scène à rouvrir après un minijeu.
- Ligne 21 `minijeu_en_cours` : nom du minijeu actuellement joué.
- Ligne 25 `_ready()` : appelle la création des touches.
- Ligne 31 `poser_drapeau()` : sauvegarde un drapeau et émet le signal.
- Ligne 36 `a_drapeau()` : vérifie un drapeau.
- Ligne 42 `ajouter_objet()` : ajoute un objet une seule fois.
- Ligne 49 `a_objet()` : vérifie la présence d'un objet.
- Ligne 56 `enregistrer_minijeu()` : sauvegarde réussite et score.
- Ligne 57 : récupère l'ancien résultat pour ne pas perdre une réussite précédente.
- Ligne 58 : stocke le nouveau résultat.
- Ligne 59 à 60 : pose le drapeau de réussite si nécessaire.
- Ligne 63 `minijeu_tente()` : indique si le minijeu a déjà été tenté.
- Ligne 67 `minijeu_reussi()` : indique si le minijeu est réussi.
- Ligne 73 `drapeau_minijeu()` : crée le nom du drapeau de réussite.
- Ligne 82 `reinitialiser()` : remet tout l'état à zéro.
- Ligne 92 `_creer_actions()` : crée les actions clavier.
- Ligne 93 à 99 : associe les touches aux actions `haut`, `bas`, `gauche`, `droite`, `interagir`.
- Ligne 100 à 106 : ajoute les actions et événements clavier au `InputMap`.

---

## 3. Scripts actifs de la scène 2

### `scripts/Scene 2/arret_bus_controller.gd`

Ce script est attaché à la racine de `scene2.tscn`.

- Ligne 1 `extends Node3D` : la scène est une scène 3D.
- Ligne 3 `scene_poursuite` : chemin vers `scene2_2.tscn`, modifiable dans l'inspecteur.
- Ligne 5 `lucas: Node3D = $player` : référence au personnage Lucas.
- Ligne 6 `receveur: Node3D = $npc` : référence au receveur.
- Ligne 9 `_ready()` : séquence exécutée automatiquement au démarrage.
- Ligne 10 : attend une seconde avant de parler.
- Ligne 11 : affiche `rue_receveur_monologue`.
- Ligne 12 : calcule une position proche du receveur, deux unités à gauche.
- Ligne 13 : garde la hauteur actuelle de Lucas.
- Ligne 14 : crée une animation Tween.
- Ligne 15 : déplace Lucas vers la position calculée en 2,5 secondes.
- Ligne 16 : attend la fin du déplacement.
- Ligne 17 : affiche `rue_receveur_intro`.
- Ligne 18 : mémorise le nom du minijeu.
- Ligne 19 : change de scène avec fondu.

### `scripts/Scene 2/minijeu_3d.gd`

Classe de base pour le minijeu 3D. `poursuite_manager.gd` hérite de cette classe.

- Ligne 1 `class_name Minijeu3D` : rend la classe accessible par son nom dans Godot.
- Ligne 2 `extends Node3D` : classe de base 3D.
- Ligne 4 `signal fini(reussi, score)` : signal envoyé à la fin.
- Ligne 6 `nom_minijeu` : nom utilisé si aucun nom n'est défini dans `GameState`.
- Ligne 8 `_termine` : évite de terminer deux fois.
- Ligne 11 `terminer()` : fonction appelée pour finir le minijeu.
- Ligne 12 à 13 : ignore un second appel.
- Ligne 14 : marque le minijeu comme terminé.
- Ligne 15 : lit le nom du minijeu en cours.
- Ligne 16 à 17 : utilise `nom_minijeu` si le nom est vide.
- Ligne 18 : enregistre réussite et score dans `GameState`.
- Ligne 19 : émet le signal `fini`.
- Ligne 20 : affiche le résultat à l'écran.
- Ligne 21 : attend 1,6 seconde.
- Ligne 22 : appelle `retour()`.
- Ligne 25 `retour()` : décide où revenir.
- Ligne 26 : vide le nom du minijeu en cours.
- Ligne 27 à 28 : ouvre `lieu_retour` si il existe.
- Ligne 29 à 30 : sinon recharge la scène actuelle.
- Ligne 33 `_afficher_resultat()` : construit l'écran de résultat.
- Ligne 34 : crée un `CanvasLayer`.
- Ligne 35 : place la couche au-dessus du jeu.
- Ligne 36 : ajoute la couche à la scène.
- Ligne 37 : crée un fond.
- Ligne 38 : fond bleu pour réussite, rouge pour échec.
- Ligne 39 : ajoute le fond.
- Ligne 40 : fait remplir tout l'écran.
- Ligne 41 : crée un label.
- Ligne 42 : écrit « Défi réussi » ou « Défi raté » avec le score.
- Ligne 43 à 44 : centre le texte.
- Ligne 45 : règle la taille à 56.
- Ligne 46 : ajoute le label.
- Ligne 47 : fait remplir tout l'écran.

### `scripts/Scene 2/poursuite_manager.gd`

Ce script est attaché à la racine de `scene2_2.tscn`.

- Ligne 1 `extends Minijeu3D` : hérite de la classe de base.
- Ligne 3 `scene_suivante` : scène à ouvrir après la victoire.
- Ligne 4 `musique` : musique modifiable dans l'inspecteur.
- Ligne 5 `vitesse_course` : vitesse de Lucas vers `-Z`.
- Ligne 6 `vitesse_cote` : vitesse gauche/droite.
- Ligne 7 `limite_x` : limite horizontale.
- Ligne 8 `z_fin` : position où Lucas échoue s'il n'a pas rattrapé le bus.
- Ligne 10 `lucas: CharacterBody3D = $player` : référence au joueur.
- Ligne 11 `bus = $BusJauneBlanc` : référence au bus cible.
- Ligne 13 `_son` : lecteur audio.
- Ligne 14 `_temps` : temps écoulé.
- Ligne 15 `_fin` : empêche les actions après la fin.
- Ligne 18 `_ready()` : prépare la poursuite.
- Ligne 19 : définit le nom du minijeu.
- Ligne 20 : mémorise le minijeu en cours.
- Ligne 21 : ajoute Lucas au groupe `joueur`.
- Ligne 22 : connecte le signal `rattrape` du bus à `_victoire`.
- Ligne 23 : choisit la musique exportée ou charge `poursuit.mp3`.
- Ligne 24 : ajoute le lecteur audio à la scène.
- Ligne 25 : démarre la musique.
- Ligne 28 `_physics_process(delta)` : appelé à chaque image physique.
- Ligne 29 à 30 : stoppe tout si la poursuite est terminée.
- Ligne 31 : augmente le temps écoulé.
- Ligne 32 : lit l'entrée gauche/droite.
- Ligne 33 : donne une vitesse horizontale et une vitesse vers `-Z`, avec gravité.
- Ligne 34 : applique le mouvement.
- Ligne 35 : limite la position horizontale.
- Ligne 36 à 38 : si Lucas dépasse `z_fin`, recharge la scène.
- Ligne 41 `_victoire()` : appelée lorsque le bus est touché.
- Ligne 42 à 43 : évite une seconde victoire.
- Ligne 44 : marque la fin.
- Ligne 45 : stoppe la musique.
- Ligne 46 : joue le dialogue final.
- Ligne 47 : termine le minijeu avec succès et calcule le score.
- Ligne 50 `retour()` : retour après le minijeu.
- Ligne 51 : vide le nom du minijeu.
- Ligne 52 : ouvre `scene_suivante`.

### `scripts/Scene 2/voiture.gd`

Ce script est attaché aux scènes de voitures et au bus blanc-jaune.

- Ligne 1 `extends Area3D` : la voiture est une zone de collision.
- Ligne 3 `vitesse` : vitesse en unités par seconde.
- Ligne 4 `direction` : direction du mouvement. `Vector3.BACK` est `+Z`, `Vector3.FORWARD` est `-Z`.
- Ligne 5 `distance_activation` : distance à Lucas pour démarrer.
- Ligne 6 `distance_securite` : distance minimale devant une voiture.
- Ligne 8 `_roule` : indique que la voiture a été activée.
- Ligne 10 `_ready()` : préparation.
- Ligne 11 : ajoute la voiture au groupe `vehicules`.
- Ligne 12 : connecte la collision à `_on_body_entered`.
- Ligne 14 `_physics_process(delta)` : mouvement physique.
- Ligne 15 : trouve Lucas grâce au groupe `joueur`.
- Ligne 16 à 17 : active la voiture quand Lucas est proche.
- Ligne 18 à 19 : déplace la voiture si elle roule et si rien n'est devant.
- Ligne 21 `_vehicule_devant()` : vérifie les voitures devant.
- Ligne 22 : parcourt toutes les voitures du groupe.
- Ligne 23 : ignore soi-même, garde seulement les `Node3D` de même direction sur une voie proche.
- Ligne 24 : convertit la voiture trouvée en `Node3D`.
- Ligne 25 : calcule l'écart dans la direction de marche.
- Ligne 26 à 27 : retourne vrai si une voiture est à moins de `distance_securite`.
- Ligne 28 : aucune voiture devant.
- Ligne 30 `_on_body_entered(corps)` : collision.
- Ligne 31 : vérifie que le corps est Lucas.
- Ligne 32 : recharge la scène immédiatement après l'image.

### `scripts/Scene 2/bus_cible.gd`

Ce script est attaché à `bus_jaune_blanc.tscn`.

- Ligne 1 `extends Area3D` : le bus est une zone de collision.
- Ligne 3 `signal rattrape` : annonce que Lucas a touché le bus.
- Ligne 5 `vitesse` : vitesse du bus vers `-Z`.
- Ligne 8 `_ready()` : connecte la collision.
- Ligne 9 : appelle `_on_body_entered` lors d'une collision.
- Ligne 12 `_physics_process(delta)` : déplace le bus.
- Ligne 13 : soustrait `vitesse * delta` à `z`, donc le bus avance vers `-Z`.
- Ligne 16 `_on_body_entered(corps)` : collision.
- Ligne 17 : vérifie que Lucas est dans le groupe `joueur`.
- Ligne 18 : émet `rattrape`, que `poursuite_manager.gd` écoute.

---

## 4. `scene2.tscn` : scène de l'arrêt de bus

Cette scène est une scène 3D. Son fichier contient les ressources, les matériaux, les objets de décor et les personnages.

### Entête et ressources

- Ligne 1 `[gd_scene format=3 uid=...]` : déclare une scène Godot 4 avec son UID.
- Lignes 3 à 7 : chargent les modèles d'arbres/fleurs et le script `arret_bus_controller.gd`.
- `ext_resource` associe un identifiant local (`id`) à un fichier réel.
- Lignes 9 à 65 : déclarent les ressources internes.
- `ProceduralSkyMaterial` : couleur du ciel.
- `Sky` : utilise ce matériau.
- `Environment` : applique le ciel et active le glow.
- `StandardMaterial3D` : matériaux gris, beige, bleu, bois et métal.
- `CapsuleShape3D` : collision du personnage.
- `CapsuleMesh` : apparence du personnage.

### Nœuds principaux

- Ligne 62 `Scene2` : racine `Node3D`, avec `arret_bus_controller.gd`.
- Ligne 65 `WorldEnvironment` : applique l'environnement.
- Ligne 68 `DirectionalLight3D` : lumière solaire avec ombres.
- Ligne 72 `CSGBox3D2` : bloc de terrain.
- Ligne 76 `Batiment` : bâtiment principal.
- Lignes 81 à 87 : blocs ajoutés sous `Batiment`.
- Ligne 89 `CSGBox3D6` : bord/route.
- Ligne 94 `CSGBox3D7` : second bord/route.
- Ligne 99 `AbriBus` : toit de l'abri.
- Lignes 103 à 120 : pieds et barres de l'abri.
- Ligne 125 `CSGBox3D19` : élément de décor.
- Ligne 130 `CSGBox3D18` : autre élément de décor.
- Ligne 135 `CSGBox3D13` : bord de route.
- Ligne 140 `CSGBox3D15` : autre bord.
- Ligne 145 `CSGBox3D14` : bord de route.
- Ligne 150 `chaise` : banc/chaises avec collision.
- Lignes 154 à 168 : dossier/accoudoirs/pieds du banc.
- Lignes 171 à 203 : instances de fleurs et d'arbres.
- Ligne 204 `Sol` : sol avec collision.
- Ligne 210 `player` : Lucas, `CharacterBody3D`.
- Ligne 213 `CollisionShape3D` : collision de Lucas.
- Ligne 216 `Camera3D` : caméra attachée à Lucas.
- Ligne 219 `MeshInstance3D` : corps visible de Lucas.
- Ligne 222 `npc` : receveur.
- Ligne 225 : corps visible du receveur.
- Ligne 228 : collision du receveur.

Dans chaque nœud :

- `transform` contient position, rotation et échelle.
- `size` donne les dimensions d'un CSGBox3D.
- `material_override` applique un matériau.
- `use_collision=true` rend l'objet collisionnable.
- `parent="."` signifie un enfant direct de la racine.
- `parent="AbriBus"` signifie un enfant de l'abri.

---

## 5. `scene2_2.tscn` : scène de poursuite

Cette scène charge `poursuite_manager.gd` sur sa racine.

### Entête et ressources

- Ligne 1 : scène Godot 4.
- Lignes 3 à 6 : ressources de fleurs, arbres et script `poursuite_manager.gd`.
- Lignes 8 à 12 : scènes instanciées de voitures, bus et voitures vertes/bleues.
- Lignes 14 à 95 : ressources internes : ciel, environnement, matériaux, formes et maillages.
- `StandardMaterial3D_jjaof` est utilisé pour les lignes de route.
- `CapsuleShape3D_h66c0` est la collision de Lucas.
- `CapsuleMesh_56aps` est le corps bleu de Lucas.
- `CapsuleMesh_h66c0` est le corps bleu du PNJ.

### Racine, lumière et décor

- Ligne 97 `Scene3` : racine `Node3D`, mais son nom est encore `Scene3`. Elle utilise `poursuite_manager.gd`.
- Ligne 100 `WorldEnvironment` : environnement.
- Ligne 103 `DirectionalLight3D` : lumière avec ombres.
- Ligne 107 `CSGBox3D2` : bloc de terrain.
- Ligne 111 `CSGSphere3D` : sphère décorative.
- Ligne 116 `CSGBox3D3` : poteau ou élément vertical.
- Ligne 120 `Batiment` : bâtiment central.
- Lignes 125 à 212 : multiples blocs enfants de `Batiment`, formant les immeubles le long de la route.
- Ligne 241 `CSGBox3D6` : bord de route.
- Ligne 246 `AbriBus` : abri au départ.
- Lignes 251 à 270 : pieds et barres de l'abri.
- Ligne 272 `CSGBox3D19` : élément de route.
- Ligne 277 `CSGBox3D18` : autre élément de route.
- Ligne 282 `CSGBox3D13` : bord de route.
- Ligne 287 `CSGBox3D11` : bord droit de route très long.
- Ligne 292 `CSGBox3D14` : bord de route.
- Ligne 297 `CSGBox3D12` : bord gauche de route très long.
- Ligne 302 `chaise` : banc.
- Lignes 307 à 320 : dossier/pieds du banc.
- Ligne 323 `Abribus2` : second abri.
- Lignes 328 à 359 : blocs de l'abri secondaire.
- Ligne 360 `chaise2` : second banc.
- Lignes 365 à 380 : dossier/pieds du second banc.

### Lignes de route

- Ligne 381 `Ligne Route` : première marque blanche au centre.
- Lignes 386 à 626 : `Ligne Route2` à `Ligne Route50`, toutes enfants de `Ligne Route`.
- Chaque bloc possède :
  - `transform` : position relative.
  - `size = Vector3(0.727417, 0.21081543, 4.703186)` : petite marque rectangulaire.
  - `material = SubResource("StandardMaterial3D_jjaof")` : matériau blanc/gris.
- Les positions `z` diminuent pour former une ligne continue vers `-Z`.
- Les nœuds `Ligne Route44` à `Ligne Route50` ont des positions différentes afin de compléter les espaces.

### Arbres, fleurs et sol

- Ligne 631 `Flowers_01` : parent décoratif pour les végétaux.
- Lignes 635 à 1287 : instances répétées de fleurs et d'arbres.
- `Flowers_...` utilise `Flowers_01.fbx` ou `Flowers_02.fbx`.
- `Tree_...` utilise `Tree_01.fbx` ou `Tree_02.fbx`.
- `Transform3D` règle la position et l'échelle.
- Une échelle `10` agrandit les fleurs.
- Une échelle `3` agrandit les arbres.
- Ligne 1288 `Sol` : sol principal avec collision.
- `size = Vector3(79.36084, 0.7799072, 690.70056)` : sol très long, couvrant la route.
- Lignes 1292 à 1359 : autres fleurs et arbres placés sur les côtés.

### Joueur, PNJ, bus et voitures

- Ligne 1360 `player` : Lucas, `CharacterBody3D`.
- Ligne 1363 `CollisionShape3D` : collision de Lucas.
- Ligne 1366 `MeshInstance3D` : corps visible de Lucas.
- Ligne 1370 `Camera3D` : caméra attachée à Lucas, inclinée vers la route.
- Ligne 1373 `npc` : PNJ décoratif dans la poursuite.
- Ligne 1376 : maillage du PNJ.
- Ligne 1380 : collision du PNJ.
- Ligne 1383 `BusJauneBlanc` : instance du bus cible.
- Ligne 1386 `Voiture1` : voiture rouge `Car`, direction `-Z`.
- Ligne 1390 `Voiture2` : voiture bleue, voie gauche, direction par défaut `+Z`.
- Ligne 1393 `Voiture3` : voiture verte, voie droite, vitesse 16, direction `-Z`.
- Ligne 1398 `Voiture4` : bus blanc-jaune, voie gauche.
- Ligne 1401 `Voiture5` : voiture rouge, voie gauche.
- Ligne 1404 `Voiture6` : voiture bleue, voie droite, vitesse 16, direction `-Z`.
- Ligne 1409 `Voiture7` : voiture verte, voie gauche.
- Ligne 1412 `Voiture8` : voiture rouge, voie droite, vitesse 16, direction `-Z`.
- Ligne 1417 `Voiture9` : voiture bleue, voie droite, vitesse 16, direction `-Z`.
- Ligne 1422 `Voiture10` : voiture verte, voie gauche.
- Ligne 1425 `Voiture11` : voiture rouge, voie gauche.
- Ligne 1428 `Voiture12` : voiture bleue, voie droite, vitesse 16, direction `-Z`.

Chaque voiture contient :

- `transform` : position et rotation.
- `direction = Vector3(0,0,-1)` : même sens que Lucas.
- `vitesse = 16.0` : voiture plus rapide que le bus.
- Sans `direction`, la voiture garde `Vector3.BACK`, donc `+Z`.

---

## 6. Scènes instanciées de véhicules

### `Car.tscn`

- Ligne 1 : scène Godot 4.
- Ligne 3 : charge `voiture.gd`.
- Ligne 4 : charge le modèle `Car.glb`.
- Ligne 6 : crée une forme de collision rectangulaire.
- Ligne 7 : dimensions `2.4 × 2.4 × 5`.
- Ligne 9 `Car` : racine `Area3D`.
- Ligne 10 : attache `voiture.gd`.
- Ligne 12 `CollisionShape3D` : forme de collision.
- Ligne 13 : place la collision à 1,4 unité de hauteur.
- Ligne 14 : utilise la forme créée.
- Ligne 16 `Modele` : instance du modèle 3D.
- Ligne 17 : agrandit le modèle deux fois.

### `voiture_bleue.tscn`

Même structure que `Car.tscn`, avec `voiture_bleue.glb` et le nom `VoitureBleue`.

### `voiture_verte.tscn`

Même structure que `Car.tscn`, avec `voiture_verte.glb` et le nom `VoitureVerte`.

### `bus_jaune_blanc.tscn`

- Ligne 3 : charge `bus_cible.gd`.
- Ligne 4 : charge le modèle du bus.
- Ligne 6 : forme de collision `3 × 3.2 × 10`.
- Ligne 9 `BusJauneBlanc` : racine `Area3D`.
- Ligne 10 : attache `bus_cible.gd`.
- Ligne 12 : collision du bus.
- Ligne 13 : place la collision à 1,6 unité de hauteur.
- Ligne 16 : modèle du bus agrandi deux fois.

### `bus_blanc_jaune.tscn`

Même structure que `bus_jaune_blanc.tscn`, mais utilise `voiture.gd` et le modèle `bus_blanc_jaune.glb`. Il se comporte donc comme une voiture normale, pas comme le bus cible.

---

## 7. `scene2(2).tscn` : variante ancienne

Cette scène ressemble à `scene2_2.tscn`, mais son script principal est `scene 3/player.gd`, pas `poursuite_manager.gd`.

- Ligne 1 : scène Godot 4.
- Lignes 3 à 10 : charge fleurs, arbres, le script `player.gd` et les modèles de véhicules.
- Lignes 12 à 90 : crée ciel, environnement, matériaux, formes et maillages.
- Ligne 97 `Scene1` : racine `Node3D`, sans script de scène 2.
- Ligne 99 à 105 : environnement et lumière.
- Ligne 106 à 119 : blocs de bâtiment.
- Ligne 124 à 240 : immeubles prolongés sur la route.
- Ligne 241 à 307 : route, abri et banc.
- Ligne 310 à 340 : second abri et second banc.
- Ligne 381 à 626 : ligne centrale de route.
- Ligne 631 à 1286 : végétation répétée.
- Ligne 1287 `Sol` : sol avec collision.
- Ligne 1359 `player` : joueur, avec le script `scene 3/player.gd`.
- Ligne 1363 : collision.
- Ligne 1366 : modèle du joueur.
- Ligne 1370 : caméra.
- Ligne 1373 `npc` : personnage secondaire.
- Ligne 1376 : modèle.
- Ligne 1380 : collision.
- Lignes 1383 à 1395 : voitures, bus et modèles 3D.

Cette variante ne contient pas `arret_bus_controller.gd` ni `poursuite_manager.gd`. Elle ne doit pas être utilisée pour le parcours actuel, sauf si vous voulez reprendre son décor.

---

## 8. `assets/dialogues/dialogues.json`

Le fichier contient trois dialogues.

- `rue_receveur_monologue` :
  - nom affiché : `Lucas`.
  - phrase 1 : « Le bus est déjà passé ? »
  - phrase 2 : « Je vais demander au receveur. »
- `rue_receveur_intro` :
  - nom affiché : `Receveur`.
  - phrase 1 : « Il vient de partir, mon garçon ! »
  - phrase 2 : « Cours vite, tu peux encore le rattraper ! »
- `rue_receveur_fin` :
  - nom affiché : `Receveur`.
  - phrase : « Monte vite, on allait partir sans toi ! »

Le JSON est lu par `dialogue.gd`. Le chemin est `res://assets/dialogues/dialogues.json`.

---

## 9. Qui appelle quoi

```text
scene2.tscn
  -> arret_bus_controller.gd
     -> Dialogue.jouer("rue_receveur_monologue")
     -> Tween déplace Lucas
     -> Dialogue.jouer("rue_receveur_intro")
     -> Transition.aller_vers("scene2_2.tscn")

scene2_2.tscn
  -> poursuite_manager.gd
     -> $player
     -> $BusJauneBlanc
     -> bus.rattrape
     -> Dialogue.jouer("rue_receveur_fin")
     -> Minijeu3D.terminer()
     -> GameState.enregistrer_minijeu()
     -> Transition.aller_vers(scene_suivante)

voiture.gd
  -> add_to_group("vehicules")
  -> get_nodes_in_group("vehicules")
  -> empêche les voitures de se rentrer dedans

bus_cible.gd
  -> avance vers -Z
  -> émet rattrape si Lucas touche
```

## 10. Résumé des directions et vitesses

- Lucas avance vers `-Z`.
- Le bus cible avance vers `-Z` à `13.0`.
- Les voitures de droite avancent vers `-Z` à `16.0`.
- Les voitures de gauche gardent `Vector3.BACK`, donc `+Z`.
- `voiture.gd` active une voiture seulement quand Lucas est à moins de `90` unités en `Z`.
- `distance_securite = 8.0` empêche une voiture de suivre une autre trop près.
- `limite_x = 9.5` empêche Lucas de sortir de la route.
- `z_fin = -650.0` déclenche un échec si Lucas n'a pas rattrapé le bus.
