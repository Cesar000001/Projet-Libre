// Les milieux, et une liste d'animaux de secours.
// Les animaux affichés viennent de la base de données : on les ajoute depuis le site.

// Les milieux, du plus haut au plus bas (ordre du menu).
// On a changé l'ordre et les positions pour le nouveau dessin d'accueil :
// la prairie fleurie est maintenant tout en bas, juste sous le village (la vallée).
//   dot   : position du point sur le dessin d'accueil, en % [gauche, haut]
//   side  : côté de l'étiquette par rapport au point ("left" ou "right")
//   focus : partie de la photo montrée au départ [horizontal, vertical], de 0 à 1
const MILIEUX = [
  { id: "montagne",  nom: "Montagne",    image: "images/montagne.jpg",  largeur: 1080, hauteur: 809,
    dot: [61, 14.5], side: "right", focus: [0.5, 0.5],
    alt: "Sommet rocheux et pelouses d'altitude sous un ciel bleu" },
  { id: "foret",     nom: "Forêt",       image: "images/foret.jpg",     largeur: 1200, hauteur: 900,
    dot: [68, 49.5], side: "right", focus: [0.5, 0.65],
    alt: "Forêt de grands conifères avec un sol couvert de mousse" },
  { id: "cours-deau", nom: "Cours d'eau", image: "images/cours-deau.jpg", largeur: 1200, hauteur: 800,
    dot: [47.1, 59], side: "left", focus: [0.5, 0.7],
    alt: "Torrent entre les sapins avec des sommets en arrière-plan" },
  { id: "vallee",    nom: "Vallée",      image: "images/vallee.jpg",    largeur: 732,  hauteur: 960,
    dot: [40.5, 77.5], side: "left",  focus: [0.5, 0.45],
    alt: "Vallée verdoyante couverte de fleurs au pied d'une montagne" },
  { id: "prairie",   nom: "Prairie",     image: "images/prairie.jpg",   largeur: 1125, hauteur: 750,
    dot: [66.7, 88.5], side: "right", focus: [0.5, 0.6],
    alt: "Prairie fleurie traversée par un ruisseau au pied de falaises" }
];

// ANIMAUX DE SECOURS : affichés seulement si la base n'est pas configurée ou ne répond pas.
// ESPÈCES PROVISOIRES : textes à vérifier et compléter avec vos sources.
//   position : place sur la photo du milieu, en % [gauche, haut]
//   icone    : emoji affiché tant qu'il n'y a pas d'image
//   image    : chemin d'un PNG détouré, ex. "images/isard.png" (laisser "" sinon)
const ESPECES_SECOURS = [
  { id: "isard", nom: "Isard", latin: "Rupicapra pyrenaica", milieu: "montagne",
    position: [40, 72], icone: "🐐", image: "", altitude: "À compléter",
    texte: "Cousin du chamois, l'isard est à l'aise sur les pentes rocheuses. Il se nourrit d'herbes et d'autres plantes." },
  { id: "gypaete", nom: "Gypaète barbu", latin: "Gypaetus barbatus", milieu: "montagne",
    position: [60, 30], icone: "🦅", image: "", altitude: "À compléter",
    texte: "Ce grand vautour se nourrit surtout d'os. Il peut les laisser tomber sur des rochers pour les briser." },

  { id: "marmotte", nom: "Marmotte des Alpes", latin: "Marmota marmota", milieu: "prairie",
    position: [58, 70], icone: "🐿️", image: "", altitude: "À compléter",
    texte: "Ce rongeur vit en famille dans des terriers et hiberne en hiver. Il a été réintroduit dans les Pyrénées." },
  { id: "apollon", nom: "Apollon", latin: "Parnassius apollo", milieu: "prairie",
    position: [41, 52], icone: "🦋", image: "", altitude: "À compléter",
    texte: "Grand papillon clair taché de noir, avec des ocelles rouges sur les ailes arrière. Il est protégé en France." },

  { id: "ours", nom: "Ours brun", latin: "Ursus arctos", milieu: "foret",
    position: [60, 66], icone: "🐻", image: "", altitude: "À compléter",
    texte: "Grand omnivore qui mange surtout des végétaux. Sa population pyrénéenne a été renforcée par des réintroductions." },
  { id: "tetras", nom: "Grand tétras", latin: "Tetrao urogallus", milieu: "foret",
    position: [40, 74], icone: "🐦", image: "", altitude: "À compléter",
    texte: "Gros oiseau forestier. Au printemps, les mâles paradent et chantent pour attirer les femelles." },

  { id: "desman", nom: "Desman des Pyrénées", latin: "Galemys pyrenaicus", milieu: "cours-deau",
    position: [56, 78], icone: "🐭", image: "", altitude: "À compléter",
    texte: "Petit mammifère semi-aquatique au long museau mobile. Il chasse des larves d'insectes dans les eaux claires." },
  { id: "calotriton", nom: "Calotriton des Pyrénées", latin: "Calotriton asper", milieu: "cours-deau",
    position: [43, 65], icone: "🦎", image: "", altitude: "À compléter",
    texte: "Amphibien à la peau rugueuse qui vit dans les torrents et les lacs frais." },

  { id: "chevreuil", nom: "Chevreuil", latin: "Capreolus capreolus", milieu: "vallee",
    position: [40, 60], icone: "🦌", image: "", altitude: "À compléter",
    texte: "Petit cervidé discret des lisières et des prés. Les bois du mâle repoussent chaque année." },
  { id: "milan", nom: "Milan royal", latin: "Milvus milvus", milieu: "vallee",
    position: [62, 36], icone: "🪶", image: "", altitude: "À compléter",
    texte: "Rapace reconnaissable à sa queue rousse profondément échancrée." }
];
