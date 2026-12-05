# Le bestiaire des Pyrénées

## Ouvrir le site
Double-cliquer sur `index.html`, ou utiliser Live Server dans VS Code.
La base de données se configure une seule fois (voir README, « Installation »).

## Les fichiers
- `index.html` : la structure de la page
- `confidentialite.html` : mentions légales et confidentialité (passages « à compléter »)
- `css/style.css` : l'apparence et le responsive (couleurs en haut du fichier)
- `js/config.js` : adresse et clé publique Supabase
- `js/base.js` : tout ce qui parle à la base de données
- `js/data.js` : les milieux et les animaux de secours
- `js/edition.js` : connexion et formulaire des animaux
- `sql/schema.sql` : création de la base
- `js/app.js` : menu, navigation, fiches et recherche
- `js/transitions.js` : les animations entre les milieux (couleurs, formes, durées)
- `images/` : les photos

## Ajouter ou modifier un animal
Sur le site : « Espèces », puis « Espace équipe » (en petit, tout en bas) pour se
connecter. Le bouton « Ajouter un animal » apparaît ensuite. Pour modifier ou
supprimer, ouvrir la fiche en étant connecté.
- Un PNG détouré rend mieux sur la photo.
- Placer l'animal entre les pointillés pour qu'il soit visible sur téléphone.
- Pas de base ou pas de réponse : le site montre `ESPECES_SECOURS` de `data.js`.
- Un projet Supabase gratuit peut se mettre en pause : le vérifier avant une présentation.

## Comment ça marche
- L'adresse change (`#montagne`, `#foret`...) et `afficherPage()` montre le bon écran.
- Les points sont placés en pourcentage : ils suivent la photo à toutes les tailles.
- Les fenêtres utilisent la balise HTML `<dialog>`.
- Les transitions sont des dessins SVG animés avec `element.animate()`.
- Pas d'animation visible ? Vérifier dans Windows : Paramètres > Accessibilité >
  Effets visuels > Effets d'animation (activé).

## À compléter avant le rendu
- Les 10 animaux sont provisoires : vérifier les textes et ajouter les altitudes et les sources.
- Remplacer les emojis par des images détourées.
- Vérifier les couleurs et la police par rapport au Figma (estimées à l'œil).

## Photos
Provenance et droits à indiquer pour chaque photo. `prairie.jpg` est signée
Arie Vandervelden : usage scolaire non publié, ne pas retirer la signature.
Ne pas mettre ces photos dans un dépôt public.
