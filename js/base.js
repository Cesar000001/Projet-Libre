// Tout ce qui parle à la base de données Supabase est dans ce fichier.

const STOCKAGE = "animaux"; // l'espace de stockage des images

// Vaut null si config.js n'est pas rempli ou si la bibliothèque n'a pas pu se charger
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

// Transforme une ligne de la table en animal utilisable par le site
function versAnimal(ligne) {
  return {
    id: ligne.id,
    nom: ligne.nom,
    latin: ligne.latin,
    milieu: ligne.milieu,
    texte: ligne.description,
    altitude: ligne.altitude,
    icone: ligne.icone,
    position: [ligne.position_x, ligne.position_y],
    fichier: ligne.image, // nom du fichier dans le stockage
    image: ligne.image ? base.storage.from(STOCKAGE).getPublicUrl(ligne.image).data.publicUrl : ""
  };
}

async function lireEspeces() {
  const { data, error } = await base.from("especes").select("*").order("nom")
    .abortSignal(AbortSignal.timeout(8000)); // on n'attend pas indéfiniment
  if (error) throw error;
  return data.map(versAnimal);
}

// Ajoute un animal, ou modifie "ancien" s'il est donné
async function enregistrerEspece(ligne, fichier, ancien) {
  let nouveau = "";
  if (fichier) {
    const image = await reduireImage(fichier);
    nouveau = Date.now() + "-" + Math.random().toString(36).slice(2, 8) + "." + image.type.split("/")[1];
    const envoi = await base.storage.from(STOCKAGE).upload(nouveau, image, { contentType: image.type });
    if (envoi.error) throw envoi.error;
    ligne = { ...ligne, image: nouveau };
  }

  const table = base.from("especes");
  const requete = ancien ? table.update(ligne).eq("id", ancien.id) : table.insert(ligne);
  const { data, error } = await requete.select();

  // Aucune ligne renvoyée : les règles de la base ont refusé
  if (error || !data.length) {
    if (nouveau) await supprimerImage(nouveau);
    throw error || new Error("Enregistrement refusé");
  }

  if (nouveau && ancien?.fichier) await supprimerImage(ancien.fichier);
  return versAnimal(data[0]);
}

async function supprimerEspece(animal) {
  const { data, error } = await base.from("especes").delete().eq("id", animal.id).select();
  if (error || !data.length) throw error || new Error("Suppression refusée");
  if (animal.fichier) await supprimerImage(animal.fichier);
}

/* ---------- Les images ---------- */

const supprimerImage = (nom) => base.storage.from(STOCKAGE).remove([nom]);

// Réduit l'image à 800 px au plus avant l'envoi, en gardant la transparence
async function reduireImage(fichier) {
  const image = await createImageBitmap(fichier);
  const echelle = Math.min(1, 800 / Math.max(image.width, image.height));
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

// La personne connectée fait-elle partie de l'équipe ?
async function estEditeur() {
  if (!base) return false;
  const { data: { session } } = await base.auth.getSession();
  if (!session) return false;
  const { data, error } = await base.rpc("est_editeur");
  return !error && data === true;
}

async function seConnecter(email, motDePasse) {
  const { error } = await base.auth.signInWithPassword({ email, password: motDePasse });
  if (error) throw error;
}

const seDeconnecter = () => base.auth.signOut();
