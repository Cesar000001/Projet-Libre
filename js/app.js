// Logique du site. Les milieux viennent de data.js, les animaux de la base (base.js).

const $ = (selector) => document.querySelector(selector);

const menu = $("#menu");
const home = $("#home");
const habitat = $("#habitat");
const panorama = $("#panorama");
const stage = $("#stage");
const scroller = $("#habitat-scroll");
const photo = $("#habitat-photo");
const sheet = $("#sheet");
const search = $("#search");
const searchInput = $("#search-input");

// Avec une base, la liste est remplie par chargerEspeces() ; sinon on prend celle de secours
let especes = base ? [] : ESPECES_SECOURS;
let equipe = false;       // vrai si une personne de l'équipe est connectée (voir edition.js)
let animalAffiche = null; // l'animal de la fiche ouverte

const trouverMilieu = (id) => MILIEUX.find((milieu) => milieu.id === id);

// Petit utilitaire pour créer un élément HTML
function creer(balise, classe, texte) {
  const element = document.createElement(balise);
  if (classe) element.className = classe;
  if (texte) element.textContent = texte;
  return element;
}

// Petites icônes du menu
const ICONES = {
  "montagne": '<path d="M3 19 L9 8 L13 15 L15.5 11 L21 19 Z"/>',
  "prairie": '<path d="M5 20 C6 15 6 12 4 9 M11 20 C11 13 12 9 15 6 M16 20 C16 16 18 14 21 13"/>',
  "foret": '<path d="M12 3 L7 10 H10 L5 17 H19 L14 10 H17 Z M12 17 V21"/>',
  "cours-deau": '<path d="M3 7 q4.5 -4 9 0 t9 0 M3 12.5 q4.5 -4 9 0 t9 0 M3 18 q4.5 -4 9 0 t9 0"/>',
  "vallee": '<path d="M2 7 L10 19 M22 7 L14 19 M2 20 H22"/><circle cx="12" cy="8" r="3"/>'
};

// Image de l'animal si elle existe, sinon son emoji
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

/* ---------- Construction du menu et de l'accueil ---------- */

MILIEUX.forEach((milieu) => {
  const lien = creer("a", "tab");
  lien.href = "#" + milieu.id;
  lien.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true">' + ICONES[milieu.id] + "</svg>";
  lien.append(creer("span", "", milieu.nom));
  menu.append(lien);

  const [x, y] = milieu.dot;
  const repere = creer("a", "marker marker--" + milieu.side);
  repere.href = "#" + milieu.id;
  repere.style.left = x + "%";
  repere.style.top = y + "%";
  repere.append(creer("span", "marker__dot"), creer("span", "marker__label", milieu.nom));
  panorama.append(repere);
});

/* ---------- Affichage d'un milieu ---------- */

function afficherMilieu(milieu) {
  photo.src = milieu.image;
  photo.alt = milieu.alt;
  stage.style.setProperty("--ratio", milieu.largeur / milieu.hauteur);

  afficherAnimaux();
  centrerPhoto(milieu);
}

// Pose sur la photo les animaux du milieu affiché
function afficherAnimaux() {
  // On retire les animaux déjà posés puis on ajoute ceux du milieu
  stage.querySelectorAll(".animal").forEach((animal) => animal.remove());

  especes.filter((e) => e.milieu === pageActuelle).forEach((espece) => {
    const bouton = creer("button", "animal");
    bouton.type = "button";
    bouton.style.left = espece.position[0] + "%";
    bouton.style.top = espece.position[1] + "%";
    bouton.append(visuel(espece), creer("span", "animal__name", espece.nom));
    bouton.addEventListener("click", () => ouvrirFiche(espece));
    stage.append(bouton);
  });
}

async function chargerEspeces() {
  if (!base) return;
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

// Petit message temporaire en haut de l'écran
let delaiAnnonce;
function annoncer(texte) {
  const message = $("#notice");
  message.textContent = texte;
  message.hidden = false;
  clearTimeout(delaiAnnonce);
  delaiAnnonce = setTimeout(() => { message.hidden = true; }, 4000);
}

// La photo remplit l'écran ; si elle dépasse, on se place sur sa partie utile
function centrerPhoto(milieu) {
  requestAnimationFrame(() => {
    scroller.scrollLeft = (scroller.scrollWidth - scroller.clientWidth) * milieu.focus[0];
    scroller.scrollTop = (scroller.scrollHeight - scroller.clientHeight) * milieu.focus[1];

    // Message court, qui s'efface après quelques secondes pour ne rien cacher
    const depasse = scroller.scrollWidth > scroller.clientWidth + 5 ||
                    scroller.scrollHeight > scroller.clientHeight + 5;
    const tactile = matchMedia("(pointer: coarse)").matches;
    const message = $("#habitat-hint");
    message.textContent = tactile
      ? (depasse ? "Glissez et touchez un animal" : "Touchez un animal")
      : "Cliquez sur un animal";
    message.getAnimations().forEach((animation) => animation.cancel());
    message.animate([{ opacity: 1 }, { opacity: 1, offset: 0.85 }, { opacity: 0 }],
      { duration: 5000, fill: "forwards" });
  });
}

/* ---------- Navigation (l'adresse contient #montagne, #foret, etc.) ---------- */

let pageActuelle = null;
let navigationEnCours = false;

// La page demandée dans l'adresse : l'id d'un milieu, sinon "accueil"
function pageDemandee() {
  const milieu = trouverMilieu(location.hash.slice(1));
  return milieu ? milieu.id : "accueil";
}

function afficherPage(id) {
  const milieu = trouverMilieu(id);
  pageActuelle = id;

  home.hidden = Boolean(milieu);
  habitat.hidden = !milieu;

  menu.querySelectorAll("a").forEach((lien) => {
    if (lien.hash === "#" + id) lien.setAttribute("aria-current", "page");
    else lien.removeAttribute("aria-current");
  });

  const titre = milieu ? milieu.nom + " – Le bestiaire des Pyrénées" : "Le bestiaire des Pyrénées";
  document.title = titre;
  $("#page-title").textContent = titre;

  if (milieu) afficherMilieu(milieu);

  // Les milieux s'ouvrent en haut de page, mais l'accueil s'ouvre tout en bas (la prairie) :
  // il suffit de faire défiler vers le haut pour monter jusqu'aux sommets.
  window.scrollTo(0, milieu ? 0 : document.documentElement.scrollHeight);
}

// On attend que la photo soit chargée avant de rouvrir le décor
function photoPrete() {
  if (habitat.hidden) return Promise.resolve();
  return Promise.race([
    photo.decode().catch(() => {}),
    new Promise((resolve) => setTimeout(resolve, 1500))
  ]);
}

async function naviguer() {
  document.querySelectorAll("dialog[open]").forEach((fenetre) => fenetre.close());
  viderRecherche();
  if (navigationEnCours) return; // la boucle ci-dessous prendra le dernier clic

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

window.addEventListener("resize", () => {
  const milieu = trouverMilieu(pageActuelle);
  if (milieu) centrerPhoto(milieu);
});

/* ---------- Fiche d'un animal ---------- */

function ouvrirFiche(espece) {
  const milieu = trouverMilieu(espece.milieu);
  const media = $("#sheet-media");

  media.replaceChildren(visuel(espece));
  if (!espece.image) media.append(creer("small", "", "Photo à ajouter"));

  $("#sheet-name").textContent = espece.nom;
  $("#sheet-latin").textContent = espece.latin;
  $("#sheet-latin").hidden = !espece.latin;
  $("#sheet-habitat").textContent = milieu.nom;
  $("#sheet-altitude").textContent = espece.altitude || "À compléter";
  $("#sheet-text").textContent = espece.texte;

  // Le lien vers le milieu n'est utile que si l'on n'y est pas déjà
  const lien = $("#sheet-link");
  lien.href = "#" + milieu.id;
  lien.hidden = location.hash === "#" + milieu.id;

  animalAffiche = espece;
  $("#sheet-actions").hidden = !equipe;

  sheet.showModal();
  sheet.scrollTop = 0;
}

$("#sheet-link").addEventListener("click", () => sheet.close());

/* ---------- Recherche ---------- */

// "Gypaète" et "gypaete" doivent donner le même résultat
const simplifier = (texte) =>
  texte.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().trim();

// Les animaux dont le nom (courant ou latin) contient le texte tapé
function chercher(texte) {
  const recherche = simplifier(texte);
  return especes.filter((e) => simplifier(e.nom + " " + e.latin).includes(recherche));
}

// La liste de la fenêtre « Espèces »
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

function viderRecherche() {
  champRecherche.value = "";
  listeRecherche.hidden = true;
}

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

// La liste se ferme si on clique ailleurs ou si on la quitte avec Tab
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

// Au chargement : affichage direct, sans animation, puis les animaux arrivent de la base.
// On a désactivé la mémoire de défilement du navigateur : sinon, après un rechargement,
// il remet la page là où elle était et l'accueil ne démarre plus en bas.
history.scrollRestoration = "manual";
afficherPage(pageDemandee());
chargerEspeces();
