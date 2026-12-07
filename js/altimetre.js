// Altimètre de l'accueil
// On a fait en sorte que l'altitude augmente quand on remonte la page vers le haut
//
// Sources :
//  - window.scrollY, window.innerHeight et scrollHeight : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/Window/scrollY
//  - requestAnimationFrame : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/Window/requestAnimationFrame
//  - addEventListener avec { passive: true } : MDN Web Docs
//    https://developer.mozilla.org/fr/docs/Web/API/EventTarget/addEventListener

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
