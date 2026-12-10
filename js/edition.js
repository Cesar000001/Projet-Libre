// Ajout, modif et suppression des animaux (réservé à l'équipe)
// Chargé après app.js, on réutilise ses fonctions

const connexion = $("#connexion");
const formulaireConnexion = $("#connexion-form");
const edition = $("#edition");
const formulaire = $("#edition-form");
const champs = formulaire.elements;
const plan = $("#plan");

let animalModifie = null; // null = on ajoute un nouvel animal
let place = [50, 60];     // place sur la photo, en % [gauche, haut]
let imageApercu = "";     // l'image montrée sur le plan (celle qu'on vient de choisir, sinon celle de l'animal)

// Les milieux dans la liste déroulante du formulaire
ACCUEIL.ordre.map(trouverMilieu).forEach((milieu) => champs.milieu.add(new Option(milieu.nom, milieu.id)));

// Montre les boutons de gestion seulement si on est connecté et dans l'équipe
async function verifierDroits() {
  equipe = await estEditeur().catch(() => false);
  // C'est juste pour l'affichage, la vraie protection est dans les règles de sql/schema.sql
  $("#add-animal").hidden = !equipe;
  $("#logout").hidden = !equipe;
  $("#espace-equipe").hidden = equipe;
}

/* ---------- Connexion ---------- */

// Ouvre la fenêtre de connexion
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

// Envoi du formulaire de connexion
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
      ouvrirListe(); // le bouton « Ajouter un animal » y est visible maintenant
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

// Déconnexion
$("#logout").addEventListener("click", async () => {
  await seDeconnecter();
  await verifierDroits();
  search.close();
  annoncer("Déconnecté");
});

/* ---------- Formulaire d'un animal ---------- */

// Ouvre le formulaire, vide pour un ajout ou rempli si on modifie un animal
function ouvrirFormulaire(animal = null) {
  animalModifie = animal;
  formulaire.reset();
  $("#edition-title").textContent = animal ? "Modifier un animal" : "Ajouter un animal";
  $("#image-aide").textContent = animal?.image
    ? "Laissez vide pour garder l'image actuelle."
    : "Facultative. Un PNG détouré rend mieux sur la photo.";
  $("#photo-aide").textContent = animal?.photo
    ? "Laissez vide pour garder la photo actuelle."
    : "Facultative. Une photo de l'animal dans la nature : elle remplit sa fiche. Notez son auteur et sa licence.";
  $("#edition-erreur").textContent = "";

  champs.nom.value = animal?.nom ?? "";
  champs.latin.value = animal?.latin ?? "";
  champs.altitude.value = animal?.altitude ?? "";
  champs.credit.value = animal?.credit ?? "";
  champs.description.value = animal?.texte ?? "";
  // Par défaut le milieu qu'on regarde
  champs.milieu.value = animal?.milieu ?? trouverMilieu(pageActuelle)?.id ?? MILIEUX[0].id;
  remplirZones(animal?.zone ?? "sol");
  champs.taille.value = animal?.taille ?? TAILLE_PAR_DEFAUT;
  imageApercu = animal?.image ?? "";
  place = animal ? [...animal.position] : [50, 60];

  afficherPlan();
  edition.showModal();
  edition.scrollTop = 0;
}

// Les zones proposées dépendent du milieu (pas d'eau dans la forêt par exemple)
function remplirZones(souhaitee) {
  const milieu = trouverMilieu(champs.milieu.value);
  champs.zone.replaceChildren();
  Object.keys(ZONES)
    .filter((zone) => milieu.zones[zone])
    .forEach((zone) => champs.zone.add(new Option(ZONES[zone], zone)));
  champs.zone.value = milieu.zones[souhaitee] ? souhaitee : "sol";
}

// Dessine le plan : la photo du milieu, les zones vertes, les autres animaux et le point
function afficherPlan() {
  const milieu = trouverMilieu(champs.milieu.value);
  $("#plan-photo").style.objectPosition = milieu.focus[0] * 100 + "% " + milieu.focus[1] * 100 + "%";
  $("#plan-photo").src = milieu.image;

  plan.querySelectorAll(".plan__zone").forEach((zone) => zone.remove());
  milieu.zones[champs.zone.value].forEach(([gauche, haut, droite, bas]) => {
    const rectangle = creer("span", "plan__zone");
    rectangle.style.left = gauche + "%";
    rectangle.style.top = haut + "%";
    rectangle.style.width = droite - gauche + "%";
    rectangle.style.height = bas - haut + "%";
    plan.prepend(rectangle);
  });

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

  placer(...place, false);   // pas de message à l'ouverture ni quand on change de zone
}

// Place le point, mais toujours dans une zone où l'animal peut vivre
function placer(x, y, signaler = true) {
  const milieu = trouverMilieu(champs.milieu.value);
  const [px, py] = ramenerDansZone(milieu, champs.zone.value, x, y);
  const ramene = Math.abs(px - x) > 0.5 || Math.abs(py - y) > 0.5;
  place = [Math.round(px), Math.round(py)];
  $("#plan-message").textContent = ramene && signaler
    ? "Cet animal ne peut pas se trouver là : le point a été ramené dans la zone verte."
    : "";
  afficherTaille();
}

// Met à jour le point et l'animal à la taille choisie (plus grand quand il est plus bas)
function afficherTaille() {
  const milieu = trouverMilieu(champs.milieu.value);
  const taille = Number(champs.taille.value);
  $("#taille-valeur").textContent = taille.toLocaleString("fr-FR") + " % de la largeur de l'écran";

  $("#plan-point").style.left = place[0] + "%";
  $("#plan-point").style.top = place[1] + "%";

  const apercu = $("#plan-animal");
  apercu.hidden = !imageApercu;
  if (imageApercu && apercu.getAttribute("src") !== imageApercu) apercu.src = imageApercu;
  apercu.style.left = place[0] + "%";
  apercu.style.top = place[1] + "%";
  apercu.style.setProperty("--taille", (taille * profondeur(milieu, champs.zone.value, place[1])).toFixed(1));
}

// Quand on change le milieu, la zone ou la taille, on remet le plan à jour
champs.milieu.addEventListener("change", () => {
  remplirZones(champs.zone.value);
  afficherPlan();
});
champs.zone.addEventListener("change", afficherPlan);
champs.taille.addEventListener("input", afficherTaille);

// L'image choisie apparaît direct sur le plan
champs.image.addEventListener("change", () => {
  const fichier = champs.image.files[0];
  if (imageApercu.startsWith("blob:")) URL.revokeObjectURL(imageApercu);
  imageApercu = fichier ? URL.createObjectURL(fichier) : animalModifie?.image ?? "";
  afficherTaille();
});

// On clique ou on glisse pour placer le point
let deplacement = false;
function deplacer(event) {
  const zone = plan.getBoundingClientRect();
  placer((event.clientX - zone.left) / zone.width * 100,
         (event.clientY - zone.top) / zone.height * 100);
}

plan.addEventListener("pointerdown", (event) => {
  event.preventDefault();                // sans ça la fenêtre défile toute seule
  plan.focus({ preventScroll: true });   // et le plan bouge sous la souris pendant qu'on glisse
  deplacement = true;
  plan.setPointerCapture(event.pointerId);
  deplacer(event);
});
plan.addEventListener("pointermove", (event) => { if (deplacement) deplacer(event); });
plan.addEventListener("pointerup", () => { deplacement = false; });
plan.addEventListener("pointercancel", () => { deplacement = false; });

// Au clavier, les flèches déplacent le point
plan.addEventListener("keydown", (event) => {
  const pas = { ArrowLeft: [-2, 0], ArrowRight: [2, 0], ArrowUp: [0, -2], ArrowDown: [0, 2] }[event.key];
  if (!pas) return;
  event.preventDefault();
  placer(place[0] + pas[0], place[1] + pas[1]);
});

// Envoi du formulaire : on enregistre puis on recharge les animaux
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
    position_y: place[1],
    zone: champs.zone.value,
    taille: Number(champs.taille.value)
  };

  // On envoie le crédit seulement s'il y en a un (la base n'a pas toujours la colonne)
  if (champs.credit.value.trim() || animalModifie?.credit) ligne.credit = champs.credit.value.trim();

  if (!ligne.nom || !ligne.description) {
    erreur.textContent = "Le nom et la description sont obligatoires.";
    return;
  }

  erreur.textContent = "";
  bouton.disabled = true;
  bouton.textContent = "Enregistrement…";
  try {
    const animal = await enregistrerEspece(ligne, champs.image.files[0], animalModifie, champs.photo.files[0]);
    // Un nouvel animal « étiquette seule » s'affiche tout de suite dans son milieu, pour voir qu'il a bien été ajouté
    if (!animalModifie && animal.etiquetteSeule) etiquetteDemandee = animal.id;
    await chargerEspeces();
    edition.close();
    annoncer(animal.nom + (animalModifie ? " : modifications enregistrées" : " : ajouté"));
    if (pageActuelle !== animal.milieu) location.hash = animal.milieu;
  } catch (probleme) {
    console.error(probleme);
    erreur.textContent = "L'enregistrement a échoué. Vérifiez la connexion, l'image et la photo (PNG, JPEG ou WebP).";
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

// Ces fenêtres se ferment pas en cliquant à côté, sinon on perdrait ce qu'on a écrit
[connexion, edition].forEach((fenetre) => {
  fenetre.querySelector("[data-close]").addEventListener("click", () => fenetre.close());
});

verifierDroits();
