# Le bestiaire des Pyrénées

## Ouvrir le site
Double-cliquer sur `index.html`, ou utiliser Live Server dans VS Code.
La base de données se configure une seule fois (voir README, « Installation »).

## Les fichiers
- `index.html` : la structure de la page
- `confidentialite.html` : mentions légales et confidentialité (version courte)
- `css/style.css` : l'apparence et le responsive (couleurs en haut du fichier)
- `js/config.js` : adresse et clé publique Supabase
- `js/base.js` : tout ce qui parle à la base de données
- `js/data.js` : les milieux et les animaux de secours
- `js/faune-apercu.js` : aperçu temporaire de toute la faune regroupée (à ouvrir avec `index.html?apercu`). Ces animaux sont aussi dans la base, en « étiquette seule » (visibles dans la liste des espèces, dans leur milieu seulement avec « Voir dans son milieu »)
- `js/edition.js` : connexion et formulaire des animaux
- `sql/schema.sql` : création de la base
- `sql/ajout-faune.sql` : ajoute dans la base toute la faune regroupée (133 entrées, visibles). Plus utile : la partie 3 bis de `sql/mise-a-jour-taille-zone.sql` ajoute déjà ces animaux, en « étiquette seule »
- `js/app.js` : menu, navigation, fiches et recherche
- `js/transitions.js` : les animations entre les milieux (couleurs, formes, durées)
- `images/` : les photos du site ; `images/animaux/` = animaux détourés, `images/photos/` = photos des fiches

## Ajouter ou modifier un animal
Sur le site : « Espèces », puis « Espace équipe » (en petit, tout en bas) pour se
connecter. Le bouton « Ajouter un animal » apparaît ensuite. Pour modifier ou
supprimer, ouvrir la fiche en étant connecté.
- Un PNG détouré rend mieux sur la photo.
- Chaque animal peut avoir une « photo dans son milieu » (champ `photo`, en 3:2) : elle remplit le cadre de sa fiche, avec son crédit (champ `credit`) en bas à droite. Sans photo, la fiche montre l'image détourée comme avant.
- « Où vit-il ? » limite l'endroit où on peut poser l'animal (rectangles verts) : pas d'ours dans le ciel.
- Le curseur de taille règle la taille à l'écran ; l'image apparaît sur la photo à cette taille.
- Les zones de chaque milieu sont dans `MILIEUX` (`zones`, `data.js`), pour un écran de 1440 × 900.
- Les animaux de départ ont leur image dans `images/animaux/` et leur photo dans `images/photos/` (les champs `image` et `photo` de la base commencent alors par `images/`).
- Pas de base ou pas de réponse : le site montre `ESPECES_SECOURS` de `data.js`.
- Un projet Supabase gratuit peut se mettre en pause : le vérifier avant une présentation.

## Comment ça marche
- L'adresse change (`#montagne`, `#foret`...) et `afficherPage()` montre le bon écran.
- Accueil : les points sont placés en pourcentage de l'image (réglages dans `ACCUEILS`, `data.js`). Milieux : la photo remplit l'écran
  (recadrée, sans défilement) et les animaux sont placés en pourcentage de l'écran. Sur un autre écran que 1440 × 900,
  `placeAffichee()` (`app.js`) ramène chaque animal au point visible le plus proche de sa zone.
- Les fenêtres utilisent la balise HTML `<dialog>`.
- Les transitions sont des dessins SVG animés avec `element.animate()`.
- Pas d'animation visible ? Vérifier dans Windows : Paramètres > Accessibilité >
  Effets visuels > Effets d'animation (activé).

## À compléter avant le rendu
- Mentions légales (`confidentialite.html`) : ajouter le nom de famille d'Énéa, un contact,
  l'auteur et la licence des photos de la montagne, de la forêt, du cours d'eau et de la vallée, et la
  source des images détourées qui manquent (renard roux, lagopède alpin, aigle royal, les 10 animaux de
  départ, cincle plongeur). La région Supabase (us-east-1) et les crédits des photos d'accueil et des
  fiches y sont déjà.
- Les 10 animaux sont provisoires : vérifier les textes et ajouter les altitudes et les sources.
- Remplacer les emojis par des images détourées (16 faites sur 133 : les 10 de départ et les 6 ajoutés à la main ; le reste après validation).
- Si la base existe déjà : lancer `sql/mise-a-jour-taille-zone.sql` dans Supabase (SQL Editor). Pour chaque nouvel animal détouré, ajouter une ligne « update » dans la partie 3 de ce fichier (image, place, zone, taille) et une dans la partie 4 (photo et crédit) : toujours le même format, dans le même fichier.
- Vérifier les couleurs et la police par rapport au Figma (estimées à l'œil).

## Accueil : photo ou dessin
L'accueil existe en deux versions, gardées toutes les deux : la photo (`images/accueil-photo.jpg`) et le
paysage dessiné d'origine (`images/accueil-scene.svg`). Pour passer de l'une à l'autre, changer
`ACCUEIL_ACTIF` dans `js/data.js` (`"photo"` ou `"dessin"`) : les positions des étiquettes et le
réglage pour téléphone sont dans `ACCUEILS`, pour chacune des deux. L'ordre des étiquettes suit l'image
(`ordre` dans `ACCUEILS`) : photo = montagne, cours d'eau, vallée, forêt, prairie ; dessin = montagne,
forêt, cours d'eau, vallée, prairie. Le menu du haut a son propre ordre (`ORDRE_MENU` dans `js/data.js`) :
montagne, cours d'eau, prairie, forêt, vallée.

## Photos
Photo d'accueil : « Vallée de Luz-Gavarnie et vallée d'Ossau depuis la Hourquette d'Alans », par
Guillaume Baviere, licence CC BY-SA 2.0, Wikimedia Commons (prise le 29 juillet 2013). Elle est
réduite à 2 400 px de large pour le site. À citer dans les mentions légales (auteur + licence).
Provenance et droits à indiquer pour chaque photo. Les cinq photos des milieux ont été remplacées
par de nouvelles : retrouver la source et l'auteur de chacune. Le site est publié avec GitHub Pages
(https://cesar000001.github.io/Projet-Libre/) et le dépôt est public : les crédits doivent donc être
complets dans `confidentialite.html`.

## Sources des animaux détourés
Les 16 images de `images/animaux/` sont des photos détourées (fond retiré) puis réduites à 640 px au plus.
Les originaux et leur galerie sont dans Canva (https://www.canva.com/d/bLZo1ffvWIgbIy6).
Pour les 6 derniers, la source trouvée sur Wikimedia Commons (licence à revérifier avant les mentions légales) :
- Hermine : Steve Hillebrand, U.S. Fish and Wildlife Service (domaine public).
- Cerf élaphe : Jörg Hempel, CC BY-SA 3.0 de.
- Renard roux : Charles J. Sharp, licence CC BY-SA (version à confirmer).
- Vautour fauve : Pierre Dalous, CC BY-SA 3.0.
- Lagopède alpin : fichier « Lagopus muta (Bernese Oberland).jpg » (auteur à confirmer).
- Aigle royal : photo déjà dans la base avant le détourage (source inconnue : à retrouver).
- Les 10 animaux de départ : sources à retrouver aussi.

## Photos des fiches (`images/photos/`)
Les 17 photos sont des images de Wikimedia Commons recadrées en 3:2 (1000 × 667 px, WebP). Leur crédit est dans le champ `credit` de la base (partie 4 de `sql/mise-a-jour-taille-zone.sql`) et affiché sur la fiche. Auteur et licence, à reprendre dans les mentions légales :
- isard : Tamás Cserkész · CC BY 2.0
- gypaete-barbu : Juan Carlos Noreña · CC BY-SA 4.0
- marmotte-des-alpes : Bernie · domaine public
- apollon : Francescapalli · CC BY-SA 4.0
- ours-brun : Isiwal · CC BY-SA 4.0
- grand-tetras : Simon Bailey · CC BY 2.0
- desman-des-pyrenees : David Perez · CC BY 3.0
- calotriton-des-pyrenees : DAGOR53 · CC BY-SA 3.0
- chevreuil : Kristian Pikner · CC BY-SA 4.0
- milan-royal : Charles J. Sharp · CC BY-SA 4.0
- aigle-royal : Rocky · CC BY 2.0
- vautour-fauve : Pierre Dalous · CC BY-SA 3.0
- cerf-elaphe : Luc Viatour · CC BY-SA 3.0
- hermine : Marton Berntsen · CC BY-SA 4.0
- lagopede-alpin : Böhringer Friedrich · CC BY-SA 2.5
- renard-roux : Artemy Voikhansky · CC BY-SA 4.0
- cincle-plongeur : Alun Williams333 (1er février 2017) · CC BY-SA 4.0, licence à revérifier sur Wikimedia Commons
- cincle-plongeur, image détourée (étiquette dans le cours d'eau) : photo d'un cincle en vol, auteur et licence à retrouver avant les mentions légales
