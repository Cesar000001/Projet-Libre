// Transitions entre les pages : des formes (nuages, feuilles...) qui passent sur l'écran

// Les formes en SVG, une par milieu
const FORMES = {
  nuage: '<circle cx="28" cy="60" r="22"/><circle cx="50" cy="45" r="30"/>' +
         '<circle cx="75" cy="60" r="21"/><rect x="24" y="55" width="56" height="27" rx="13"/>',
  feuille: '<path d="M3 50 C25 8 72 6 97 50 C72 94 25 92 3 50 Z"/>' +
           '<path d="M3 50 H90 M30 50 L48 30 M50 50 L68 32 M30 50 L48 70 M50 50 L68 68" ' +
           'fill="none" stroke="#2f5218" stroke-opacity=".5" stroke-width="2"/>',
  sapin: '<path d="M50 1 L73 34 H62 L83 64 H70 L96 95 H4 L30 64 H17 L38 34 H27 Z"/>',
  vague: '<path d="M0 45 C17 22 33 22 50 45 S83 68 100 45 V72 C83 95 67 95 50 72 S17 49 0 72 Z"/>',
  fleur: '<circle cx="50" cy="22" r="21"/><circle cx="77" cy="42" r="21"/><circle cx="66" cy="73" r="21"/>' +
         '<circle cx="34" cy="73" r="21"/><circle cx="23" cy="42" r="21"/><circle cx="50" cy="50" r="17" fill="#e89a1c"/>'
};

// Un thème par page. Pour changer l'ambiance, c'est ici (forme, couleurs, rotation)
const THEMES = {
  "montagne":   { forme: "nuage",   fond: "#dbe7f2", couleurs: ["#ffffff", "#eef4fa", "#dfe9f4"], rotation: 0 },
  "prairie":    { forme: "feuille", fond: "#4d7a28", couleurs: ["#7aa83a", "#93bf45", "#5c8c2e", "#a9c95a"], rotation: 180 },
  "foret":      { forme: "sapin",   fond: "#14291a", couleurs: ["#23472a", "#2f5a34", "#1b3a22", "#3b6b3b"], rotation: 20 },
  "cours-deau": { forme: "vague",   fond: "#2c6a8a", couleurs: ["#4b93b5", "#76b7d2", "#3a7fa3", "#a9d6e6"], rotation: 8 },
  "vallee":     { forme: "fleur",   fond: "#668f30", couleurs: ["#f6d33c", "#ffffff", "#ffe36b", "#f3efdc"], rotation: 90 },
  "accueil":    { forme: null,      fond: "#283d29" } // simple fondu
};

// Durées en ms
const DUREE_FERMETURE = 550;
const DUREE_OUVERTURE = 650;

// Un nombre au hasard entre min et max
const hasard = (min, max) => min + Math.random() * (max - min);

// Crée le fond et les formes, placées en grille pour couvrir tout l'écran
function construireDecor(calque, theme) {
  const fond = document.createElement("div");
  fond.className = "transition__fond";
  fond.style.background = theme.fond;
  calque.replaceChildren(fond);

  const elements = [];
  if (!theme.forme) return { fond, elements };

  const largeur = window.innerWidth;
  const hauteur = window.innerHeight;
  const cellule = Math.max(largeur, hauteur) / 6;
  const taille = cellule * 1.9;

  for (let ligne = 0; ligne <= Math.ceil(hauteur / cellule); ligne++) {
    for (let colonne = 0; colonne <= Math.ceil(largeur / cellule); colonne++) {
      const x = colonne * cellule + hasard(-0.25, 0.25) * cellule;
      const y = ligne * cellule + hasard(-0.25, 0.25) * cellule;
      const element = document.createElementNS("http://www.w3.org/2000/svg", "svg");
      element.setAttribute("viewBox", "0 0 100 100");
      element.classList.add("transition__element");
      element.innerHTML = FORMES[theme.forme];
      element.style.cssText =
        `left:${x - taille / 2}px; top:${y - taille / 2}px; width:${taille}px; height:${taille}px;` +
        `fill:${theme.couleurs[Math.floor(Math.random() * theme.couleurs.length)]}`;
      calque.append(element);

      // La moitié gauche arrive par la gauche, la moitié droite par la droite
      const sens = x < largeur / 2 ? -1 : 1;
      const angle = hasard(-theme.rotation, theme.rotation);
      elements.push({
        element,
        dehors: `translate(${sens * (largeur / 2 + taille)}px, ${hasard(-80, 80)}px) rotate(${angle + sens * theme.rotation / 2}deg)`,
        dedans: `translate(0px, 0px) rotate(${angle}deg)`,
        delai: hasard(0, 140)
      });
    }
  }
  return { fond, elements };
}

// Attend la fin des animations (avec une sécurité au cas où elles bloquent)
function attendre(animations, duree) {
  return Promise.race([
    Promise.all(animations.map((animation) => animation.finished)),
    new Promise((resolve) => setTimeout(resolve, duree + 600))
  ]);
}

// Le décor se ferme, la page change, puis le décor s'ouvre
async function jouerTransition(page, changerPage) {
  // Si la personne a coupé les animations sur son appareil, on change de page direct
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
    await changerPage();
    return;
  }

  const calque = document.querySelector("#transition");
  calque.hidden = false;
  calque.dataset.theme = page;
  const { fond, elements } = construireDecor(calque, THEMES[page]);

  try {
    // 1. Le décor se ferme
    await attendre([
      fond.animate([{ opacity: 0 }, { opacity: 0, offset: 0.35 }, { opacity: 1 }],
        { duration: DUREE_FERMETURE + 140, fill: "both" }),
      ...elements.map((e) => e.element.animate([{ transform: e.dehors }, { transform: e.dedans }],
        { duration: DUREE_FERMETURE, delay: e.delai, easing: "cubic-bezier(.2,.7,.3,1)", fill: "both" }))
    ], DUREE_FERMETURE + 140);

    // 2. La page change pendant que l'écran est couvert
    await changerPage();

    // 3. Le décor s'ouvre
    await attendre([
      fond.animate([{ opacity: 1 }, { opacity: 0 }],
        { duration: DUREE_OUVERTURE * 0.6, fill: "forwards" }),
      ...elements.map((e) => e.element.animate([{ transform: e.dedans }, { transform: e.dehors }],
        { duration: DUREE_OUVERTURE, delay: e.delai, easing: "cubic-bezier(.6,0,.8,.4)", fill: "forwards" }))
    ], DUREE_OUVERTURE + 140);
  } finally {
    calque.hidden = true;
    calque.replaceChildren();
  }
}
