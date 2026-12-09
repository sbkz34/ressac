# Ressac

Battle royale mobile pour Android dans l'esprit du mode Résurgence : une petite île, des parties
courtes, et on revient en jeu après une mort tant que la réapparition est ouverte. Solo contre
des bots d'abord, multijoueur ensuite. Fait avec Godot 4.6 (rendu « Compatibility », adapté aux
GPU Mali), avec les graphismes et les sons de [Dernière Vague](https://github.com/sbkz34/derniere-vague).

**Télécharger l'APK :** [ressac.apk](../../releases/latest/download/ressac.apk)

- [Plan du projet](PLAN.md) — règles gardées (shop, loadouts, cancel slide, parachute), jalons, choix techniques.
- [La carte](docs/carte.md) — l'Île du Lazaret, ses lieux et comment la modifier.

![L'Île du Lazaret](docs/carte.png)

## État actuel : jalon 4, les bots

On joue maintenant **contre des bots** : jusqu'à 23 adversaires (24 combattants), réglables au
lobby (aucun, 7, 15 ou 23) avec trois niveaux de difficulté. Les bots sont des combattants comme
vous — mêmes règles de mouvement, d'armes, d'armure, de butin et de réapparition — pilotés par
une petite IA (`scripts/bot.gd`) qui remplit les mêmes commandes qu'une manette :

- **Saut** : chacun choisit un lieu (les plus riches attirent, mais ils se répartissent), saute
  de l'avion au plus près, ouvre tôt s'il est loin et se dirige sous la voile.
- **Pillage** : armes meilleures que les siennes, munitions qui lui servent, plaques, argent,
  coffres ; déplacements par un **maillage de navigation** de toute l'île (escaliers, étages,
  quais), glissades et cancel slides en courant, escalade quand ça coince.
- **Achats** : avec 4 500 €, il va à la station la plus proche, achète un largage, l'ouvre et
  prend une classe (et un gilet ou une grenade s'il reste de l'argent). Il récupère aussi le
  largage offert en phase 2.
- **Brume** : il rejoint le prochain cercle avant qu'il se referme.
- **Combat** : il voit dans un champ de 115° jusqu'à 70 / 100 / 130 m selon la difficulté, pas à
  travers les murs ni les fumigènes. Temps de réaction (0,65 / 0,4 / 0,25 s), visée imprécise
  qui s'affine pendant l'échange, rafales, visée épaulée au-delà de 12 m, pas de côté, il se
  rapproche ou recule selon la portée de son arme, poursuit, lance des grenades et se replie
  derrière un fumigène pour remettre des plaques. Avec le seul pistolet de départ, il pille
  plutôt que d'aller chercher la bagarre de loin.

Une partie se gagne en étant **le dernier debout** une fois la réapparition fermée (phase 5). En
jeu : le nombre de combattants encore en lice, vos éliminations, le **fil des éliminations** et
un **arc rouge** qui indique d'où viennent les tirs reçus. En fin de partie : votre classement.
Les sons des autres (tirs, pas, réceptions) sont placés dans l'espace.

| | |
|---|---|
| ![Bots](docs/captures/38_bots.jpg) | ![Partie à 16](docs/captures/40_partie_bots.jpg) |
| ![Lobby](docs/captures/30_lobby.jpg) | ![Fin de partie](docs/captures/37_fin.jpg) |

### Contrats et séries

Huit **tablettes de contrat** sont posées dans les lieux. On en prend une (bouton d'interaction)
et on a deux minutes et demie au plus pour la remplir :

- **Prime** (+1 500 €) : un adversaire à environ 140 m est désigné ; sa zone approximative
  s'affiche et se met à jour toutes les 10 s. Réussi seulement si c'est vous qui l'éliminez.
- **Chasse au trésor** (+1 000 €) : trois coffres signalés sur les cartes, à ouvrir tous.
- **Reconnaissance** (+800 €) : tenir 12 s une zone signalée ; les ennemis sont ensuite révélés
  sur les cartes pendant 20 s.

La boutique vend deux **séries** : le **drone de repérage** (3 500 €, tous les ennemis visibles
sur les cartes pendant 30 s) et la **frappe de précision** (3 000 €) : la carte s'ouvre, on place
la cible au stick (A pour valider) ou d'un toucher, et trois obus tombent en ligne après trois
secondes d'alerte au sol.

| | |
|---|---|
| ![Tablette de contrat](docs/captures/43_tablette.jpg) | ![Carte : contrat, ennemis révélés, frappe](docs/captures/44_carte_contrat.jpg) |

### Fenêtres

Face à une fenêtre (à moins d'1,5 m environ), l'interface affiche « FENÊTRE — SAUT : franchir » (le
bouton tactile devient FRANCHIR) : un saut fait passer par l'ouverture, tête baissée, en une demi-
seconde (un peu plus vite en sprintant), et on se relève de l'autre côté. Ça marche dans les deux
sens, au rez-de-chaussée comme aux étages (on retombe alors dehors). Les bots aussi : les 210
fenêtres du rez-de-chaussée sont des liens du maillage de navigation, un peu plus coûteux qu'une
porte, qu'ils empruntent quand c'est nettement plus court. Les volets décoratifs sont
désormais de part et d'autre des fenêtres, plus devant.

| | |
|---|---|
| ![Fenêtre](docs/captures/50_fenetre.jpg) | ![Franchissement](docs/captures/50b_franchissement.jpg) |

### Tyroliennes

Trois **tyroliennes** montent au sommet des points hauts : la galerie du **Phare** (46 m), une
vigie ajoutée en haut du mât du **Sémaphore** et le toit de la **Citerne**. On s'accroche au pied
(interaction) pour monter, en haut pour redescendre ; on peut tirer pendant le trajet, et sauter
lâche le câble (assez haut, on ouvre le parachute). Un coffre attend à chaque sommet. Les bots
s'en servent aussi : les tyroliennes sont des liens du maillage de navigation, ils montent
chercher le coffre ou guetter un moment, puis redescendent.

| | |
|---|---|
| ![Tyrolienne du Phare](docs/captures/45_tyrolienne.jpg) | ![Au sommet du Phare](docs/captures/47_sommet_phare.jpg) |

### Rythme de partie

- **Chaque élimination enlève 5 s** à son prochain redéploiement (jusqu'à 15 s), comme dans
  Résurgence : on gagne à jouer agressif.
- **Une élimination rapporte au moins 200 €** (le sac d'un adversaire fauché en contient quand même).
- **Ravitaillement aérien** au début de la phase 3 : une grosse caisse rouge tombe dans le
  prochain cercle, annoncée et marquée sur les cartes ; dedans, une arme légendaire, 1 500 €,
  3 plaques et des munitions. Les bots s'y précipitent aussi.
- **Annonces** en grand avec un son : la Brume avance, plus de réapparition, dernier cercle,
  10 / 5 / 3 survivants, ravitaillement. **Musique** au dernier cercle (ou à 5 survivants).
- **Sons à l'écran** (réglable) : des arcs autour du réticule montrent d'où viennent les pas
  (blanc) et les tirs (orange) proches — utile en jouant sans le son.
- La caméra de la mort résume le **duel** : dégâts et touches donnés et reçus.

| | |
|---|---|
| ![Annonce et sons à l'écran](docs/captures/51_annonce.jpg) | |

### Performances et réactivité (repris de X Damage)

- **Physique à 120 Hz** (au lieu de 60) : déplacements, sauts et tirs pris en compte deux fois plus
  souvent, avec l'interpolation pour l'affichage. Réglable (Réglages › Affichage › Fréquence de la
  physique : 120 ou 60 Hz si le téléphone chauffe).
- **Entrées traitées telles quelles** : plus de regroupement des mouvements de la manette d'une
  image à l'autre (`Input.use_accumulated_input = false`, `agile_event_flushing`).
- **Cadence** : limite d'images (120 par défaut, 90, 60 ou aucune) et VSync activable ; le
  cadencement d'images Android (Swappy) est désactivé, comme dans X Damage où il bloquait l'écran
  sous 120 Hz.
- **Préchauffage au chargement** : derrière un court écran « Chargement… », tout ce qui n'apparaît
  qu'en partie (explosion, fumée, butin, coffres, largages, corps des bots, armes et camouflages,
  mur de la Brume, pluie, faisceau du phare, parachute, avion) est affiché une fois, ainsi que les
  caractères de l'interface à toutes les tailles : plus d'à-coup à leur première apparition.
- **Caractères hors police** (→, ↻, ▮) remplacés : sur Android, chercher un caractère absent dans
  les polices du système peut figer le jeu.
- **Ciel** : la météo ne le retouche que si sa couleur change de façon visible (chaque retouche
  recalcule son éclairage), et cet éclairage est calculé en plus petit.
- **Interface** : la mini-carte, le réticule et le bandeau du bas ne sont redessinés que quand ce
  qu'ils montrent change, plus à chaque image.
- **Mesures de performances** : 1 % d'images les plus lentes, pire image, fréquence réelle de
  l'écran et de la physique, et compteur de **saccades** (> 40 ms) avec l'événement de jeu qui les a
  précédées (explosion, élimination, éclair, coffre…), pour trouver ce qui accroche sur le téléphone.

### Météo

Le **soleil se couche** au fil de la partie : lumière dorée, puis orangée ; le dernier cercle se
joue au crépuscule, quand le **phare** s'allume et balaie l'île de son faisceau. Certaines parties
ajoutent (tirage au sort, réglable « Toujours beau temps » dans Réglages › Affichage) :

- une **averse** (souvent un **orage**, éclairs et tonnerre) qui arrive en cours de partie puis
  passe : ciel gris, pluie autour de soi, bruit de pluie ; les pas s'entendent moins loin (et
  leurs arcs à l'écran aussi) et les bots voient moins loin ;
- un **brouillard marin** au départ, très épais, qui se lève vers la phase 3 : début de partie au
  corps à corps ; les bots y voient aussi mal que vous.

| | |
|---|---|
| ![Brouillard marin](docs/captures/53_brouillard.jpg) | ![Averse](docs/captures/54_pluie.jpg) |
| ![Coucher de soleil](docs/captures/55_coucher_soleil.jpg) | ![Crépuscule et phare](docs/captures/56_crepuscule.jpg) |

### Caméra de la mort et ressenti des armes

Éliminé, on **suit celui qui vous a eu**, par-dessus son épaule, pendant l'attente du
redéploiement : son nom, son arme, la distance, ce qu'il lui reste de vie et d'armure. S'il tombe
à son tour, la caméra passe à celui qui l'a abattu.

Chaque arme a son **motif de recul** : la même dérive à chaque rafale (le Faucon part à droite
puis revient à gauche, l'Uzi zigzague, la Titan tire à gauche…), qu'on apprend à compenser ; les
premiers tirs sont plus doux. En visée épaulée, la **visée balance** un peu (beaucoup pour
l'Aiguille, peu pour une mitraillette) et se calme si l'on reste immobile un instant, accroupi ou
couché ; la crosse stable la réduit. L'arme vit davantage : elle traîne derrière les mouvements de
la vue, penche quand on se déplace de côté, plonge à la réception d'un saut, se balance au sprint,
respire au repos et tressaute de côté au tir.

| | |
|---|---|
| ![Caméra de la mort](docs/captures/48_camera_mort.jpg) | |

### Progression

Chaque partie rapporte de l'**expérience** (éliminations, tirs à la tête, contrats, coffres, temps
de jeu, classement) et fait monter de **niveau** (55 niveaux). Dix **défis à paliers** (parties,
éliminations, tirs à la tête, dégâts, contrats, coffres, victoires, top 5, explosifs,
tyroliennes) en rapportent davantage. Les **camouflages** se débloquent arme par arme avec les
éliminations (Sable 5, Forêt 15, Marine 30, Tigre 60, Or 100) et se voient en main et dans les
menus. L'écran Progression du lobby montre les défis, les camouflages (aperçu 3D) et les
**statistiques** détaillées (précision, ratio, tirs à la tête, meilleure série, armes favorites).
L'écran de fin détaille l'expérience gagnée.

Réglages › Affichage › **Mesures de performances** : temps d'une image, du jeu, du rendu et de la
carte graphique, appels de dessin, objets, triangles et mémoire, en direct.

| | |
|---|---|
| ![Fin de partie et expérience](docs/captures/37_fin.jpg) | ![Défis](docs/captures/49_defis.jpg) |
| ![Camouflages](docs/captures/49b_camouflages.jpg) | ![Statistiques](docs/captures/49c_statistiques.jpg) |

### Classes, commandes et réglages

Au lobby, l'écran **Classes** montre les 5 classes avec le rendu de leurs armes (les vrais
modèles du jeu), leurs statistiques en jauges, les atouts et l'équipement en icônes. On change
une arme dans une grille (comparaison avec l'arme équipée : bleu = mieux, orange = moins bien),
les atouts colonne par colonne ; tout est enregistré tout de suite. En partie, un largage de
classe s'ouvre sur un bandeau de 5 cartes en bas de l'écran.

**Accessoires** : 5 emplacements par arme — bouche (silencieux : on n'apparaît plus sur la
mini-carte des autres ; compensateur), canon (long, court), viseur (point rouge, holographique,
lunette ×4), chargeur (étendu, rapide), crosse (stable, légère). Chacun a une contrepartie, visible
dans les jauges. Les armes trouvées en portent selon leur rareté (rare 2, épique 3, légendaire 5),
les armes de classe ceux choisis à l'**armurier** (aperçu 3D et comparaison en direct). Ils se
voient sur les armes, en main, au sol et chez les bots.

Manette : **Y appuyé** change d'arme ; **Y maintenu** un instant lance la pose des plaques, qui
continue toute seule jusqu'à l'armure pleine (on peut lâcher Y) ; un nouvel appui sur Y l'annule.
La croix haut pose des plaques tant qu'on la maintient.
**X** : l'interaction a la priorité (ramasser, ouvrir, acheter…). Seule exception : si l'arme en
main a besoin d'être rechargée et qu'une arme est au sol devant soi, X appuyé recharge et
**X maintenu** ramasse.

Mort et redéploiement : le sac laissé au sol contient toujours au moins une plaque (une
élimination rapporte de quoi se refaire), jamais le P9 de départ, et disparaît au bout de 2 min.
On réapparaît avec 40 % de l'argent qu'on avait. Les bots redéployés évitent les lieux où l'on se
bat déjà et préfèrent ceux qui sont proches. La partie finit dans l'un de 9 lieux (le Lazaret plus
rarement), jamais deux fois de suite au même endroit.

**Visée à la manette** : la vue est tournée et la caméra placée à chaque image (et non au rythme
de la physique, 60 fois par seconde), ce qui supprime une à deux images de retard sur un écran à
120 Hz. Courbe de réponse au choix (Dynamique, précise au centre ; Standard ; Linéaire), zone morte
du stick droit réglable (7 % par défaut), sensibilité verticale séparée, accélération quand le
stick est poussé à fond, gâchettes sensibles dès le début de la course. L'assistance à la visée
ralentit progressivement près d'une cible et la suit en partie quand on se déplace (assistance
rotationnelle). Vibrations (tirs selon l'arme, touches, éliminations, dégâts reçus, réceptions),
désactivables.

**Réglages** (lobby et pause), en quatre onglets : Affichage (taille et marges de l'interface,
qualité graphique — rendu 3D à 60 / 75 / 100 % —, i/s, mini-carte fixe ou tournante), Commandes
(sensibilités, sensibilité en visant, viser en maintenant ou en appuyant une fois, assistance à la
visée, axe inversé, **touches** de la manette et du clavier, **disposition tactile** : on déplace
chaque bouton, on règle sa taille et l'opacité), Son (général, tirs, pas, interface, ambiance), Jeu
(bots, difficulté, sprint automatique, plaques une à une ou d'affilée).

| | |
|---|---|
| ![Réglages](docs/captures/41b_reglages_commandes.jpg) | ![Son](docs/captures/41_reglages.jpg) |

| | |
|---|---|
| ![Classes](docs/captures/31_classes.jpg) | ![Choix d'arme](docs/captures/31b_classe.jpg) |
| ![Atouts](docs/captures/31c_atouts.jpg) | ![Armurier](docs/captures/31d_armurier.jpg) |
| ![Largage en partie](docs/captures/36_largage.jpg) | ![Visée holographique](docs/captures/26_visee.jpg) |

### Jalon 3 : les règles de Résurgence

On arrive au **lobby** : jouer une partie, s'entraîner au champ de tir, préparer ses **5 classes**
(arme principale, arme secondaire, un atout par colonne), régler l'affichage.

Une partie : saut d'avion au-dessus de l'île, pillage, puis **la Brume** referme l'aire de jeu en
6 phases (environ 10 minutes) jusqu'à l'un des lieux de fin (Lazaret, Cimetière, Citerne,
Cabanons, Salins). Hors du cercle, on perd de la vie à travers l'armure, de plus en plus vite.
Mort avant la phase 5 : on laisse un sac avec tout son butin et on **revient en chute libre**
dans la zone après 10 à 30 s, avec le pistolet de départ. À partir de la phase 5, chaque vie
compte. Sans adversaires, rester debout jusqu'à la fermeture complète donne la victoire.

L'argent ramassé s'utilise aux **5 stations d'achat** :

| Article | Prix |
|---|---|
| Largage de classe (une caisse descend près de la station ; on y choisit une de ses classes) | 4 500 € |
| Gilet de plaques (3 plaques dans le sac) | 900 € |
| Munitions (tout au maximum) | 500 € |
| Masque à gaz (25 s sans dégâts dans la Brume) | 1 200 € |
| Grenade · Fumigène | 600 € · 400 € |

Un largage de classe est offert à tout le monde au début de la phase 2. Les armes de classe
sont légendaires. Atouts (un par colonne) : **Double Temps**, **Pillard**, **Ravitailleur** ·
**Fixation rapide**, **Robuste**, **Dur à cuire** · **Amorti**, **Tête froide**, **Fouineur**.
Les chutes de plus de 6 m font des dégâts (sauf avec Amorti).

| | |
|---|---|
| ![Classe](docs/captures/31b_classe.jpg) | ![Largage de classe](docs/captures/36_largage.jpg) |
| ![La Brume](docs/captures/32_brume.jpg) | ![Dans la Brume](docs/captures/33_dans_la_brume.jpg) |
| ![Carte et cercles](docs/captures/34_carte_brume.jpg) | ![Station d'achat](docs/captures/35_boutique.jpg) |

### Jalons précédents

Mouvement du jalon 1 : sprint, sprint tactique, glissade et **cancel slide**, escalade de rebords,
accroupi / couché, nage, parachute (ouvrir, couper, rouvrir), redéploiement depuis un point haut.

| Action | Manette | Clavier / souris | Tactile |
|---|---|---|---|
| Se déplacer / regarder | Sticks | ZQSD / souris | Stick à gauche / glisser à droite |
| Tirer / viser | RT / LT | Clic gauche / clic droit | TIR (on peut glisser dessus pour viser) / VISER |
| Ramasser, ouvrir un coffre | X | E ou F | ACTION (apparaît quand c'est possible) |
| Recharger | X (quand il n'y a rien à ramasser) | R | RECH. |
| Changer d'arme | Y | 1, 2, molette | ARME |
| Plaque d'armure (maintenir) | Croix haut | 4 ou X | PLAQUE |
| Grenade · fumigène | RB · LB | G · T | GREN. · FUMI. (quand on en a) |
| Sauter, escalader, sauter de l'avion, ouvrir le parachute | A | Espace | SAUT |
| Accroupi · glissade en courant · annuler la glissade · couper le parachute (maintenir : couché) | B | C | ACCROUPI |
| Sprint (encore une fois en courant : sprint tactique) | L3 | Maj | SPRINT ou stick poussé au bord |
| Carte · pause et réglages | Select · Start | M · Échap | CARTE · II |

**Cancel slide** : en sprint, glisser (B), puis appuyer de nouveau sur B pendant la glissade : on
se relève en sprint sans perdre l'élan, et le sprint tactique est rechargé.

**Combat** : santé 100 qui remonte après 4,5 s sans dégâts, armure jusqu'à 150 en trois plaques
de 50 qui ne remontent pas. Dégâts par zone (tête, torse, jambes) et selon la distance. Marqueurs
de touche : blanc (corps), jaune (tête), bleu (armure), bleu épais (armure brisée), rouge
(élimination). À la manette et au tactile, la visée ralentit sur une cible et se cale dessus
quand on épaule.

| Arme | Type | Coups au torse (armure pleine) | Temps pour éliminer |
|---|---|---|---|
| Fusil d'assaut Faucon | Fusil d'assaut | 9 | 0,72 s |
| Mitrailleuse Titan | Mitrailleuse | 8 | 0,67 s |
| Mitraillette Vipère | Mitraillette | 11 | 0,75 s |
| Mitraillette Ouragan | Mitraillette | 12 | 0,66 s |
| Mini Uzi | Mitraillette | 13 | 0,66 s |
| Carabine K14 | Fusil tactique | 5 | 0,88 s |
| Fusil de précision Aiguille | Fusil de précision | 2 (1 dans la tête) | 1,15 s |
| Fusil à pompe Grêle | Fusil à pompe | 2 à bout portant | 0,85 s |
| Pistolet P9 | Pistolet | 10 | 1,26 s |
| Revolver Taureau | Pistolet | 5 | 1,68 s |

Raretés : commune, rare (bleu), épique (violet), légendaire (or) — chargeur plus grand, moins de
dispersion, visée plus rapide.

| | |
|---|---|
| ![Champ de tir](docs/captures/25_champ_de_tir.jpg) | ![Visée](docs/captures/26_visee.jpg) |
| ![Lunette](docs/captures/27_lunette.jpg) | ![Butin](docs/captures/28_butin.jpg) |
| ![Saut d'avion](docs/captures/20_avion.jpg) | ![Glissade](docs/captures/22_glissade.jpg) |

## Développement

- `data/ile.json` décrit l'île ; `python3 tools/gen_island.py` génère le relief, les sols, la
  végétation et les cartes (`assets/map/`, `docs/carte.png`).
- `tools/gen_assets.py` (repris de Dernière Vague) génère les textures et les sons.
- Vérifications : `godot --headless --fixed-fps 60 --path . -- --check` (relief, escaliers, glissade,
  cancel slide, sprint tactique, escalade, parachute, redéploiement, avion, nage, drone, interface,
  butin, ramassage, rechargement, balles pour éliminer au champ de tir, tête au fusil de précision,
  plaques, régénération, coffres, chutes, grenade, achats, largage et choix de classe, Brume,
  mort et réapparition, fin de partie et victoire en accéléré, chemins des bots vers chaque lieu et
  les étages, bot qui pille, abat un mannequin, gagne un duel, rejoint la zone sûre, élimination
  créditée au joueur, partie complète à 24 en accéléré).
- Maillage de navigation des bots : `godot --headless --path . -- --bake-nav` (à relancer après
  une modification de l'île) ; il est enregistré dans `assets/map/navigation.res`.
- Réglage des bots : `godot --headless --fixed-fps 60 --path . -- --sim --scale=2` joue une partie
  de 23 bots et affiche ce qu'ils font ; `-- --sim --visee` mesure leur précision.
- Captures de chaque lieu : `godot --path . -- --tour --shots=/tmp/captures`.
- Chaque push sur `main` vérifie l'île, compile l'APK (GitHub Actions) et publie une release.

## Aperçu de l'île

| | |
|---|---|
| ![Le Lazaret](docs/captures/01_lazaret.jpg) | ![La cour du Lazaret](docs/captures/02_lazaret_cour.jpg) |
| ![Le Port](docs/captures/08_port.jpg) | ![La Conserverie](docs/captures/07_conserverie.jpg) |
| ![Les Cabanons](docs/captures/10_cabanons.jpg) | ![Le Phare](docs/captures/03_phare.jpg) |
