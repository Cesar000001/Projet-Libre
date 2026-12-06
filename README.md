# Le bestiaire des Pyrénées

Le bestiaire des Pyrénées est un site qui présente des animaux des Pyrénées dans leur milieu de vie, des sommets jusqu'au village. On part d'un paysage dessiné, on choisit un milieu selon l'altitude, puis on clique sur un animal pour découvrir sa description. Projet libre réalisé par Souhaib Baoussar, Émeric Aubert et Énéa Theophin-Malm.

## Fonctionnalités

La page d'accueil montre un paysage dessiné (en SVG) qu'on parcourt de bas en haut : on part de la prairie fleurie et on remonte en faisant défiler la page, par le village, la forêt et le torrent, jusqu'aux sommets. Cinq milieux y sont placés selon l'altitude : prairie, vallée, cours d'eau, forêt et montagne. On entre dans un milieu en cliquant sur son étiquette ou sur son nom dans le menu.

Chaque milieu s'affiche avec sa photo et ses animaux placés dans le décor. Un clic sur un animal ouvre sa fiche : nom, nom latin, milieu, altitude et description. La base contient au départ dix animaux, deux par milieu.

Le champ de recherche de la barre de navigation et le bouton « Espèces », qui ouvre la liste de tous les animaux, permettent de trouver un animal par son nom courant ou latin, avec ou sans accents. Si on n'est pas déjà dans le milieu de l'animal choisi, le bouton « Voir dans son milieu » permet d'y aller.

Quand on change de milieu, un décor animé se referme sur l'écran puis s'ouvre sur le nouveau lieu : des nuages pour la montagne, des feuilles pour la prairie, des sapins pour la forêt, des vagues pour le cours d'eau et des fleurs pour la vallée. Le retour à l'accueil se fait avec un simple fondu.

L'équipe peut ajouter un animal directement sur le site : le lien discret « Espace équipe », en bas de la fenêtre « Espèces », permet de se connecter, et le bouton « Ajouter un animal » apparaît ensuite. Après connexion, on remplit son nom, son milieu de vie et sa description, et on peut ajouter un nom latin, une altitude et une image. On clique ensuite sur la photo du milieu pour choisir sa place. Depuis une fiche, l'équipe peut aussi modifier ou supprimer un animal. Les visiteurs voient les animaux mais ne peuvent rien changer.

Le site s'utilise aussi sur téléphone : le menu des milieux passe en bas de l'écran, on fait glisser la photo pour explorer le décor et les fiches prennent tout l'écran.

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
├── images/             Le dessin d'accueil (SVG) et une photo par milieu
└── NOTES.md            Notes de travail
```

## Organisation du code

L'accueil et les milieux tiennent dans une seule page, `index.html` ; `confidentialite.html` est un texte à part. La partie de l'adresse après le `#` (par exemple `#foret`) indique l'écran demandé, et `afficherPage()` montre l'accueil ou le milieu correspondant. Le bouton retour du navigateur fonctionne donc normalement.

Les scripts sont chargés à la fin de la page et leur ordre compte : `supabase-js`, `config.js`, `base.js`, `data.js`, `transitions.js`, `app.js` puis `edition.js`. Seul `base.js` parle à la base. Le menu, les étiquettes de l'accueil et les animaux ne sont pas écrits dans le HTML, `app.js` les crée à partir des données. Les textes saisis sont affichés avec `textContent`, pour qu'ils ne puissent pas injecter de code.

Les points de l'accueil et les animaux sont placés en pourcentage du dessin ou de la photo, pour rester au même endroit du décor quelle que soit la taille de l'écran. Pendant une transition, la page change derrière le décor et on attend le chargement de la photo (1,5 seconde maximum) avant de rouvrir. Les transitions sont coupées si la personne a demandé moins d'animations dans son système.

## Base de données

Tout est dans [`sql/schema.sql`](sql/schema.sql). Les milieux, eux, restent dans [`js/data.js`](js/data.js).

| Élément | Contenu |
|---|---|
| Table `especes` | Nom, nom latin, milieu, description, altitude, image, emoji et place sur la photo |
| Table `editeurs` | Les comptes autorisés à modifier le bestiaire |
| Stockage `animaux` | Les images, réduites à 800 pixels par le site avant l'envoi |

La clé publique de `config.js` est visible par tout le monde, c'est normal. La protection repose sur la sécurité au niveau des lignes (RLS) : tout le monde peut lire les animaux, mais seuls les comptes inscrits dans `editeurs` peuvent les ajouter, les modifier ou les supprimer.

Si la base n'est pas configurée ou ne répond pas, le site affiche la liste de secours de `data.js`, qui ne contient pas les animaux ajoutés depuis.

## Installation

Il faut d'abord créer un projet sur [supabase.com](https://supabase.com), puis coller le contenu de `sql/schema.sql` dans **SQL Editor** et cliquer sur Run. Le script peut être relancé sans risque.

Ensuite on crée un compte pour chaque membre de l'équipe dans **Authentication > Users > Add user**, en cochant **Auto Confirm User**. Pour leur donner les droits, on reprend les dernières lignes de `schema.sql`, on y met leurs adresses et on les exécute.

Enfin on remplit `SUPABASE_URL` et `SUPABASE_CLE_PUBLIQUE` dans `js/config.js` avec l'adresse du projet et sa clé publique (`sb_publishable_...`). Il ne faut jamais y mettre la clé secrète.

On ouvre ensuite `index.html`, ou on utilise l'extension Live Server de VS Code. Une connexion internet est nécessaire pour la base.
