// Altimètre de l'accueil
// On a fait en sorte que l'altitude augmente quand on remonte la page vers le haut
// Il sert aussi de barre de défilement : on glisse la bulle (ou on clique sur l'échelle) pour monter ou descendre
//
// Sources :
//  - window.scrollY, window.innerHeight et scrollHeight : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/Window/scrollY
//  - requestAnimationFrame : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/Window/requestAnimationFrame
//  - addEventListener avec { passive: true } : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/EventTarget/addEventListener
//  - Pointer Events (souris, doigt et stylet avec le même code) et setPointerCapture : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/Pointer_events
//    https://developer.mozilla.org/fr/docs/Web/API/Element/setPointerCapture

// Altitudes (en mètres)
const ALTITUDE_BAS = 400;
const ALTITUDE_HAUT = 3000;
const PAS_GRADUATION = 500;

const echelleAltimetre = document.getElementById("altimetre-echelle");
const curseurAltimetre = document.getElementById("altimetre-curseur");
const valeurAltimetre = document.getElementById("altimetre-valeur");

// Place d'une altitude sur l'échelle, en % depuis le bas
function positionSurEchelle(altitude) {
  return (altitude - ALTITUDE_BAS) / (ALTITUDE_HAUT - ALTITUDE_BAS) * 100;
}

// On ajoute un chiffre tous les 500 m les petits traits sont faits en css.
function creerGraduations() {
  for (let altitude = PAS_GRADUATION; altitude <= ALTITUDE_HAUT; altitude += PAS_GRADUATION) {
    const graduation = document.createElement("div");
    graduation.className = "altimetre__graduation";
    graduation.textContent = altitude;
    graduation.style.bottom = positionSurEchelle(altitude) + "%";
    echelleAltimetre.append(graduation);
  }
}

// L'altitude du bas de la page jusqu'au haut
function altitudeActuelle() {
  const defilementMax = document.documentElement.scrollHeight - window.innerHeight;
  if (defilementMax <= 0) return ALTITUDE_BAS; // la page est trop courte pour défiler

  // 0 = tout en haut de la page, 1 = tout en bas
  const part = Math.min(1, Math.max(0, window.scrollY / defilementMax));
  return ALTITUDE_BAS + (1 - part) * (ALTITUDE_HAUT - ALTITUDE_BAS);
}

// ça déplace le curseur et ça change le nombre affiché
function mettreAJourAltimetre() {
  const altitude = altitudeActuelle();
  curseurAltimetre.style.bottom = positionSurEchelle(altitude) + "%";
  valeurAltimetre.textContent = Math.round(altitude / 10) * 10 + " m";
}

// ---------- L'altimètre comme barre de défilement ----------
// On appuie sur l'échelle ou sur la bulle, et la page suit le doigt ou la souris
let enGlissement = false;
let ecartBulle = 0; // quand on attrape la bulle à côté de son centre, on garde cet écart pour qu'elle ne saute pas

function defilerVers(positionY) {
  const boite = echelleAltimetre.getBoundingClientRect();
  const defilementMax = document.documentElement.scrollHeight - window.innerHeight;

  // 0 = haut de l'échelle (3000 m = haut de la page), 1 = bas de l'échelle (400 m = bas de la page)
  const part = Math.min(1, Math.max(0, (positionY - ecartBulle - boite.top) / boite.height));
  window.scrollTo(0, part * defilementMax);
  mettreAJourAltimetre(); // la bulle suit tout de suite, sans attendre l'événement de scroll
}

echelleAltimetre.addEventListener("pointerdown", (event) => {
  if (event.button !== 0) return; // clic gauche seulement (le doigt compte comme le bouton 0)
  enGlissement = true;
  ecartBulle = event.target.closest("#altimetre-curseur")
    ? event.clientY - curseurAltimetre.getBoundingClientRect().top
    : 0;
  echelleAltimetre.setPointerCapture(event.pointerId); // on continue de suivre même quand le pointeur sort de l'échelle
  echelleAltimetre.classList.add("altimetre__echelle--prise");
  defilerVers(event.clientY);
  event.preventDefault(); // pas de sélection de texte pendant qu'on glisse
});

echelleAltimetre.addEventListener("pointermove", (event) => {
  if (enGlissement) defilerVers(event.clientY);
});

function arreterGlissement() {
  enGlissement = false;
  echelleAltimetre.classList.remove("altimetre__echelle--prise");
}
echelleAltimetre.addEventListener("pointerup", arreterGlissement);
echelleAltimetre.addEventListener("pointercancel", arreterGlissement);

// Pendant le scroll le navigateur envoie plein d'événements : on attend la prochaine image
// pour mettre à jour une seule fois à la fois
let miseAJourPrevue = false;

window.addEventListener("scroll", () => {
  if (miseAJourPrevue) return;
  miseAJourPrevue = true;
  requestAnimationFrame(() => {
    miseAJourPrevue = false;
    mettreAJourAltimetre();
  });
}, { passive: true });

// ça c'est juste le responsive
window.addEventListener("resize", mettreAJourAltimetre);

creerGraduations();
mettreAJourAltimetre();
