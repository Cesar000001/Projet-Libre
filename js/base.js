// Tout ce qui parle à Supabase (animaux, images, connexion) est ici

const STOCKAGE = "animaux"; // le bucket Supabase où on range les images

// Crée la connexion à Supabase. Ça donne null si config.js est vide ou si la bibliothèque ne s'est pas chargée
function creerClient() {
  if (!SUPABASE_URL || !SUPABASE_CLE_PUBLIQUE || !window.supabase) return null;
  try {
    return window.supabase.createClient(SUPABASE_URL, SUPABASE_CLE_PUBLIQUE);
  } catch (erreur) {
    console.error("Vérifiez js/config.js :", erreur);
    return null;
  }
}

const base = creerClient();

/* ---------- Les animaux ---------- */

// Transforme une ligne de la table en animal pour le site
function versAnimal(ligne) {
  // "images/..." = fichier du site (animaux de départ), sinon c'est dans le stockage
  const locale = ligne.image.startsWith("images/");
  // Pareil pour la photo de la fiche ("?? ''" car la base n'a pas toujours les colonnes photo et credit)
  const photo = ligne.photo ?? "";
  const photoLocale = photo.startsWith("images/");
  return {
    id: ligne.id,
    nom: ligne.nom,
    latin: ligne.latin,
    milieu: ligne.milieu,
    texte: ligne.description,
    altitude: ligne.altitude,
    icone: ligne.icone,
    position: [ligne.position_x, ligne.position_y],
    zone: ligne.zone ?? "sol",
    taille: ligne.taille ?? TAILLE_PAR_DEFAUT,
    fichier: locale ? "" : ligne.image, // nom du fichier dans le stockage
    image: locale ? ligne.image
      : ligne.image ? base.storage.from(STOCKAGE).getPublicUrl(ligne.image).data.publicUrl : "",
    fichierPhoto: photoLocale ? "" : photo,
    photo: photoLocale ? photo
      : photo ? base.storage.from(STOCKAGE).getPublicUrl(photo).data.publicUrl : "",
    credit: ligne.credit ?? "", // auteur et licence de la photo
    etiquetteSeule: ligne.etiquette_seule ?? false // vrai : il apparaît dans le milieu seulement avec « Voir dans son milieu » ("?? false" car la base n'a pas toujours la colonne)
  };
}

// Récupère tous les animaux
async function lireEspeces() {
  const { data, error } = await base.from("especes").select("*").order("nom")
    .abortSignal(AbortSignal.timeout(8000)); // on n'attend pas indéfiniment
  if (error) throw error;
  return data.map(versAnimal);
}

// Ajoute un animal, ou modifie "ancien" s'il est donné
// "fichier" = l'image détourée, "fichierPhoto" = la photo de la fiche
async function enregistrerEspece(ligne, fichier, ancien, fichierPhoto) {
  let nouveau = "";
  let nouvellePhoto = "";
  if (fichier) {
    nouveau = await envoyerImage(fichier, 800);
    ligne = { ...ligne, image: nouveau };
  }
  if (fichierPhoto) {
    try {
      nouvellePhoto = await envoyerImage(fichierPhoto, 1200);
    } catch (probleme) {
      if (nouveau) await supprimerImage(nouveau); // on ne laisse pas une image envoyée pour rien
      throw probleme;
    }
    ligne = { ...ligne, photo: nouvellePhoto };
  }

  const table = base.from("especes");
  const requete = ancien ? table.update(ligne).eq("id", ancien.id) : table.insert(ligne);
  const { data, error } = await requete.select();

  // Aucune ligne renvoyée : les règles de la base ont refusé
  if (error || !data.length) {
    if (nouveau) await supprimerImage(nouveau);
    if (nouvellePhoto) await supprimerImage(nouvellePhoto);
    throw error || new Error("Enregistrement refusé");
  }

  // Les anciens fichiers servent plus, on les supprime
  if (nouveau && ancien?.fichier) await supprimerImage(ancien.fichier);
  if (nouvellePhoto && ancien?.fichierPhoto) await supprimerImage(ancien.fichierPhoto);
  return versAnimal(data[0]);
}

// Supprime l'animal puis ses images
async function supprimerEspece(animal) {
  const { data, error } = await base.from("especes").delete().eq("id", animal.id).select();
  if (error || !data.length) throw error || new Error("Suppression refusée");
  if (animal.fichier) await supprimerImage(animal.fichier);
  if (animal.fichierPhoto) await supprimerImage(animal.fichierPhoto);
}

/* ---------- Les images ---------- */

// Supprime un fichier du stockage
const supprimerImage = (nom) => base.storage.from(STOCKAGE).remove([nom]);

// Réduit l'image, l'envoie dans le stockage et donne le nom du fichier créé
async function envoyerImage(fichier, taille) {
  const image = await reduireImage(fichier, taille);
  const nom = Date.now() + "-" + Math.random().toString(36).slice(2, 8) + "." + image.type.split("/")[1];
  const envoi = await base.storage.from(STOCKAGE).upload(nom, image, { contentType: image.type });
  if (envoi.error) throw envoi.error;
  return nom;
}

// Réduit l'image avant l'envoi (800 px pour l'animal, 1200 px pour la photo), en gardant la transparence
async function reduireImage(fichier, taille) {
  const image = await createImageBitmap(fichier);
  const echelle = Math.min(1, taille / Math.max(image.width, image.height));
  const dessin = document.createElement("canvas");
  dessin.width = Math.round(image.width * echelle);
  dessin.height = Math.round(image.height * echelle);
  dessin.getContext("2d").drawImage(image, 0, 0, dessin.width, dessin.height);
  return new Promise((resolve, reject) => {
    dessin.toBlob((resultat) => (resultat ? resolve(resultat) : reject(new Error("Image illisible"))),
      "image/webp", 0.85);
  });
}

/* ---------- Les comptes ---------- */

// Dit si la personne connectée fait partie de l'équipe
async function estEditeur() {
  if (!base) return false;
  const { data: { session } } = await base.auth.getSession();
  if (!session) return false;
  const { data, error } = await base.rpc("est_editeur");
  return !error && data === true;
}

// Connexion avec email et mot de passe
async function seConnecter(email, motDePasse) {
  const { error } = await base.auth.signInWithPassword({ email, password: motDePasse });
  if (error) throw error;
}

// Déconnexion
const seDeconnecter = () => base.auth.signOut();
