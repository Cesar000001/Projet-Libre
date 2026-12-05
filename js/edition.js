// Ajout, modification et suppression des animaux (réservé à l'équipe).
// Ce fichier est chargé après app.js, dont il réutilise les fonctions.

const connexion = $("#connexion");
const formulaireConnexion = $("#connexion-form");
const edition = $("#edition");
const formulaire = $("#edition-form");
const champs = formulaire.elements;
const plan = $("#plan");

let animalModifie = null; // null : on ajoute un nouvel animal
let place = [50, 60];     // place sur la photo, en % [gauche, haut]

MILIEUX.forEach((milieu) => champs.milieu.add(new Option(milieu.nom, milieu.id)));

async function verifierDroits() {
  equipe = await estEditeur().catch(() => false);
  // Les boutons de gestion n'apparaissent que pour l'équipe connectée.
  // La vraie protection est dans la base : voir les règles de sql/schema.sql.
  $("#add-animal").hidden = !equipe;
  $("#logout").hidden = !equipe;
  $("#espace-equipe").hidden = equipe;
}

/* ---------- Connexion ---------- */

$("#espace-equipe").addEventListener("click", () => {
  search.close();
  if (!base) {
    annoncer("Base de données non disponible : voir js/config.js");
    return;
  }
  formulaireConnexion.reset();
  $("#connexion-erreur").textContent = "";
  connexion.showModal();
});

$("#add-animal").addEventListener("click", () => {
  search.close();
  ouvrirFormulaire();
});

formulaireConnexion.addEventListener("submit", async (event) => {
  event.preventDefault();
  const bouton = formulaireConnexion.querySelector("[type=submit]");
  const erreur = $("#connexion-erreur");
  const saisie = formulaireConnexion.elements;
  erreur.textContent = "";
  bouton.disabled = true;
  try {
    await seConnecter(saisie.email.value.trim(), saisie.motdepasse.value);
    await verifierDroits();
    if (equipe) {
      connexion.close();
      ouvrirListe(); // le bouton « Ajouter un animal » y est maintenant visible
    } else {
      await seDeconnecter();
      erreur.textContent = "Ce compte n'a pas les droits de l'équipe.";
    }
  } catch (probleme) {
    console.error(probleme);
    erreur.textContent = "Connexion impossible. Vérifiez l'adresse et le mot de passe.";
  } finally {
    bouton.disabled = false;
  }
});

$("#logout").addEventListener("click", async () => {
  await seDeconnecter();
  await verifierDroits();
  search.close();
  annoncer("Déconnecté");
});

/* ---------- Formulaire d'un animal ---------- */

function ouvrirFormulaire(animal = null) {
  animalModifie = animal;
  formulaire.reset();
  $("#edition-title").textContent = animal ? "Modifier un animal" : "Ajouter un animal";
  $("#image-aide").textContent = animal?.image
    ? "Laissez vide pour garder l'image actuelle."
    : "Facultative. Un PNG détouré rend mieux sur la photo.";
  $("#edition-erreur").textContent = "";

  champs.nom.value = animal?.nom ?? "";
  champs.latin.value = animal?.latin ?? "";
  champs.altitude.value = animal?.altitude ?? "";
  champs.description.value = animal?.texte ?? "";
  // Par défaut : le milieu que l'on est en train de regarder
  champs.milieu.value = animal?.milieu ?? trouverMilieu(pageActuelle)?.id ?? MILIEUX[0].id;
  place = animal ? [...animal.position] : [50, 60];

  afficherPlan();
  edition.showModal();
  edition.scrollTop = 0;
}

// La photo du milieu choisi, les animaux déjà là et le point à placer
function afficherPlan() {
  const milieu = trouverMilieu(champs.milieu.value);
  plan.style.setProperty("--ratio", milieu.largeur / milieu.hauteur);
  $("#plan-photo").src = milieu.image;

  plan.querySelectorAll(".plan__autre").forEach((autre) => autre.remove());
  especes
    .filter((e) => e.milieu === milieu.id && e.id !== animalModifie?.id)
    .forEach((e) => {
      const autre = creer("span", "plan__autre", e.icone);
      autre.style.left = e.position[0] + "%";
      autre.style.top = e.position[1] + "%";
      autre.title = e.nom;
      plan.append(autre);
    });

  placer(...place);
}

// Les limites évitent qu'un animal sorte de l'écran ou passe sous la barre
function placer(x, y) {
  const borner = (valeur, min, max) => Math.round(Math.min(max, Math.max(min, valeur)));
  place = [borner(x, 5, 95), borner(y, 12, 88)];
  const point = $("#plan-point");
  point.style.left = place[0] + "%";
  point.style.top = place[1] + "%";
}

champs.milieu.addEventListener("change", afficherPlan);

plan.addEventListener("click", (event) => {
  const zone = plan.getBoundingClientRect();
  placer((event.clientX - zone.left) / zone.width * 100,
         (event.clientY - zone.top) / zone.height * 100);
});

// Au clavier : les flèches déplacent le point
plan.addEventListener("keydown", (event) => {
  const pas = { ArrowLeft: [-2, 0], ArrowRight: [2, 0], ArrowUp: [0, -2], ArrowDown: [0, 2] }[event.key];
  if (!pas) return;
  event.preventDefault();
  placer(place[0] + pas[0], place[1] + pas[1]);
});

formulaire.addEventListener("submit", async (event) => {
  event.preventDefault();
  const erreur = $("#edition-erreur");
  const bouton = formulaire.querySelector("[type=submit]");
  const ligne = {
    nom: champs.nom.value.trim(),
    latin: champs.latin.value.trim(),
    milieu: champs.milieu.value,
    altitude: champs.altitude.value.trim(),
    description: champs.description.value.trim(),
    position_x: place[0],
    position_y: place[1]
  };

  if (!ligne.nom || !ligne.description) {
    erreur.textContent = "Le nom et la description sont obligatoires.";
    return;
  }

  erreur.textContent = "";
  bouton.disabled = true;
  bouton.textContent = "Enregistrement…";
  try {
    const animal = await enregistrerEspece(ligne, champs.image.files[0], animalModifie);
    await chargerEspeces();
    edition.close();
    annoncer(animal.nom + (animalModifie ? " : modifications enregistrées" : " : ajouté"));
    if (pageActuelle !== animal.milieu) location.hash = animal.milieu;
  } catch (probleme) {
    console.error(probleme);
    erreur.textContent = "L'enregistrement a échoué. Vérifiez la connexion et l'image (PNG, JPEG ou WebP).";
  } finally {
    bouton.disabled = false;
    bouton.textContent = "Enregistrer";
  }
});

/* ---------- Boutons de la fiche ---------- */

$("#sheet-edit").addEventListener("click", () => {
  sheet.close();
  ouvrirFormulaire(animalAffiche);
});

$("#sheet-delete").addEventListener("click", async () => {
  const animal = animalAffiche;
  if (!confirm("Supprimer « " + animal.nom + " » ? Cette action est définitive.")) return;
  sheet.close();
  try {
    await supprimerEspece(animal);
    await chargerEspeces();
    annoncer(animal.nom + " : supprimé");
  } catch (probleme) {
    console.error(probleme);
    annoncer("La suppression a échoué");
  }
});

/* ---------- Fermeture et démarrage ---------- */

// Pas de fermeture en cliquant à côté ici : on perdrait la saisie
[connexion, edition].forEach((fenetre) => {
  fenetre.querySelector("[data-close]").addEventListener("click", () => fenetre.close());
});

verifierDroits();
