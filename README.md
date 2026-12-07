# Le bestiaire des Pyrénées

Le bestiaire des Pyrénées est un site qui présente des animaux des Pyrénées dans leur milieu de vie, des sommets jusqu'au village. On part d'une grande photo des Pyrénées, on choisit un milieu selon l'altitude, puis on clique sur un animal pour découvrir sa description. Projet libre réalisé par Souhaib Baoussar, Émeric Aubert et Énéa Theophin-Malm.

## Fonctionnalités

La page d'accueil montre une grande photo verticale des Pyrénées qu'on parcourt de bas en haut : on part de la prairie et on remonte en faisant défiler la page, par la forêt et la vallée, jusqu'aux sommets. Cinq milieux y sont placés selon l'altitude, de bas en haut : prairie, vallée, forêt, cours d'eau (le ruisseau du glacier) et montagne. Le menu suit le même ordre que l'image (de gauche à droite = de haut en bas). Le paysage dessiné (SVG) de la première version est gardé dans le projet : pour le remettre, il suffit de changer `ACCUEIL_ACTIF` (`"photo"` ou `"dessin"`) dans `js/data.js`. On entre dans un milieu en cliquant sur son étiquette ou sur son nom dans le menu.

Chaque milieu s'affiche avec sa photo et ses animaux placés dans le décor. Un clic sur un animal ouvre sa fiche : une photo de l'animal dans son milieu naturel qui remplit le cadre (avec son crédit), puis nom, nom latin, milieu, altitude et description. La base contient au départ dix animaux, deux par milieu. Chaque animal a une taille proportionnelle à sa vraie taille (un ours est plus grand qu'un papillon, mais le papillon reste assez grand pour être cliqué) et une zone où il vit : au sol, en vol, dans les arbres ou dans l'eau. Un ours ne peut donc pas se retrouver dans le ciel, ni un aigle dans l'eau.

Le champ de recherche de la barre de navigation et le bouton « Espèces », qui ouvre la liste de tous les animaux, permettent de trouver un animal par son nom courant ou latin, avec ou sans accents. Si on n'est pas déjà dans le milieu de l'animal choisi, le bouton « Voir dans son milieu » permet d'y aller.

Quand on change de milieu, un décor animé se referme sur l'écran puis s'ouvre sur le nouveau lieu : des nuages pour la montagne, des feuilles pour la prairie, des sapins pour la forêt, des vagues pour le cours d'eau et des fleurs pour la vallée. Le retour à l'accueil se fait avec un simple fondu.

L'équipe peut ajouter un animal directement sur le site : le lien discret « Espace équipe », en bas de la fenêtre « Espèces », permet de se connecter, et le bouton « Ajouter un animal » apparaît ensuite. Après connexion, on remplit son nom, son milieu de vie et sa description, et on peut ajouter un nom latin, une altitude, une image et une photo dans son milieu (avec son crédit). On choisit où il vit (au sol, en vol, dans les arbres ou dans l'eau) et sa taille avec un curseur, puis on clique ou on fait glisser le point sur la photo du milieu : les rectangles verts montrent où l'animal peut se trouver, et l'image apparaît à la taille réglée. Depuis une fiche, l'équipe peut aussi modifier ou supprimer un animal. Les visiteurs voient les animaux mais ne peuvent rien changer.

Le site s'utilise aussi sur téléphone : le menu des milieux passe en bas de l'écran, la photo remplit l'écran sans qu'on ait à la faire défiler et les fiches prennent tout l'écran.

## Technologies

| Rôle | Choix |
|---|---|
| Interface | HTML, CSS et JavaScript, sans framework |
| Base de données, comptes et images | [Supabase](https://supabase.com) (PostgreSQL) |
| Bibliothèque côté navigateur | `supabase-js` |
| Animations | Dessins SVG animés avec `element.animate()` |
| Fenêtres (fiche et recherche) | Balise HTML `<dialog>` |
| Police | Inter (Google Fonts) |
| Prototype | Figma |

Il n'y a pas de serveur à nous : le navigateur parle directement à Supabase.

## Structure du projet

```
├── index.html          Accueil, milieux, fiche et recherche
├── confidentialite.html  Mentions légales et confidentialité
├── css/
│   └── style.css       Apparence et version mobile (couleurs en haut du fichier)
├── js/
│   ├── config.js       Adresse et clé publique du projet Supabase
│   ├── base.js         Lecture et écriture dans la base, images et comptes
│   ├── data.js         Les milieux et les animaux de secours
│   ├── transitions.js  Les animations entre les milieux
│   ├── app.js          Menu, navigation, fiches et recherche
│   └── edition.js      Connexion et formulaire d'ajout d'un animal
├── sql/schema.sql      Toute la base de données
├── sql/mise-a-jour-taille-zone.sql  Ajoute la zone et la taille à une base déjà créée
├── images/             La photo d'accueil, le dessin d'accueil (SVG, en réserve) et une photo par milieu
│   ├── animaux/        Les animaux détourés (WebP transparent)
│   └── photos/         Les photos des fiches, dans le milieu naturel (WebP, 3:2)
└── NOTES.md            Notes de travail
```

## Organisation du code

L'accueil et les milieux tiennent dans une seule page, `index.html` ; `confidentialite.html` est un texte à part. La partie de l'adresse après le `#` (par exemple `#foret`) indique l'écran demandé, et `afficherPage()` montre l'accueil ou le milieu correspondant. Le bouton retour du navigateur fonctionne donc normalement.

Les scripts sont chargés à la fin de la page et leur ordre compte : `supabase-js`, `config.js`, `base.js`, `data.js`, `transitions.js`, `app.js` puis `edition.js`. Seul `base.js` parle à la base. Le menu, les étiquettes de l'accueil et les animaux ne sont pas écrits dans le HTML, `app.js` les crée à partir des données. Les textes saisis sont affichés avec `textContent`, pour qu'ils ne puissent pas injecter de code.

Les points de l'accueil sont placés en pourcentage de l'image (photo ou dessin, réglages dans `ACCUEILS` de `data.js`), pour rester au même endroit du décor quelle que soit la taille de l'écran. Dans un milieu, la photo remplit l'écran (recadrée si besoin, voir `focus` dans `data.js`) et les animaux sont placés en pourcentage de l'écran : ils restent visibles sur tous les appareils. Les positions sont données pour un écran de 1440 × 900 ; sur un autre écran (un téléphone, par exemple), chaque animal est ramené au point le plus proche de sa zone qui reste visible. La taille d'un animal vient de sa vraie taille (voir `TAILLE_PAR_DEFAUT` dans `data.js`) et il paraît un peu plus grand quand il est placé plus bas sur la photo, parce qu'il est plus près. Pendant une transition, la page change derrière le décor et on attend le chargement de la photo (1,5 seconde maximum) avant de rouvrir. Les transitions sont coupées si la personne a demandé moins d'animations dans son système.

## Base de données

Tout est dans [`sql/schema.sql`](sql/schema.sql). Les milieux, eux, restent dans [`js/data.js`](js/data.js).

| Élément | Contenu |
|---|---|
| Table `especes` | Nom, nom latin, milieu, description, altitude, image, photo de la fiche et son crédit, emoji, place sur la photo, zone (sol, air, arbres, eau) et taille à l'écran |
| Table `editeurs` | Les comptes autorisés à modifier le bestiaire |
| Stockage `animaux` | Les images (réduites à 800 pixels) et les photos (1 200 pixels), réduites par le site avant l'envoi |

La clé publique de `config.js` est visible par tout le monde, c'est normal. La protection repose sur la sécurité au niveau des lignes (RLS) : tout le monde peut lire les animaux, mais seuls les comptes inscrits dans `editeurs` peuvent les ajouter, les modifier ou les supprimer.

Si la base a été créée avant l'ajout de la zone et de la taille, il suffit de coller [`sql/mise-a-jour-taille-zone.sql`](sql/mise-a-jour-taille-zone.sql) dans **SQL Editor** : il ajoute les colonnes de zone, de taille, de photo et de crédit, puis met en place les images détourées et les photos des seize premiers animaux (les dix de départ et les six ajoutés à la main). Pour un nouvel animal, on ajoute deux lignes dans ce même fichier, toujours au même format : une pour l'image détourée et sa place, une pour la photo et son crédit. Les photos viennent de Wikimedia Commons ; leurs auteurs et licences sont listés dans `NOTES.md`.

Si la base n'est pas configurée ou ne répond pas, le site affiche la liste de secours de `data.js`, qui ne contient pas les animaux ajoutés depuis.

## Installation

Il faut d'abord créer un projet sur [supabase.com](https://supabase.com), puis coller le contenu de `sql/schema.sql` dans **SQL Editor** et cliquer sur Run. Le script peut être relancé sans risque.

Ensuite on crée un compte pour chaque membre de l'équipe dans **Authentication > Users > Add user**, en cochant **Auto Confirm User**. Pour leur donner les droits, on reprend les dernières lignes de `schema.sql`, on y met leurs adresses et on les exécute.

Enfin on remplit `SUPABASE_URL` et `SUPABASE_CLE_PUBLIQUE` dans `js/config.js` avec l'adresse du projet et sa clé publique (`sb_publishable_...`). Il ne faut jamais y mettre la clé secrète.

On ouvre ensuite `index.html`, ou on utilise l'extension Live Server de VS Code. Une connexion internet est nécessaire pour la base.
