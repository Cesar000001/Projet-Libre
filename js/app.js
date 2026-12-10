// Le cœur du site : navigation, pages des milieux, fiches et recherche
// Les milieux viennent de data.js, les animaux de la base (base.js)

const $ = (selector) => document.querySelector(selector);

const menu = $("#menu");
const home = $("#home");
const habitat = $("#habitat");
const panorama = $("#panorama");
const stage = $("#stage");
const photo = $("#habitat-photo");
const sheet = $("#sheet");
const search = $("#search");
const searchInput = $("#search-input");

// Aperçu temporaire : avec index.html?apercu on voit toute la faune de js/faune-apercu.js, sans la base
const apercu = location.search.includes("apercu");

// Avec la base, la liste est remplie par chargerEspeces(), sinon on prend celle de secours
let especes = apercu ? FAUNE_APERCU : (base ? [] : ESPECES_SECOURS);
let equipe = false;       // vrai si quelqu'un de l'équipe est connecté (voir edition.js)
let animalAffiche = null; // l'animal de la fiche ouverte
let etiquetteDemandee = null; // l'id d'un animal « étiquette seule » qu'on a demandé à voir dans son milieu

// Retrouve un milieu avec son id
const trouverMilieu = (id) => MILIEUX.find((milieu) => milieu.id === id);

// Crée un élément HTML (balise, classe et texte si besoin)
function creer(balise, classe, texte) {
  const element = document.createElement(balise);
  if (classe) element.className = classe;
  if (texte) element.textContent = texte;
  return element;
}

// Les icônes du menu
const ICONES = {
  "montagne": '<path d="M3 19 L9 8 L13 15 L15.5 11 L21 19 Z"/>',
  "prairie": '<path d="M5 20 C6 15 6 12 4 9 M11 20 C11 13 12 9 15 6 M16 20 C16 16 18 14 21 13"/>',
  "foret": '<path d="M12 3 L7 10 H10 L5 17 H19 L14 10 H17 Z M12 17 V21"/>',
  "cours-deau": '<path d="M3 7 q4.5 -4 9 0 t9 0 M3 12.5 q4.5 -4 9 0 t9 0 M3 18 q4.5 -4 9 0 t9 0"/>',
  "vallee": '<path d="M2 7 L10 19 M22 7 L14 19 M2 20 H22"/><circle cx="12" cy="8" r="3"/>'
};

// L'image de l'animal, ou son emoji s'il n'en a pas
function visuel(espece) {
  if (espece.image) {
    const img = creer("img", "visuel");
    img.src = espece.image;
    img.alt = "";
    return img;
  }
  const emoji = creer("span", "visuel visuel--emoji", espece.icone);
  emoji.setAttribute("aria-hidden", "true");
  return emoji;
}

/* ---------- Taille et place des animaux ---------- */

// Plus un animal est bas sur la photo, plus il est près de nous : on l'agrandit un peu
// (les oiseaux en vol et ceux dans les arbres gardent leur taille)
function profondeur(milieu, zone, y) {
  if (!milieu.horizon || zone === "air" || zone === "arbres") return 1;
  const avancee = Math.min(1, Math.max(0, (y - milieu.horizon) / (84 - milieu.horizon)));
  return 0.75 + 0.35 * avancee;
}

// Taille de l'animal à l'écran (en % de la largeur)
function tailleAffichee(animal, milieu, y = animal.position[1]) {
  return (animal.taille ?? TAILLE_PAR_DEFAUT) * profondeur(milieu, animal.zone, y);
}

// Le point des rectangles le plus proche de (x, y)
function ramenerDansRectangles(rectangles, x, y) {
  let meilleur = null;
  rectangles.forEach(([gauche, haut, droite, bas]) => {
    const px = Math.min(droite, Math.max(gauche, x));
    const py = Math.min(bas, Math.max(haut, y));
    const distance = (px - x) ** 2 + (py - y) ** 2;
    if (!meilleur || distance < meilleur.distance) meilleur = { x: px, y: py, distance };
  });
  return [meilleur.x, meilleur.y];
}

// Pareil mais avec la zone où vit l'animal, pour pas qu'il se retrouve n'importe où
const ZONE_ENTIERE = [[5, 12, 95, 84]]; // la partie de l'écran visible et cliquable
function ramenerDansZone(milieu, zone, x, y) {
  return ramenerDansRectangles(milieu.zones[zone] || ZONE_ENTIERE, x, y);
}

// Les positions et les zones sont données pour un écran de 1440 × 900
// Sur un autre écran (téléphone...) la photo est recadrée, donc on recalcule où ça tombe
const ECRAN_REFERENCE = [1440, 900];

// Taille et décalage de la photo sur un écran l × h (comme "object-fit: cover" en CSS)
function cadrePhoto(milieu, l, h) {
  const largeur = Math.max(l, h * milieu.ratio);
  const hauteur = largeur / milieu.ratio;
  return { largeur, hauteur, gauche: (largeur - l) * milieu.focus[0], haut: (hauteur - h) * milieu.focus[1] };
}

// Passe d'un point de l'écran de référence au même point sur l'écran actuel
function versEcran(milieu, x, y) {
  const [lr, hr] = ECRAN_REFERENCE;
  const avant = cadrePhoto(milieu, lr, hr);
  const apres = cadrePhoto(milieu, innerWidth, innerHeight);
  const surPhoto = [(x / 100 * lr + avant.gauche) / avant.largeur, (y / 100 * hr + avant.haut) / avant.hauteur];
  return [(surPhoto[0] * apres.largeur - apres.gauche) / innerWidth * 100,
          (surPhoto[1] * apres.hauteur - apres.haut) / innerHeight * 100];
}

// Où poser l'animal sur l'écran actuel : on garde sa place, puis on le ramène dans sa zone
// (le desman reste dans l'eau, l'aigle dans le ciel, même sur téléphone)
function placeAffichee(milieu, animal) {
  const zones = (milieu.zones[animal.zone] || ZONE_ENTIERE)
    .map(([gauche, haut, droite, bas]) => {
      const [g, h] = versEcran(milieu, gauche, haut);
      const [d, b] = versEcran(milieu, droite, bas);
      return [Math.max(5, g), Math.max(12, h), Math.min(95, d), Math.min(84, b)];
    })
    .filter(([gauche, haut, droite, bas]) => gauche < droite && haut < bas);
  return ramenerDansRectangles(zones.length ? zones : ZONE_ENTIERE, animal.position[0], animal.position[1]);
}

/* ---------- Construction du menu et de l'accueil ---------- */

// L'image de l'accueil et sa mise en page viennent de ACCUEIL (js/data.js)
const imageAccueil = $("#accueil-image");
imageAccueil.src = ACCUEIL.image;
imageAccueil.alt = ACCUEIL.alt;
imageAccueil.width = ACCUEIL.largeur;
imageAccueil.height = ACCUEIL.hauteur;
panorama.style.setProperty("--accueil-ratio", ACCUEIL.largeur + " / " + ACCUEIL.hauteur);
panorama.style.setProperty("--accueil-tel-largeur", ACCUEIL.tel.largeur + "%");
panorama.style.setProperty("--accueil-tel-decalage", ACCUEIL.tel.decalage + "%");

// Pour chaque milieu on crée le lien du menu, dans l'ordre de ORDRE_MENU (data.js)
ORDRE_MENU.map(trouverMilieu).forEach((milieu) => {
  const lien = creer("a", "tab");
  lien.href = "#" + milieu.id;
  lien.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true">' + ICONES[milieu.id] + "</svg>";
  lien.append(creer("span", "", milieu.nom));
  menu.append(lien);
});

// Et son repère sur l'accueil, dans l'ordre de l'image
ACCUEIL.ordre.map(trouverMilieu).forEach((milieu) => {
  const place = ACCUEIL.reperes[milieu.id];
  const [x, y] = place.dot;
  const repere = creer("a", "marker marker--" + place.side + (place.fixe ? " marker--fixe" : ""));
  repere.href = "#" + milieu.id;
  repere.style.left = x + "%";
  repere.style.top = y + "%";
  repere.append(creer("span", "marker__dot"), creer("span", "marker__label", milieu.nom));
  panorama.append(repere);
});

/* ---------- Affichage d'un milieu ---------- */

// Change la photo de fond et pose les animaux
function afficherMilieu(milieu) {
  photo.src = milieu.image;
  photo.alt = milieu.alt;
  photo.style.setProperty("--focus-x", milieu.focus[0] * 100 + "%");
  photo.style.setProperty("--focus-y", milieu.focus[1] * 100 + "%");

  afficherAnimaux();
  afficherAide();
}

// Pose sur la photo les animaux du milieu affiché
// Un animal « étiquette seule » (image détourée et nom) est posé seulement si on a cliqué sur « Voir dans son milieu » dans sa fiche
function afficherAnimaux() {
  // On enlève les animaux déjà posés puis on met ceux du milieu
  stage.querySelectorAll(".animal").forEach((animal) => animal.remove());
  const milieu = trouverMilieu(pageActuelle);

  especes.filter((e) => e.milieu === pageActuelle && (!e.etiquetteSeule || e.id === etiquetteDemandee)).forEach((espece) => {
    const bouton = creer("button", espece.etiquetteSeule ? "animal animal--etiquette" : "animal");
    bouton.type = "button";
    const [x, y] = placeAffichee(milieu, espece);
    bouton.style.left = x + "%";
    bouton.style.top = y + "%";
    bouton.style.setProperty("--taille", tailleAffichee(espece, milieu).toFixed(1));
    bouton.append(visuel(espece), creer("span", "animal__name", espece.nom));
    bouton.addEventListener("click", () => ouvrirFiche(espece));
    stage.append(bouton);

    // L'animal doit pas dépasser de l'écran, sinon on le rapproche du bord
    const boite = bouton.getBoundingClientRect();
    const demi = boite.width / 2 + 8;
    bouton.style.left = Math.min(innerWidth - demi, Math.max(demi, boite.left + boite.width / 2)) + "px";
  });
}

// Si l'écran change de forme (téléphone qu'on tourne, fenêtre redimensionnée) on replace les animaux
let delaiRedimension;
window.addEventListener("resize", () => {
  clearTimeout(delaiRedimension);
  delaiRedimension = setTimeout(() => { if (trouverMilieu(pageActuelle)) afficherAnimaux(); }, 150);
});

// Va chercher les animaux dans la base (ou garde ceux de secours si ça marche pas)
async function chargerEspeces() {
  if (!base || apercu) return;
  try {
    especes = await lireEspeces();
  } catch (erreur) {
    console.error(erreur);
    if (!especes.length) especes = ESPECES_SECOURS;
    annoncer("La base de données ne répond pas");
  }
  afficherAnimaux();
  if (search.open) afficherResultats();
  if (!listeRecherche.hidden) afficherSuggestions();
}

// Petit message qui s'affiche 4 secondes en haut de l'écran
let delaiAnnonce;
function annoncer(texte) {
  const message = $("#notice");
  message.textContent = texte;
  message.hidden = false;
  clearTimeout(delaiAnnonce);
  delaiAnnonce = setTimeout(() => { message.hidden = true; }, 4000);
}

// Le petit "Cliquez sur un animal" qui disparaît tout seul
function afficherAide() {
  const tactile = matchMedia("(pointer: coarse)").matches;
  const message = $("#habitat-hint");
  message.textContent = tactile ? "Touchez un animal" : "Cliquez sur un animal";
  message.getAnimations().forEach((animation) => animation.cancel());
  message.animate([{ opacity: 1 }, { opacity: 1, offset: 0.85 }, { opacity: 0 }],
    { duration: 5000, fill: "forwards" });
}

/* ---------- Navigation (l'adresse contient #montagne, #foret...) ---------- */

let pageActuelle = null;
let navigationEnCours = false;

// La page demandée dans l'adresse : l'id d'un milieu, sinon "accueil"
function pageDemandee() {
  const milieu = trouverMilieu(location.hash.slice(1));
  return milieu ? milieu.id : "accueil";
}

// Affiche l'accueil ou un milieu
function afficherPage(id) {
  const milieu = trouverMilieu(id);
  pageActuelle = id;

  home.hidden = Boolean(milieu);
  habitat.hidden = !milieu;

  menu.querySelectorAll("a").forEach((lien) => {
    if (lien.hash === "#" + id) lien.setAttribute("aria-current", "page");
    else lien.removeAttribute("aria-current");
  });

  // L'étiquette demandée reste seulement dans le milieu de son animal : dès qu'on va ailleurs elle disparaît
  const demande = especes.find((e) => e.id === etiquetteDemandee);
  if (!demande || demande.milieu !== id) etiquetteDemandee = null;

  const titre = milieu ? milieu.nom + " – Le bestiaire des Pyrénées" : "Le bestiaire des Pyrénées";
  document.title = titre;
  $("#page-title").textContent = titre;

  if (milieu) afficherMilieu(milieu);

  // Les milieux s'ouvrent en haut, mais l'accueil en bas (la prairie) : on monte vers les sommets en scrollant
  window.scrollTo(0, milieu ? 0 : document.documentElement.scrollHeight);

  // Sur l'accueil on met l'altimètre à jour tout de suite (js/altimetre.js)
  if (!milieu) mettreAJourAltimetre();
}

// On attend que la photo soit chargée (1,5 s max) avant de rouvrir le décor
function photoPrete() {
  if (habitat.hidden) return Promise.resolve();
  return Promise.race([
    photo.decode().catch(() => {}),
    new Promise((resolve) => setTimeout(resolve, 1500))
  ]);
}

// Appelée quand l'adresse change : transition puis nouvelle page
async function naviguer() {
  document.querySelectorAll("dialog[open]").forEach((fenetre) => fenetre.close());
  viderRecherche();
  if (navigationEnCours) return; // la boucle plus bas prendra le dernier clic

  navigationEnCours = true;
  try {
    while (pageDemandee() !== pageActuelle) {
      const cible = pageDemandee();
      await jouerTransition(cible, async () => {
        afficherPage(cible);
        await photoPrete();
      });
    }
  } finally {
    navigationEnCours = false;
  }
}

window.addEventListener("hashchange", naviguer);

/* ---------- Fiche d'un animal ---------- */

// Ouvre la fiche d'un animal
function ouvrirFiche(espece) {
  const milieu = trouverMilieu(espece.milieu);
  const media = $("#sheet-media");

  // S'il y a une photo elle remplit le cadre, sinon on met l'image de l'animal
  media.classList.toggle("sheet__media--photo", Boolean(espece.photo));
  if (espece.photo) {
    const photo = creer("img", "sheet__photo");
    photo.src = espece.photo;
    photo.alt = espece.nom + " dans son milieu";
    media.replaceChildren(photo);
    if (espece.credit) media.append(creer("small", "sheet__credit", espece.credit));
  } else {
    media.replaceChildren(visuel(espece));
    if (!espece.image) media.append(creer("small", "", "Photo à ajouter"));
  }

  $("#sheet-name").textContent = espece.nom;
  $("#sheet-latin").textContent = espece.latin;
  $("#sheet-latin").hidden = !espece.latin;
  $("#sheet-habitat").textContent = milieu.nom;
  $("#sheet-altitude").textContent = espece.altitude || "À compléter";
  $("#sheet-text").textContent = espece.texte;

  // Le lien vers le milieu sert à rien si on y est déjà (sauf pour un animal « étiquette seule » dont l'étiquette est pas encore posée)
  const lien = $("#sheet-link");
  lien.href = "#" + milieu.id;
  const dejaVisible = !espece.etiquetteSeule || espece.id === etiquetteDemandee;
  lien.hidden = location.hash === "#" + milieu.id && dejaVisible;

  animalAffiche = espece;
  $("#sheet-actions").hidden = !equipe || apercu; // pas de modification dans l'aperçu

  sheet.showModal();
  sheet.scrollTop = 0;
}

$("#sheet-link").addEventListener("click", () => {
  const animal = animalAffiche;
  sheet.close();
  if (!animal?.etiquetteSeule) return;

  // On garde son étiquette en mémoire : elle sera posée quand le milieu s'affiche
  etiquetteDemandee = animal.id;
  if (pageActuelle === animal.milieu) afficherAnimaux(); // on y est déjà : l'adresse change pas, donc on la pose tout de suite
});

/* ---------- Recherche ---------- */

// Enlève les accents et les majuscules ("Gypaète" et "gypaete" donnent la même chose)
const simplifier = (texte) =>
  texte.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().trim();

// Vrai si le texte tapé est le début d'un mot du nom du milieu ("fo" ou "forêt" pour la forêt, "eau" pour le cours d'eau).
// On regarde aussi l'id ("cours-deau"), ça permet de taper "deau" ou "cours-deau".
function milieuCorrespond(milieu, recherche) {
  if (recherche.length < 2) return false; // une seule lettre ferait trouver trop de milieux
  const mots = simplifier(milieu.nom + " " + milieu.id).replace(/['’-]/g, " ");
  return (" " + mots).includes(" " + recherche);
}

// Les animaux dont le nom (courant ou latin) contient le texte tapé, puis ceux qui vivent dans un milieu qui correspond
function chercher(texte) {
  const recherche = simplifier(texte);
  const parNom = especes.filter((e) => simplifier(e.nom + " " + e.latin).includes(recherche));
  const milieux = MILIEUX.filter((m) => milieuCorrespond(m, recherche)).map((m) => m.id);
  const parMilieu = especes.filter((e) => milieux.includes(e.milieu) && !parNom.includes(e));
  const trouves = [...parNom, ...parMilieu];
  // Sinon on cherche dans la description (c'est là que sont les espèces d'une famille)
  return trouves.length ? trouves : especes.filter((e) => simplifier(e.texte).includes(recherche));
}

// Remplit la liste de la fenêtre « Espèces »
function afficherResultats() {
  const resultats = chercher(searchInput.value);
  const liste = $("#search-results");

  liste.replaceChildren(...resultats.map((espece) => {
    const item = creer("li");
    const bouton = creer("button", "card");
    bouton.type = "button";
    bouton.append(visuel(espece), creer("span", "", espece.nom));
    bouton.addEventListener("click", () => {
      search.close();
      ouvrirFiche(espece);
    });
    item.append(bouton);
    return item;
  }));

  $("#search-empty").hidden = resultats.length > 0;
}

// Ouvre la fenêtre « Espèces »
function ouvrirListe() {
  searchInput.value = "";
  afficherResultats();
  search.showModal();
}

$("#open-search").addEventListener("click", ouvrirListe);

searchInput.addEventListener("input", afficherResultats);

/* ---------- Recherche dans la barre ---------- */

const zoneRecherche = $("#recherche");
const champRecherche = $("#recherche-input");
const listeRecherche = $("#recherche-resultats");

// Vide la barre de recherche et cache les suggestions
function viderRecherche() {
  champRecherche.value = "";
  listeRecherche.hidden = true;
}

// Les suggestions sous la barre de recherche
function afficherSuggestions() {
  listeRecherche.hidden = !simplifier(champRecherche.value);
  if (listeRecherche.hidden) return;

  const lignes = chercher(champRecherche.value).map((espece) => {
    const item = creer("li");
    const bouton = creer("button", "suggestion");
    bouton.type = "button";
    const texte = creer("span", "suggestion__texte");
    texte.append(creer("strong", "", espece.nom), creer("small", "", trouverMilieu(espece.milieu).nom));
    bouton.append(visuel(espece), texte);
    bouton.addEventListener("click", () => {
      viderRecherche();
      document.activeElement.blur(); // referme le clavier sur téléphone
      ouvrirFiche(espece);
    });
    item.append(bouton);
    return item;
  });
  if (!lignes.length) lignes.push(creer("li", "recherche__vide", "Aucun animal ne correspond."));
  listeRecherche.replaceChildren(...lignes);
}

champRecherche.addEventListener("input", afficherSuggestions);
champRecherche.addEventListener("click", afficherSuggestions);

// Au clavier : Entrée ouvre le premier résultat, les flèches parcourent la liste
zoneRecherche.addEventListener("keydown", (event) => {
  if (listeRecherche.hidden) return;
  const boutons = [...listeRecherche.querySelectorAll("button")];
  const rang = boutons.indexOf(document.activeElement);

  if (event.key === "Escape") {
    event.preventDefault();
    listeRecherche.hidden = true;
    champRecherche.focus();
  } else if (event.key === "Enter" && document.activeElement === champRecherche) {
    event.preventDefault();
    boutons[0]?.click();
  } else if (event.key === "ArrowDown" && boutons.length) {
    event.preventDefault();
    boutons[Math.min(rang + 1, boutons.length - 1)].focus();
  } else if (event.key === "ArrowUp" && rang >= 0) {
    event.preventDefault();
    (boutons[rang - 1] ?? champRecherche).focus();
  }
});

// La liste se ferme si on clique ailleurs ou si on sort avec Tab
document.addEventListener("pointerdown", (event) => {
  if (!zoneRecherche.contains(event.target)) listeRecherche.hidden = true;
});
zoneRecherche.addEventListener("focusout", (event) => {
  if (event.relatedTarget && !zoneRecherche.contains(event.relatedTarget)) listeRecherche.hidden = true;
});

/* ---------- Fermeture des fenêtres (bouton × ou clic à côté) ---------- */

[sheet, search].forEach((fenetre) => {
  fenetre.querySelector("[data-close]").addEventListener("click", () => fenetre.close());
  fenetre.addEventListener("click", (event) => {
    const zone = fenetre.getBoundingClientRect();
    const dehors = event.target === fenetre && (
      event.clientX < zone.left || event.clientX > zone.right ||
      event.clientY < zone.top || event.clientY > zone.bottom);
    if (dehors) fenetre.close();
  });
});

// Au chargement : affichage direct sans animation, puis les animaux arrivent de la base
// Sans ça le navigateur se rappelle du scroll après un rechargement et l'accueil démarre pas en bas
history.scrollRestoration = "manual";
afficherPage(pageDemandee());
chargerEspeces();
