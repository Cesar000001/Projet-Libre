# Le bestiaire des Pyrénées

## Ouvrir le site
Double-cliquer sur `index.html`. Rien à installer.

## Les fichiers
- `index.html` : la structure de la page
- `css/style.css` : l'apparence et le responsive (couleurs en haut du fichier)
- `js/data.js` : les milieux et les animaux
- `js/app.js` : menu, navigation, fiches et recherche
- `js/transitions.js` : les animations entre les milieux (couleurs, formes, durées)
- `images/` : les photos

## Ajouter ou remplacer un animal
Dans `js/data.js`, copier un bloc de `ESPECES` et changer ses valeurs.
- `id` doit être unique
- `milieu` : montagne, prairie, foret, cours-deau ou vallee
- `position` : [gauche, haut] en % de la photo (entre 40 et 60 à gauche pour être visible sur téléphone)
- `image` : PNG détouré placé dans `images/`, par exemple "images/isard.png"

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
