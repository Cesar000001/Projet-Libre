// Les milieux, la config de l'accueil et quelques animaux de secours.
// Les vrais animaux viennent de la base, on les ajoute depuis le site.

// Les milieux, du plus haut au plus bas
//   focus   : la partie de la photo qu'on garde quand elle est recadrée [horizontal, vertical], de 0 à 1
//   ratio   : largeur / hauteur de la photo (sert à placer les animaux quand elle est recadrée sur téléphone)
//   zones   : où un animal peut être selon où il vit, en rectangles [gauche, haut, droite, bas] en %
//             (si une zone manque, le milieu n'en a pas : pas d'eau dans la forêt par ex.)
//   horizon : hauteur où le sol commence à être loin, plus un animal est bas plus on l'agrandit (0 = pas de changement)
const MILIEUX = [
  { id: "montagne",  nom: "Montagne",    image: "images/montagne.jpg",
    focus: [0.4, 0.45],
    ratio: 1.5,
    alt: "Sommet rocheux à deux pointes entouré de nuages, au-dessus d'un pré de jonquilles",
    horizon: 48,
    zones: {
      air: [[5, 14, 95, 50]],
      sol: [[5, 46, 95, 84]]
    } },
  { id: "foret",     nom: "Forêt",       image: "images/foret.jpg",
    focus: [0.5, 0.5],
    ratio: 1.5,
    alt: "Forêt de pins aux troncs droits, avec des jeunes arbres et de la mousse au sol",
    horizon: 0,
    zones: {
      air: [[5, 14, 95, 62]],
      // un rectangle par gros tronc
      arbres: [[6, 14, 10, 72], [24, 14, 30, 72], [34, 14, 39, 72], [46, 14, 50, 72], [51, 14, 54, 72],
               [60, 14, 66, 72], [83, 14, 88, 72]],
      sol: [[5, 66, 95, 84]]
    } },
  { id: "cours-deau", nom: "Cours d'eau", image: "images/cours-deau.jpg",
    focus: [0.55, 0.6],
    ratio: 1.498,
    alt: "Torrent turquoise bordé de fleurs roses, avec des montagnes au fond",
    horizon: 50,
    zones: {
      air: [[10, 14, 95, 48]],
      sol: [[5, 50, 45, 62], [52, 48, 92, 64], [72, 66, 95, 84], [38, 74, 68, 84]],
      // la rivière descend en diagonale vers le bas à gauche
      eau: [[50, 55, 65, 60], [40, 60, 52, 66], [31, 66, 46, 74], [8, 75, 36, 84]]
    } },
  { id: "vallee",    nom: "Vallée",      image: "images/vallee.jpg",
    focus: [0.5, 0.55],
    ratio: 1.386,
    alt: "Vallée de montagne au soleil couchant, avec un torrent rocheux et des sommets éclairés",
    horizon: 62,
    zones: {
      air: [[25, 14, 90, 56]],
      arbres: [[5, 28, 20, 62]],
      sol: [[5, 68, 50, 84], [56, 62, 95, 72]],
      eau: [[48, 75, 95, 84]]
    } },
  { id: "prairie",   nom: "Prairie",     image: "images/prairie.jpg",
    focus: [0.38, 0.6],
    ratio: 1.5,
    alt: "Prairie verte en pente devant des montagnes aux sommets enneigés, sous un ciel bleu",
    horizon: 62,
    zones: {
      air: [[5, 14, 95, 58]],
      arbres: [[17, 56, 28, 80], [54, 52, 63, 63]],
      sol: [[5, 64, 95, 84]]
    } }
];

// Où vit un animal (ça l'empêche d'être placé n'importe où, pas d'ours dans le ciel)
const ZONES = {
  sol:    "Au sol",
  air:    "En vol",
  arbres: "Dans les arbres",
  eau:    "Dans l'eau"
};

// Taille à l'écran d'un animal en % de la largeur de l'écran, si on ne la précise pas
// Pour les nouveaux on la calcule : 1,2 × racine carrée de la taille réelle en cm
// (la racine carrée évite qu'un papillon soit minuscule à côté d'un ours)
// Repères : papillon 3,5 / marmotte 8,5 / isard 13 / ours 16 / gypaète 20
const TAILLE_PAR_DEFAUT = 8;

// ---------- Écran d'accueil ----------
// Deux versions de l'accueil : "photo" (photo verticale) ou "dessin" (paysage en SVG), on change avec ACCUEIL_ACTIF
//   largeur, hauteur : taille de l'image (donne les proportions)
//   ordre            : les milieux du plus haut au plus bas sur l'image (les étiquettes suivent cet ordre, le menu a le sien : ORDRE_MENU)
//   tel              : sur téléphone l'image est plus large que l'écran (largeur en %) et décalée vers la gauche (decalage en %)
//   reperes          : où est chaque étiquette sur l'image (en %), et de quel côté du point
//                      (fixe: true : sur téléphone l'étiquette reste de ce côté au lieu de passer à gauche)
const ACCUEIL_ACTIF = "photo"; // "photo" ou "dessin"

const ACCUEILS = {
  photo: {
    image: "images/accueil-photo.jpg",
    largeur: 2992, hauteur: 4752,
    // de haut en bas : sommet, ruisseau du glacier, pâturages de la vallée, forêt, prairie
    ordre: ["montagne", "cours-deau", "vallee", "foret", "prairie"],
    alt: "Photo verticale des Pyrénées : un sommet enneigé sous les nuages en haut, une vallée et ses pâturages au milieu, une forêt sombre puis une prairie avec un refuge en bas",
    tel: { largeur: 220, decalage: -66 },
    reperes: {
      montagne:    { dot: [62, 15],   side: "left" },
      "cours-deau": { dot: [67, 36],   side: "left" },
      vallee:      { dot: [68, 57],   side: "left" },
      foret:       { dot: [38, 77],   side: "right", fixe: true }, // au milieu de l'écran quand l'altimètre marque 660 m
      prairie:     { dot: [68, 89.5], side: "left" }
    }
  },
  dessin: {
    image: "images/accueil-scene.svg",
    largeur: 960, hauteur: 1720,
    ordre: ["montagne", "foret", "cours-deau", "vallee", "prairie"],
    alt: "Paysage de montagne dessiné : une prairie fleurie en bas, puis un village, une forêt traversée par un torrent et des sommets enneigés en haut",
    tel: { largeur: 170, decalage: -25 },
    reperes: {
      montagne:    { dot: [61, 14.5],  side: "right" },
      foret:       { dot: [68, 49.5],  side: "right" },
      "cours-deau": { dot: [47.6, 59],  side: "left" },
      vallee:      { dot: [38, 74.5],  side: "left" },
      prairie:     { dot: [66.7, 88.5], side: "right" }
    }
  }
};

const ACCUEIL = ACCUEILS[ACCUEIL_ACTIF];

// L'ordre des onglets du menu du haut, de gauche à droite (après « Bestiaire des Pyrénées »)
const ORDRE_MENU = ["montagne", "cours-deau", "prairie", "foret", "vallee"];


// Animaux de secours : on les affiche seulement si la base répond pas (textes à vérifier)
//   position : place sur la photo du milieu, en % [gauche, haut]
//   zone / taille : voir ZONES et TAILLE_PAR_DEFAUT
//   icone    : l'emoji affiché tant qu'il y a pas d'image
//   image / photo : chemins dans images/animaux/ et images/photos/ (credit = auteur et licence de la photo)
const ESPECES_SECOURS = [
  { id: "isard", nom: "Isard", latin: "Rupicapra pyrenaica", milieu: "montagne",
    position: [24, 62], zone: "sol", taille: 13, icone: "🐐", image: "images/animaux/isard.webp", altitude: "À compléter",
    photo: "images/photos/isard.webp", credit: "Photo : Tamás Cserkész · CC BY 2.0 · Wikimedia Commons",
    texte: "Cousin du chamois, l'isard est à l'aise sur les pentes rocheuses. Il se nourrit d'herbes et d'autres plantes." },
  { id: "gypaete", nom: "Gypaète barbu", latin: "Gypaetus barbatus", milieu: "montagne",
    position: [66, 26], zone: "air", taille: 20, icone: "🦅", image: "images/animaux/gypaete-barbu.webp", altitude: "À compléter",
    photo: "images/photos/gypaete-barbu.webp", credit: "Photo : Juan Carlos Noreña · CC BY-SA 4.0 · Wikimedia Commons",
    texte: "Ce grand vautour se nourrit surtout d'os. Il peut les laisser tomber sur des rochers pour les briser." },

  { id: "marmotte", nom: "Marmotte des Alpes", latin: "Marmota marmota", milieu: "prairie",
    position: [58, 74], zone: "sol", taille: 8.5, icone: "🐿️", image: "images/animaux/marmotte-des-alpes.webp", altitude: "À compléter",
    photo: "images/photos/marmotte-des-alpes.webp", credit: "Photo : Bernie · domaine public · Wikimedia Commons",
    texte: "Ce rongeur vit en famille dans des terriers et hiberne en hiver. Il a été réintroduit dans les Pyrénées." },
  { id: "apollon", nom: "Apollon", latin: "Parnassius apollo", milieu: "prairie",
    position: [42, 70], zone: "sol", taille: 3.5, icone: "🦋", image: "images/animaux/apollon.webp", altitude: "À compléter",
    photo: "images/photos/apollon.webp", credit: "Photo : Francescapalli · CC BY-SA 4.0 · Wikimedia Commons",
    texte: "Grand papillon clair taché de noir, avec des ocelles rouges sur les ailes arrière. Il est protégé en France." },

  { id: "ours", nom: "Ours brun", latin: "Ursus arctos", milieu: "foret",
    position: [34, 76], zone: "sol", taille: 16, icone: "🐻", image: "images/animaux/ours-brun.webp", altitude: "À compléter",
    photo: "images/photos/ours-brun.webp", credit: "Photo : Isiwal · CC BY-SA 4.0 · Wikimedia Commons",
    texte: "Grand omnivore qui mange surtout des végétaux. Sa population pyrénéenne a été renforcée par des réintroductions." },
  { id: "tetras", nom: "Grand tétras", latin: "Tetrao urogallus", milieu: "foret",
    position: [70, 78], zone: "sol", taille: 11, icone: "🐦", image: "images/animaux/grand-tetras.webp", altitude: "À compléter",
    photo: "images/photos/grand-tetras.webp", credit: "Photo : Simon Bailey · CC BY 2.0 · Wikimedia Commons",
    texte: "Gros oiseau forestier. Au printemps, les mâles paradent et chantent pour attirer les femelles." },

  { id: "desman", nom: "Desman des Pyrénées", latin: "Galemys pyrenaicus", milieu: "cours-deau",
    position: [24, 78], zone: "eau", taille: 8, icone: "🐭", image: "images/animaux/desman-des-pyrenees.webp", altitude: "À compléter",
    photo: "images/photos/desman-des-pyrenees.webp", credit: "Photo : David Perez · CC BY 3.0 · Wikimedia Commons",
    texte: "Petit mammifère semi-aquatique au long museau mobile. Il chasse des larves d'insectes dans les eaux claires." },
  { id: "calotriton", nom: "Calotriton des Pyrénées", latin: "Calotriton asper", milieu: "cours-deau",
    position: [46, 63], zone: "eau", taille: 6, icone: "🦎", image: "images/animaux/calotriton-des-pyrenees.webp", altitude: "À compléter",
    photo: "images/photos/calotriton-des-pyrenees.webp", credit: "Photo : DAGOR53 · CC BY-SA 3.0 · Wikimedia Commons",
    texte: "Amphibien à la peau rugueuse qui vit dans les torrents et les lacs frais." },

  { id: "chevreuil", nom: "Chevreuil", latin: "Capreolus capreolus", milieu: "vallee",
    position: [32, 76], zone: "sol", taille: 13, icone: "🦌", image: "images/animaux/chevreuil.webp", altitude: "À compléter",
    photo: "images/photos/chevreuil.webp", credit: "Photo : Kristian Pikner · CC BY-SA 4.0 · Wikimedia Commons",
    texte: "Petit cervidé discret des lisières et des prés. Les bois du mâle repoussent chaque année." },
  { id: "milan", nom: "Milan royal", latin: "Milvus milvus", milieu: "vallee",
    position: [62, 34], zone: "air", taille: 15.5, icone: "🪶", image: "images/animaux/milan-royal.webp", altitude: "À compléter",
    photo: "images/photos/milan-royal.webp", credit: "Photo : Charles J. Sharp · CC BY-SA 4.0 · Wikimedia Commons",
    texte: "Rapace reconnaissable à sa queue rousse profondément échancrée." }
];
