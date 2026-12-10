--    zone   : "sol", "air", "arbres" ou "eau" (voir ZONES dans js/data.js)
--    taille : taille à l'écran en % de la largeur (voir TAILLE_PAR_DEFAUT dans js/data.js)
alter table public.especes add column if not exists zone text not null default 'sol';
alter table public.especes add column if not exists taille real not null default 8;

--    etiquette_seule : vrai = l'animal (image détourée et nom) apparaît dans son milieu seulement quand on clique sur « Voir dans son milieu » dans sa fiche
alter table public.especes add column if not exists etiquette_seule boolean not null default false;
--    Les nouveaux animaux sont en « étiquette seule » par défaut (ceux qui sont déjà dans la table gardent leur valeur)
alter table public.especes alter column etiquette_seule set default true;

alter table public.especes drop constraint if exists especes_zone_check;
alter table public.especes add constraint especes_zone_check check (zone in ('sol', 'air', 'arbres', 'eau'));

alter table public.especes drop constraint if exists especes_taille_check;
alter table public.especes add constraint especes_taille_check check (taille between 1 and 40);

alter table public.especes drop constraint if exists especes_image_simple;
alter table public.especes add constraint especes_image_simple check (
  image = ''
  or image ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,99}$'
  or image ~ '^images/animaux/[A-Za-z0-9][A-Za-z0-9._-]{0,80}$'
);

-- La fiche montre une photo de l'animal dans la nature (colonne photo) avec son crédit (auteur et licence)
alter table public.especes add column if not exists photo text not null default '';
alter table public.especes add column if not exists credit text not null default '';

alter table public.especes drop constraint if exists especes_photo_simple;
alter table public.especes add constraint especes_photo_simple check (
  photo = ''
  or photo ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,99}$'
  or photo ~ '^images/photos/[A-Za-z0-9][A-Za-z0-9._-]{0,80}$'
);

alter table public.especes drop constraint if exists especes_credit_check;
alter table public.especes add constraint especes_credit_check check (char_length(credit) <= 200);

--    etiquette_seule à true : l'animal apparaît dans son milieu seulement quand on clique sur « Voir dans son milieu » dans sa fiche
insert into public.especes (nom, latin, milieu, altitude, icone, etiquette_seule, description)
select 'Cincle plongeur', 'Cinclus cinclus', 'cours-deau', '300 à 2 000 m', '🐦', true,
  'Petit oiseau rond et sombre, surnommé « merle d''eau », qui vit au bord des torrents rapides et des lacs d''altitude. Il plonge et nage en s''aidant de ses ailes, et peut même marcher sur le fond, parfois à contre-courant. Il reste sous l''eau de 3 à 10 secondes, à moins d''un mètre de profondeur, pour attraper des larves et des insectes aquatiques. Protégé en France, il n''est pas menacé, mais il dépend de la qualité de l''eau et disparaît des cours d''eau pollués.'
where not exists (select 1 from public.especes where nom = 'Cincle plongeur');

--    Pour qu'un animal soit toujours affiché dans son milieu :  update public.especes set etiquette_seule = false where nom = 'Sanglier';
insert into public.especes (nom, latin, milieu, altitude, icone, description, position_x, position_y, zone, taille, etiquette_seule)
select v.* from (values
  ('Autres chauves-souris', 'Chiroptera', 'montagne', '', '🦇', 'Cinq autres chauves-souris présentes dans les Pyrénées, qui chassent la nuit : la barbastelle (oreilles courtes et pelage sombre), le minioptère (voyageur, en grandes colonies), le molosse (au vol rapide, qui niche dans les falaises), la sérotine (assez grande, près des villages) et le vespère de Savi (qui niche dans les rochers). Déclinaisons : Barbastelle d''Europe (Barbastella barbastellus) ; Minioptère de Schreibers (Miniopterus schreibersii) ; Molosse de Cestoni (Tadarida teniotis) ; Sérotine commune (Eptesicus serotinus) ; Vespère de Savi (Hypsugo savii).', 22, 32, 'air', 6, true),
  ('Bouquetin ibérique', 'Capra pyrenaica victoriae', 'montagne', '', '🐐', 'Chèvre sauvage des parois rocheuses. Le mâle peut peser 90 kg et porte des cornes en lyre ; les animaux vivent en groupes. Statut : Protégé ; réintroduit depuis 2014 (163 animaux venus de la Sierra de Guadarrama) ; environ 500 en 2024 ; enjeu principal (OBIOS 2016).', 52, 83, 'sol', 14, true),
  ('Mouflon méditerranéen', 'Ovis gmelinii', 'montagne', '', '🐏', 'Mouton sauvage dont le mâle porte de grandes cornes enroulées. Il a été introduit dans certaines montagnes. Statut : Introduit.', 72, 83, 'sol', 13.5, true),
  ('Accenteurs', 'Prunella', 'montagne', '', '🐦', 'Petits oiseaux discrets au plumage gris et brun. L''accenteur alpin vit tout en haut, au-dessus de la forêt ; l''accenteur mouchet se glisse dans les buissons plus bas. Déclinaisons : Accenteur alpin (Prunella collaris) ; Accenteur mouchet (Prunella modularis).', 42, 47, 'sol', 4.5, true),
  ('Chocards et craves', 'Pyrrhocorax', 'montagne', '', '🐦', 'Oiseaux noirs de la haute montagne, très sociables, qui volent en bandes autour des falaises. Le chocard a le bec jaune, le crave le bec rouge. Déclinaisons : Chocard à bec jaune (Pyrrhocorax graculus, niche entre 1 700 et 2 500 m) : Oiseau tout noir à reflets verts et bleus, au bec jaune vif et aux pattes rouges ; Crave à bec rouge (Pyrrhocorax pyrrhocorax, niche entre 500 et 2 200 m) : Petit corvidé noir aux reflets verts et mauves, au bec et aux pattes rouges.', 27, 18, 'air', 9.5, true),
  ('Hiboux et ducs', 'Bubo, Asio, Otus', 'montagne', '', '🦉', 'Rapaces nocturnes à aigrettes (les « oreilles »). Le grand-duc est le plus grand hibou d''Europe ; le petit-duc scops est minuscule et chante la nuit en été. Déclinaisons : Grand-duc d''Europe (Bubo bubo) ; Hibou moyen-duc (Asio otus) ; Petit-duc scops (Otus scops).', 92, 83, 'sol', 9, true),
  ('Martinets', 'Apus, Tachymarptis', 'montagne', '', '🐦', 'Oiseaux au vol extraordinaire, qui passent presque toute leur vie en l''air. Le martinet à ventre blanc, plus grand, niche dans les falaises. Déclinaisons : Martinet noir (Apus apus) ; Martinet à ventre blanc (Tachymarptis melba).', 8, 32, 'air', 7.5, true),
  ('Monticole de roche', 'Monticola saxatilis', 'montagne', '', '🐦', 'Oiseau de montagne dont le mâle a la tête bleu-gris et le ventre roux. Il vit sur les pentes rocailleuses ensoleillées.', 75, 68, 'sol', 5, true),
  ('Niverolle alpine', 'Montifringilla nivalis', 'montagne', '', '🐦', 'Oiseau de haute montagne au plumage gris et blanc, qui vit sur les rochers et près des refuges.', 90, 68, 'sol', 5, true),
  ('Pipits', 'Anthus', 'montagne', '', '🐦', 'Petits oiseaux au plumage strié, qui marchent au sol dans les pelouses. Le pipit spioncelle vit en altitude, celui des arbres en lisière de forêt. Déclinaisons : Pipit des arbres (Anthus trivialis) ; Pipit spioncelle (Anthus spinoletta).', 41, 80, 'sol', 4.5, true),
  ('Tichodrome échelette', 'Tichodroma muraria', 'montagne', 'souvent sous 1 000 m en hiver', '🐦', 'Oiseau gris cendré aux ailes noir-gris marquées de rouge carmin. Il grimpe sur les falaises et les murs de barrage à la recherche d''insectes ; on l''appelle « papillon des murailles ». Statut : Rare dans la région.', 92, 47, 'sol', 5, true),
  ('Traquet motteux', 'Oenanthe oenanthe', 'montagne', '', '🐦', 'Oiseau migrateur des pelouses rocailleuses, reconnaissable à son croupion blanc.', 8, 47, 'sol', 4.5, true),
  ('Vautours', 'Gyps fulvus, Neophron percnopterus', 'montagne', '', '🦅', 'Grands rapaces charognards qui planent longtemps sans battre des ailes grâce aux courants d''air chaud. Ils nettoient la montagne en mangeant les animaux morts et nichent dans les falaises. Déclinaisons : Vautour fauve (Gyps fulvus) : Grand rapace nécrophage au plumage fauve et à la collerette blanchâtre ; Vautour percnoptère (Neophron percnopterus) : Le plus petit vautour d''Europe, aux ailes bordées de noir et blanc et à la queue blanche en losange.', 8, 18, 'air', 19, true),
  ('Lézards des Pyrénées', 'Iberolacerta', 'montagne', '1 500 à 3 300 m selon les espèces', '🦎', 'Trois espèces de lézards de haute montagne qu''on ne trouve que dans les Pyrénées. Ils vivent sur les rochers et les éboulis, au soleil, et se ressemblent beaucoup. Déclinaisons : Lézard de Bonnal (Iberolacerta bonnali, 1 500 à 3 300 m) : Lézard rupicole de l''étage alpin : pelouses, éboulis, crêtes fissurées ; Lézard d''Aurelio (Iberolacerta aurelioi, 1 900 à 3 100 m) : Lézard rupicole des milieux rocheux alpins ; Lézard du Val d''Aran (Iberolacerta aranica, 1 600 à 2 880 m) : Le plus grand des trois lézards des Pyrénées.', 60, 68, 'sol', 5.5, true),
  ('Criquets et sauterelles', 'Orthoptera', 'montagne', '400 à 2 800 m selon les espèces', '🦗', 'Insectes sauteurs qui chantent en frottant leurs pattes ou leurs ailes. Les criquets vivent dans l''herbe, les sauterelles dans les buissons, et certaines dans les grottes. Déclinaisons : Dolichopode languedocien (Dolichopoda linderii, 400 à 1 500 m) ; Œdipode ibérique (Oedipoda coerulea, 1 500 à 2 000 m) ; Sténobothre catalan (Omocestus antigai, 1 500 à 2 500 m) ; Œdipode caussenarde (Celes variabilis, 1 300 à 1 500 m) ; Miramelle pyrénéenne (Cophopodisma pyrenaea, 1 800 à 2 800 m) ; Gomphocère pyrénéen (Gomphoceridius brevipennis, 2 000 à 2 800 m) ; Criquet du Val-d''Eyne (Pseudochorthippus parallelus erythropus, 500 à 2 300 m) ; Criquet des marais (Chorthippus jucundus, 400 à 1 500 m) ; Éphippigère catalane (Sorapagus catalaunicus, 1 300 à 1 600 m).', 8, 59, 'sol', 2.5, true),
  ('Moirés', 'Erebia', 'montagne', '800 à 3 100 m selon les espèces', '🦋', 'Papillons bruns à ocelles, de la montagne, qui volent sur les pelouses et les rocailles. Beaucoup n''existent que dans les Pyrénées. Déclinaisons : Moiré andorran (Erebia sthennyo, 1 700 à 2 500 m) ; Moiré cantabrique (Erebia lefebvrei, 1 600 à 3 000 m) ; Moiré chamoisé des Pyrénées (Erebia gorge ramondi, 1 600 à 3 100 m) ; Moiré de Rondou (Erebia rondoui, 1 500 à 2 500 m) ; Moiré de la canche pyrénéen (Erebia epiphron nelamus, 800 à 2 500 m) ; Moiré des ibériques (Erebia hispania, 1 800 à 2 900 m) ; Moiré fontinal des Pyrénées (Erebia pronoe glottis, 1 000 à 2 000 m) ; Moiré lustré (Erebia arvernensis, 1 400 à 2 500 m) ; Moiré pyrénéen (Erebia gorgone, 1 800 à 2 900 m) ; Moiré variable pyrénéen (Erebia manto constans, 900 à 2 000 m).', 8, 71, 'sol', 2.5, true),
  ('Blaireau européen', 'Meles meles', 'foret', '', '🦡', 'Mammifère trapu au museau rayé de noir et de blanc. Il vit en famille dans un terrier et sort la nuit pour manger vers, fruits et petits animaux.', 54, 79, 'sol', 10.5, true),
  ('Chat forestier', 'Felis silvestris', 'foret', '', '🐈', 'Chat sauvage discret des forêts, à la queue épaisse annelée de noir et au bout arrondi. Il chasse surtout des petits rongeurs.', 54, 67, 'sol', 11, true),
  ('Genette commune', 'Genetta genetta', 'foret', '', '🐾', 'Petit carnivore nocturne au corps allongé, au pelage tacheté et à la longue queue rayée. Il grimpe bien dans les arbres.', 8, 83, 'sol', 11.5, true),
  ('Loir et lérot', 'Glis glis, Eliomys quercinus', 'foret', '', '🐿️', 'Rongeurs nocturnes à queue touffue qui grimpent dans les arbres et hibernent en hiver. Ils mangent des fruits, des graines, et parfois des insectes ou des œufs. Déclinaisons : Loir gris (Glis glis) ; Lérot (Eliomys quercinus).', 8, 51, 'arbres', 6, true),
  ('Loup gris', 'Canis lupus', 'foret', '', '🐺', 'Grand canidé revenu naturellement en France. Dans les Pyrénées, on ne détecte pour l''instant que des individus en dispersion. Statut : Protégé ; présence occasionnelle dans les Pyrénées (individus de passage), surtout sur le piémont et à l''est et au centre de la chaîne.', 91, 83, 'sol', 13.5, true),
  ('Martre et fouine', 'Martes martes, Martes foina', 'foret', 'jusqu''à 1 800 m selon les espèces', '🐾', 'Petits carnivores agiles, à fourrure brune et à poitrail clair. La martre des pins vit dans les forêts de conifères, la fouine s''approche volontiers des villages. Ils mangent des petits animaux, des œufs et des fruits. Déclinaisons : Martre des pins (Martes martes, jusqu''à environ 1 800 m) : Carnivore farouche et grimpeur des forêts de conifères ; Fouine (Martes foina).', 61, 18, 'arbres', 9.5, true),
  ('Musaraignes', 'Sorex, Crocidura, Neomys', 'foret', '', '🐁', 'Minuscules mammifères au long museau pointu : ce ne sont pas des souris, mais des cousines des taupes et des hérissons. Elles mangent des insectes, des vers et des larves et doivent manger très souvent. Les crossopes chassent aussi dans l''eau. Déclinaisons : Musaraigne carrelée (Sorex araneus) ; Musaraigne couronnée (Sorex coronatus) ; Musaraigne pygmée (Sorex minutus) ; Crocidure musette (Crocidura russula) ; Crocidure des jardins (Crocidura suaveolens) ; Crossope aquatique (Neomys fodiens) ; Crossope de Miller (Neomys anomalus).', 46, 67, 'sol', 3.5, true),
  ('Noctules', 'Nyctalus', 'foret', '', '🦇', 'Grandes chauves-souris au vol rapide et haut, qui logent dans les arbres creux. Elles sortent tôt le soir pour chasser de gros insectes. Déclinaisons : Noctule commune (Nyctalus noctula) ; Noctule de Leisler (Nyctalus leisleri) ; Grande noctule (Nyctalus lasiopterus).', 8, 35, 'air', 7, true),
  ('Sanglier', 'Sus scrofa', 'foret', '', '🐗', 'Gros mammifère trapu qui fouille le sol avec son groin à la recherche de racines, de glands et de vers. Il vit en groupe dans les forêts.', 8, 67, 'sol', 13.5, true),
  ('Écureuil roux', 'Sciurus vulgaris', 'foret', 'jusqu''à environ 2 000 m', '🐿️', 'Rongeur arboricole et diurne des forêts de feuillus et de conifères. Il n''hiberne pas ; sa queue lui sert de balancier. Il mange surtout graines, bourgeons et fruits. Statut : Protégé.', 65, 37, 'arbres', 7.5, true),
  ('Aigles', 'Aquila, Hieraaetus, Circaetus', 'foret', '', '🦅', 'Grands rapaces aux ailes larges qui chassent à vue en planant et nichent sur des parois rocheuses ou dans de grands arbres. Le circaète Jean-le-Blanc chasse surtout des serpents. Déclinaisons : Aigle royal (Aquila chrysaetos) : Grand rapace brun foncé, teinté de jaune sur la tête et la nuque, qui plane longuement en cercles ; Aigle botté (Hieraaetus pennatus) ; Circaète Jean-le-Blanc (Circaetus gallicus).', 88, 18, 'air', 17, true),
  ('Autour et épervier', 'Accipiter', 'foret', '', '🦅', 'Rapaces forestiers aux ailes courtes et à longue queue, qui chassent des oiseaux en se faufilant entre les arbres. La femelle est nettement plus grande que le mâle. Déclinaisons : Autour des palombes (Accipiter gentilis) ; Épervier d''Europe (Accipiter nisus).', 32, 18, 'air', 12, true),
  ('Buses, busards et bondrées', 'Buteo, Circus, Pernis', 'foret', '', '🦅', 'Rapaces des milieux ouverts. La buse guette depuis un perchoir, le busard vole bas au-dessus des landes et des prairies, la bondrée mange surtout des guêpes et leurs nids. Déclinaisons : Buse variable (Buteo buteo) ; Busard Saint-Martin (Circus cyaneus) ; Bondrée apivore (Pernis apivorus).', 8, 18, 'air', 13, true),
  ('Bécasse des bois', 'Scolopax rusticola', 'foret', '', '🐦', 'Oiseau forestier au plumage couleur feuilles mortes et au long bec, discret et surtout actif au crépuscule.', 18, 77, 'sol', 7, true),
  ('Chouettes', 'Strix, Athene, Tyto, Aegolius', 'foret', '', '🦉', 'Rapaces nocturnes à tête ronde, sans aigrettes. Ils chassent dans les forêts, les prés et près des villages, et mangent des petits rongeurs et des insectes. Déclinaisons : Chouette effraie (Tyto alba) ; Chouette hulotte (Strix aluco) ; Chouette de Tengmalm (Aegolius funereus) ; Chevêche d''Athéna (Athene noctua).', 84, 39, 'arbres', 7.5, true),
  ('Coucou gris', 'Cuculus canorus', 'foret', '', '🐦', 'Oiseau migrateur dont le chant donne son nom. La femelle pond ses œufs dans le nid d''autres oiseaux.', 25, 35, 'arbres', 7, true),
  ('Fauvettes', 'Sylvia', 'foret', '', '🐦', 'Petits oiseaux discrets qui chantent depuis les buissons. Ils mangent des insectes en été et des baies à l''automne. Déclinaisons : Fauvette des jardins (Sylvia borin) ; Fauvette à tête noire (Sylvia atricapilla).', 61, 51, 'arbres', 4.5, true),
  ('Grimpereaux', 'Certhia', 'foret', '', '🐦', 'Petits oiseaux discrets au bec fin et courbé, qui grimpent en spirale sur les troncs pour attraper les insectes cachés dans l''écorce. Déclinaisons : Grimpereau des bois (Certhia familiaris) ; Grimpereau des jardins (Certhia brachydactyla).', 37, 47, 'arbres', 4.5, true),
  ('Grives et merles', 'Turdus', 'foret', '', '🐦', 'Oiseaux de taille moyenne qui cherchent vers et baies au sol. Le merle noir est présent partout ; le merle à plastron, au collier blanc, préfère les forêts de montagne. Déclinaisons : Grive draine (Turdus viscivorus) ; Grive musicienne (Turdus philomelos) ; Merle noir (Turdus merula) ; Merle à plastron (Turdus torquatus).', 82, 67, 'sol', 6, true),
  ('Mésanges', 'Parus, Aegithalos', 'foret', '', '🐦', 'Petits oiseaux vifs et acrobates, qui se suspendent aux branches pour chercher insectes et graines. Ils nichent dans des trous d''arbres ou des nichoirs. Déclinaisons : Mésange bleue (Parus caeruleus) ; Mésange charbonnière (Parus major) ; Mésange huppée (Parus cristatus) ; Mésange noire (Parus ater) ; Mésange nonnette (Parus palustris) ; Mésange à longue queue (Aegithalos caudatus).', 49, 47, 'arbres', 4, true),
  ('Pics', 'Dryocopus, Dendrocopos, Picus', 'foret', 'jusqu''à 1 800 m selon les espèces', '🐦', 'Oiseaux qui grimpent sur les troncs et frappent l''écorce du bec pour trouver des insectes ou creuser leur nid. Le pic noir est le plus grand ; le pic à dos blanc est rare et lié aux vieilles hêtraies. Déclinaisons : Pic noir (Dryocopus martius, jusqu''à 1 800 m) : Le plus grand pic d''Europe, au plumage noir luisant ; Pic à dos blanc (Dendrocopos leucotos lilfordi) : Pic de montagne très spécialisé, lié aux vieilles hêtraies riches en arbres morts ; Pic mar (Dendrocopos medius) ; Pic vert (Picus viridis sharpei) ; Pic épeiche (Dendrocopos major) ; Pic épeichette (Dendrocopos minor).', 47, 35, 'arbres', 6.5, true),
  ('Pinsons et cousins', 'Fringillidae', 'foret', '', '🐦', 'Petits oiseaux au bec court qui mangent des graines. Les mâles sont souvent colorés et chantent beaucoup au printemps. Le bec-croisé a un bec spécialisé pour ouvrir les cônes de sapin. Déclinaisons : Pinson des arbres (Fringilla coelebs) ; Linotte mélodieuse (Carduelis cannabina) ; Chardonneret élégant (Carduelis carduelis) ; Verdier d''Europe (Carduelis chloris) ; Serin cini (Serinus serinus) ; Tarin des aulnes (Carduelis spinus) ; Venturon montagnard (Carduelis citrinella) ; Bouvreuil pivoine (Pyrrhula pyrrhula iberiae) ; Grosbec casse-noyaux (Coccothraustes coccothraustes) ; Bec-croisé des sapins (Loxia curvirostra).', 47, 18, 'arbres', 4.5, true),
  ('Pouillots', 'Phylloscopus', 'foret', '', '🐦', 'Petits oiseaux insectivores verdâtres ou brunâtres, difficiles à distinguer à l''œil mais reconnaissables à leur chant. Ils sont migrateurs et nichent dans les bois et les buissons. Déclinaisons : Pouillot de Bonelli (Phylloscopus bonelli) ; Pouillot siffleur (Phylloscopus sibilatrix) ; Pouillot véloce (Phylloscopus collybita).', 36, 30, 'arbres', 4, true),
  ('Roitelets', 'Regulus', 'foret', '', '🐦', 'Les plus petits oiseaux d''Europe, à calotte colorée. Ils vivent dans les conifères et mangent de minuscules insectes. Déclinaisons : Roitelet huppé (Regulus regulus) ; Roitelet à triple bandeau (Regulus ignicapilla).', 84, 28, 'arbres', 3.5, true),
  ('Rougegorge familier', 'Erithacus rubecula', 'foret', '', '🐦', 'Petit oiseau à la poitrine orange, très courant, qui chante même en hiver.', 8, 75, 'sol', 4.5, true),
  ('Rougequeues', 'Phoenicurus', 'foret', '', '🐦', 'Petits oiseaux à queue rousse qu''ils font vibrer. Le rougequeue noir niche sur les rochers et les bâtiments, celui à front blanc dans les vieux arbres. Déclinaisons : Rougequeue noir (Phoenicurus ochruros) ; Rougequeue à front blanc (Phoenicurus phoenicurus).', 84, 53, 'arbres', 4.5, true),
  ('Sittelle torchepot', 'Sitta europaea', 'foret', '', '🐦', 'Petit oiseau qui descend la tête en bas le long des troncs. Il rétrécit l''entrée de son nid avec de la boue.', 25, 47, 'arbres', 4.5, true),
  ('Troglodyte mignon', 'Troglodytes troglodytes', 'foret', '', '🐦', 'Minuscule oiseau brun à queue dressée, au chant étonnamment fort. Il se faufile dans les buissons et les tas de bois.', 90, 75, 'sol', 4, true),
  ('Orvet fragile', 'Anguis fragilis', 'foret', '', '🐍', 'Lézard sans pattes qu''on prend souvent pour un serpent. Il mange des limaces et des vers, et sa queue peut se détacher en cas de danger.', 18, 67, 'sol', 7.5, true),
  ('Salamandre tachetée', 'Salamandra salamandra', 'foret', '', '🦎', 'Amphibien noir et jaune à peau lisse, qui sort surtout les nuits humides. Les femelles déposent leurs larves dans l''eau claire des ruisseaux. Statut : Sous-espèces fastuosa (enjeu élevé, OBIOS) et terrestris.', 82, 77, 'sol', 5, true),
  ('Autres insectes remarquables', 'Insecta', 'foret', '300 à 2 500 m selon les espèces', '🐛', 'Insectes variés cités pour leur rareté ou leur présence en haute altitude : perce-oreille, cigale, punaise, mouches et scorpion-mouche, termite et ascalaphe, qui ressemble à une libellule. Déclinaisons : Chélidure des Pyrénées (Chelidura pyrenaica, 1 000 à 2 500 m) ; Cigalette de Cerdagne (Cicadetta cerdaniensis, 700 à 1 400 m) ; Chlorochroa de Reuter (Chlorochroa reuteriana, 900 à 1 600 m) ; Mantispe païenne (Mantispa styriaca, 600 à 1 000 m) ; Panorpe méridionale (Panorpa meridionalis, 300 à 1 950 m) ; Syrphe (Blera fallax, au moins jusqu''à 1 800 m) ; Termite de Banyuls (Reticulitermes banyulensis, jusqu''à 900 m) ; Puce des neiges (Boreus hyemalis, 700 à 2 500 m) ; Ascalaphe hispanique (Libelloides hispanicus, 700 à 2 300 m).', 46, 75, 'sol', 2, true),
  ('Coléoptères', 'Coleoptera', 'foret', '600 à 2 500 m selon les espèces', '🐞', 'Insectes dont les ailes de devant sont dures (les élytres) et protègent celles qui servent à voler. On en trouve dans le sol, sous les écorces et sur les fleurs. Déclinaisons : Blaps de Lusitanie (Blaps lusitanica, jusqu''à 1 000 m) : Coléoptère des lieux secs, des ruines et des terriers ; Géotrupe des Pyrénées (Trypocopris pyrenaeus, jusqu''à 2 500 m) : Coléoptère bousier des pelouses, landes et sous-bois ; Carabe rutilant (Carabus rutilans, jusqu''à 2 000 m) : Coléoptère des hêtraies et des bords de torrent ; Rosalie des Alpes (Rosalia alpina, jusqu''à 1 600 m) : Grand coléoptère bleu-gris des hêtraies et ripisylves ; Dorcadion du Conflent (Iberodorcadion fuliginator striola, 600 à 2 100 m) : Coléoptère des pelouses sèches et des landes ; Nomie sanguine (Novius cruentatus, au moins jusqu''à 1 500 m) : Coccinelle des pinèdes.', 46, 83, 'sol', 2, true),
  ('Loutre d''Europe', 'Lutra lutra', 'cours-deau', '', '🦦', 'Mammifère surtout nocturne qui vit près des lacs et des rivières, avec son gîte dans les berges. Elle mange principalement des poissons ; pattes palmées et nombreuses moustaches. Statut : Protégée ; toujours considérée comme en danger.', 64, 56, 'eau', 12.5, true),
  ('Putois d''Europe', 'Mustela putorius', 'cours-deau', '', '🐾', 'Carnivore au masque clair et à la fourrure foncée, qui vit près des cours d''eau et des zones humides. Il mange grenouilles, rongeurs et oiseaux.', 92, 67, 'sol', 9, true),
  ('Ragondin', 'Myocastor coypus', 'cours-deau', '', '🐀', 'Gros rongeur aquatique venu d''Amérique du Sud et introduit en Europe. Il creuse des terriers dans les berges. Statut : Introduit.', 35, 67, 'eau', 10, true),
  ('Rat musqué', 'Ondatra zibethicus', 'cours-deau', '', '🐀', 'Rongeur aquatique venu d''Amérique du Nord et introduit en Europe. Il vit dans les berges des cours d''eau et des étangs. Statut : Introduit.', 55, 56, 'eau', 8.5, true),
  ('Vison d''Amérique', 'Mustela vison', 'cours-deau', '', '🐾', 'Carnivore semi-aquatique venu d''Amérique du Nord, échappé de fermes d''élevage. Il vit au bord de l''eau. Statut : Introduit.', 43, 73, 'eau', 8.5, true),
  ('Bergeronnettes', 'Motacilla', 'cours-deau', '', '🐦', 'Oiseaux élégants à longue queue qu''ils balancent sans cesse. Ils courent au bord de l''eau et dans les prés pour attraper des insectes. Déclinaisons : Bergeronnette grise (Motacilla alba) ; Bergeronnette des ruisseaux (Motacilla cinerea).', 8, 51, 'sol', 5, true),
  ('Bouscarle de Cetti', 'Cettia cetti', 'cours-deau', '', '🐦', 'Petit oiseau brun discret mais au chant très puissant, qui vit dans les buissons denses au bord de l''eau.', 83, 83, 'sol', 4.5, true),
  ('Canard colvert', 'Anas platyrhynchos', 'cours-deau', '', '🦆', 'Canard très commun : le mâle a la tête verte, la femelle est brune. Il vit sur les lacs, les étangs et les rivières calmes.', 35, 78, 'eau', 9, true),
  ('Chevalier guignette', 'Actitis hypoleucos', 'cours-deau', '', '🐦', 'Oiseau de rivage qui hoche la queue et vole bas au-dessus de l''eau. Il niche sur les berges de graviers.', 67, 83, 'sol', 5.5, true),
  ('Gallinule poule-d''eau', 'Gallinula chloropus', 'cours-deau', '', '🐦', 'Oiseau d''eau noirâtre au bec rouge et jaune, qui marche en hochant la tête. Il vit près des étangs et des rivières lentes.', 16, 83, 'eau', 7, true),
  ('Grèbe castagneux', 'Tachybaptus ruficollis', 'cours-deau', '', '🐦', 'Le plus petit des grèbes. Il plonge pour attraper de petits poissons et des insectes aquatiques.', 51, 62, 'eau', 6, true),
  ('Martin-pêcheur d''Europe', 'Alcedo atthis', 'cours-deau', '', '🐦', 'Petit oiseau au plumage bleu et orange. Il plonge dans l''eau claire pour attraper des poissons.', 82, 49, 'sol', 5, true),
  ('Petit Gravelot', 'Charadrius dubius', 'cours-deau', '', '🐦', 'Petit oiseau de rivage au collier noir, qui court sur les galets et les bancs de sable au bord des rivières.', 24, 51, 'sol', 5, true),
  ('Grenouilles', 'Rana, Pelophylax', 'cours-deau', '300 à 1 800 m selon les espèces', '🐸', 'Amphibiens à peau lisse et à longues pattes arrière, qui pondent dans l''eau. La plupart vivent près des mares et des ruisseaux ; la grenouille des Pyrénées ne se reproduit que dans des torrents froids. Déclinaisons : Grenouille des Pyrénées (Rana pyrenaica, environ 300 à 1 800 m) : Grenouille qui se reproduit uniquement dans les torrents froids et bien oxygénés des hêtraies et sapinières ; Grenouille agile (Rana dalmatina) ; Grenouille rousse (Rana temporaria) ; Grenouille rieuse (Pelophylax ridibundus) ; Grenouille de Pérez (Pelophylax perezi).', 51, 56, 'eau', 3.5, true),
  ('Tritons', 'Lissotriton, Triturus', 'cours-deau', '', '🦎', 'Amphibiens à queue aplatie qui passent le printemps dans les mares pour se reproduire, puis vivent surtout à terre, cachés sous des pierres. Déclinaisons : Triton palmé (Lissotriton helveticus) ; Triton marbré (Triturus marmoratus).', 35, 83, 'eau', 4, true),
  ('Barbeaux, vandoises et cousins', 'Cyprinidae', 'cours-deau', '', '🐟', 'Poissons de rivière de la famille des carpes, qui vivent dans des eaux plus calmes ou plus tièdes, souvent plus bas que les truites. Plusieurs sont menacés. Déclinaisons : Barbeau méridional (Barbus meridionalis) ; Blageon (Telestes souffia) ; Chevaine (Squalius cephalus) ; Goujon de l''Adour (Gobio lozanoi) ; Spirlin (Alburnoides bipunctatus) ; Toxostome (Parachondrostoma toxostoma) ; Vandoise du Béarn (Leuciscus bearnensis).', 16, 76, 'eau', 7.5, true),
  ('Chabots', 'Cottus', 'cours-deau', '', '🐟', 'Petits poissons au gros corps et à grosse tête, qui se cachent sous les pierres au fond des ruisseaux frais. Déclinaisons : Chabot pyrénéen (Cottus hispaniolensis) ; Chabot du Béarn (Cottus aturi) ; Chabot fluviatile (Cottus perifretum).', 30, 76, 'eau', 4, true),
  ('Lamproie de Planer', 'Lampetra planeri', 'cours-deau', '', '🐟', 'Petit animal en forme d''anguille, sans mâchoires, qui vit dans le sable et la vase des ruisseaux. Statut : Préoccupation mineure en Occitanie.', 41, 61, 'eau', 6.5, true),
  ('Loches', 'Barbatula', 'cours-deau', '', '🐟', 'Petits poissons allongés, à barbillons, qui vivent sur le fond des cours d''eau et se cachent sous les pierres. Déclinaisons : Loche franche (Barbatula barbatula) ; Loche franche espagnole (Barbatula hispanica).', 35, 72, 'eau', 4, true),
  ('Poissons migrateurs', 'Salmo salar, Anguilla, Alosa, Petromyzon', 'cours-deau', '', '🐟', 'Poissons qui voyagent entre la mer et les rivières pour se reproduire, comme le saumon qui remonte les gaves. Les barrages gênent leur passage. Déclinaisons : Saumon atlantique (Salmo salar) ; Anguille européenne (Anguilla anguilla) ; Grande alose (Alosa alosa) ; Lamproie marine (Petromyzon marinus).', 9, 76, 'eau', 10.5, true),
  ('Truites et ombles', 'Salmo, Oncorhynchus, Salvelinus', 'cours-deau', '', '🐟', 'Poissons des eaux froides et bien oxygénées. La truite fario est l''espèce d''origine des torrents ; la truite arc-en-ciel et l''omble de fontaine ont été introduits pour la pêche. Déclinaisons : Truite fario (Salmo trutta fario) : Poisson emblématique des cours d''eau froids et vifs ; Truite arc-en-ciel (Oncorhynchus mykiss) ; Omble de fontaine (Salvelinus fontinalis).', 9, 83, 'eau', 7, true),
  ('Vairons', 'Phoxinus', 'cours-deau', '', '🐟', 'Petits poissons argentés qui vivent en banc dans les ruisseaux clairs. Certains ont été introduits dans des lacs de montagne. Déclinaisons : Vairon béarnais ou basque (Phoxinus bigerri) ; Vairon de la Garonne (Phoxinus dragarum).', 59, 56, 'eau', 3.5, true),
  ('Écrevisses', 'Austropotamobius, Pacifastacus', 'cours-deau', '', '🦞', 'Crustacés des ruisseaux clairs. L''écrevisse à pieds blancs, très sensible à la pollution, est en danger ; l''écrevisse signal, venue d''Amérique du Nord, la menace. Déclinaisons : Écrevisse à pieds blancs (Austropotamobius pallipes) ; Écrevisse signal (Pacifastacus leniusculus).', 30, 82, 'eau', 4, true),
  ('Insectes aquatiques', 'Ephemeroptera, Plecoptera, Trichoptera', 'cours-deau', '250 à 2 500 m selon les espèces', '🐛', 'Insectes dont les larves vivent dans l''eau des ruisseaux, signe d''une eau de bonne qualité. Les adultes sortent de l''eau pour se reproduire. Déclinaisons : Éphémère (Ecdyonurus angelieri, 500 à 1 850 m) : Insecte dont les larves vivent dans les torrents ; Plécoptère (perle) (Arcynopteryx dichroa, 500 à 2 500 m) : Insecte dont les larves vivent dans les sources, ruisseaux et torrents ; Trichoptère (phrygane) (Philopotamus montanus, 250 à 2 400 m) : Insecte dont les larves vivent dans les ruisseaux à blocs ; Gerris (Gerris costae poissoni, jusqu''à 2 000 m) : Punaise d''eau qui patine sur les eaux calmes ; Grande tipule (Tipula maxima, jusqu''à 2 100 m) : Grande mouche des milieux humides et des bords de rivière.', 39, 72, 'eau', 2, true),
  ('Libellules', 'Odonata', 'cours-deau', 'jusqu''à 2 300 m selon les espèces', '🐛', 'Insectes au vol rapide dont les larves vivent dans l''eau. Les espèces citées ici fréquentent surtout les tourbières, les mares et les étangs. Déclinaisons : Grande æschne (Aeshna grandis, jusqu''à 2 300 m) : Grande libellule des mares et étangs forestiers ; Agrion hasté (Coenagrion hastulatum, jusqu''à 2 200 m) : Libellule des tourbières, mares et étangs acides ; Leucorrhine douteuse (Leucorrhinia dubia, jusqu''à 2 200 m) : Libellule des tourbières et étangs acides ; Sympétrum noir (Sympetrum danae, jusqu''à 2 200 m) : Libellule des tourbières et étangs acides ; Sympétrum jaune d''or (Sympetrum flaveolum, jusqu''à 2 250 m) : Libellule des tourbières et prairies humides.', 11, 18, 'air', 3.5, true),
  ('Hérisson d''Europe', 'Erinaceus europaeus', 'vallee', '', '🦔', 'Petit mammifère couvert de piquants qui se met en boule pour se défendre. Il mange insectes, limaces et vers, et hiberne en hiver.', 47, 69, 'sol', 6, true),
  ('Lapin de garenne', 'Oryctolagus cuniculus', 'vallee', '', '🐇', 'Il vit en colonie dans un réseau de terriers creusés dans les talus et les prés, et mange des herbes.', 73, 71, 'sol', 7.5, true),
  ('Murins', 'Myotis', 'vallee', '', '🦇', 'Chauves-souris de taille moyenne qui chassent des insectes en volant la nuit. Elles passent la journée dans des grottes, des arbres creux ou des bâtiments et hibernent en hiver. Le murin de Daubenton chasse au ras de l''eau. Déclinaisons : Grand murin (Myotis myotis) ; Petit murin (Myotis blythii) ; Murin d''Alcathoé (Myotis alcathoe) ; Murin de Bechstein (Myotis bechsteinii) ; Murin de Capaccini (Myotis capaccinii) ; Murin de Daubenton (Myotis daubentonii) ; Murin de Natterer (Myotis nattereri) ; Murin à moustaches (Myotis mystacinus) ; Murin à oreilles échancrées (Myotis emarginatus).', 85, 49, 'air', 6, true),
  ('Oreillards', 'Plecotus', 'vallee', '', '🦇', 'Chauves-souris aux oreilles immenses, presque aussi longues que le corps. Elles chassent des papillons de nuit dans les forêts et près des villages. Déclinaisons : Oreillard roux (Plecotus auritus) ; Oreillard gris (Plecotus austriacus) ; Oreillard montagnard (Plecotus macrobullaris).', 89, 35, 'air', 6.5, true),
  ('Pipistrelles', 'Pipistrellus', 'vallee', '', '🦇', 'Les plus petites chauves-souris d''Europe. Elles vivent souvent près des maisons et chassent moustiques et petits insectes au crépuscule. Déclinaisons : Pipistrelle commune (Pipistrellus pipistrellus) ; Pipistrelle de Kuhl (Pipistrellus kuhlii) ; Pipistrelle de Nathusius (Pipistrellus nathusii) ; Pipistrelle pygmée (Pipistrellus pygmaeus).', 40, 32, 'air', 5.5, true),
  ('Rhinolophes', 'Rhinolophus', 'vallee', '', '🦇', 'Chauves-souris reconnaissables à la feuille de peau en forme de fer à cheval autour du nez. Au repos, elles pendent la tête en bas, enveloppées dans leurs ailes, dans des grottes ou des greniers. Déclinaisons : Grand rhinolophe (Rhinolophus ferrumequinum) ; Petit rhinolophe (Rhinolophus hipposideros) ; Rhinolophe euryale (Rhinolophus euryale).', 40, 18, 'air', 6, true),
  ('Souris, mulots et rats', 'Mus, Apodemus, Micromys, Rattus', 'vallee', '', '🐁', 'Petits rongeurs omnivores, surtout actifs la nuit. Les mulots vivent dans les haies et les forêts, la souris domestique et les rats près des habitations. Le rat des moissons est minuscule et tisse son nid dans les hautes herbes. Déclinaisons : Mulot sylvestre (Apodemus sylvaticus) ; Mulot à collier (Apodemus flavicollis) ; Souris domestique (Mus musculus domesticus) ; Rat des moissons (Micromys minutus) ; Rat noir (Rattus rattus) ; Rat surmulot (Rattus norvegicus).', 65, 71, 'sol', 4, true),
  ('Corbeaux, corneilles et geais', 'Corvus, Pica, Garrulus', 'vallee', '', '🐦', 'Oiseaux intelligents, souvent bruyants, qui mangent presque de tout. Le grand corbeau est le plus gros, la pie est noire et blanche, le geai a des plumes bleues sur l''aile. Déclinaisons : Grand Corbeau (Corvus corax) ; Corneille noire (Corvus corone) ; Pie bavarde (Pica pica) ; Geai des chênes (Garrulus glandarius).', 57, 71, 'sol', 8, true),
  ('Faisan de Colchide', 'Phasianus colchicus', 'vallee', '', '🐦', 'Grand oiseau à long plumage, introduit pour la chasse. Le mâle est très coloré, la femelle brune. Statut : Introduit.', 8, 69, 'sol', 10.5, true),
  ('Faucons', 'Falco', 'vallee', '', '🦅', 'Rapaces rapides aux ailes pointues. Le pèlerin pique sur ses proies en plein vol, le hobereau attrape des insectes et des oiseaux, la crécerelle fait du surplace en guettant les campagnols. Déclinaisons : Faucon pèlerin (Falco peregrinus) ; Faucon hobereau (Falco subbuteo) ; Faucon crécerelle (Falco tinnunculus).', 26, 37, 'air', 10.5, true),
  ('Gobemouche gris', 'Muscicapa striata', 'vallee', '', '🐦', 'Petit oiseau gris, migrateur, qui attrape les insectes au vol depuis une branche.', 19, 49, 'arbres', 4.5, true),
  ('Hirondelles', 'Hirundo, Delichon, Ptyonoprogne', 'vallee', '', '🐦', 'Oiseaux migrateurs au vol rapide, qui attrapent des insectes en plein vol. L''hirondelle de rochers niche dans les falaises, les deux autres près des habitations. Déclinaisons : Hirondelle rustique (Hirundo rustica) ; Hirondelle de fenêtre (Delichon urbicum) ; Hirondelle de rochers (Ptyonoprogne rupestris).', 89, 18, 'air', 7, true),
  ('Huppe fasciée', 'Upupa epops', 'vallee', '', '🐦', 'Oiseau reconnaissable à sa crête qu''il peut dresser et à son plumage rayé. Il cherche des insectes dans les prés et les vergers.', 49, 83, 'sol', 6.5, true),
  ('Hypolaïs polyglotte', 'Hippolais polyglotta', 'vallee', '', '🐦', 'Petit oiseau jaune pâle, migrateur, au chant varié et rapide. Il niche dans les buissons.', 18, 59, 'arbres', 4.5, true),
  ('Léiothrix jaune', 'Leiothrix lutea', 'vallee', '', '🐦', 'Petit oiseau coloré venu d''Asie et introduit en Europe. Il vit dans les buissons et les sous-bois. Statut : Introduit.', 8, 57, 'arbres', 4.5, true),
  ('Milan noir', 'Milvus migrans', 'vallee', '', '🦅', 'Rapace migrateur proche du milan royal, à la queue moins échancrée et au plumage plus sombre. Il fréquente les vallées et les cours d''eau.', 26, 18, 'air', 14.5, true),
  ('Moineaux', 'Passer, Petronia', 'vallee', '', '🐦', 'Petits oiseaux qui mangent des graines. Le moineau domestique vit près des maisons, le moineau soulcie préfère les pentes rocailleuses ensoleillées. Déclinaisons : Moineau domestique (Passer domesticus) ; Moineau soulcie (Petronia petronia).', 82, 63, 'sol', 4.5, true),
  ('Pigeons et tourterelles', 'Columba, Streptopelia', 'vallee', '', '🐦', 'Oiseaux au gros corps et à petite tête, qui roucoulent et mangent des graines et des fruits. Déclinaisons : Pigeon ramier (Columba palumbus) ; Tourterelle des bois (Streptopelia turtur) ; Tourterelle turque (Streptopelia decaocto).', 8, 83, 'sol', 7, true),
  ('Rossignol philomèle', 'Luscinia megarhynchos', 'vallee', '', '🐦', 'Oiseau brun discret, connu pour son chant puissant, surtout la nuit au printemps.', 8, 46, 'arbres', 5, true),
  ('Torcol fourmilier', 'Jynx torquilla', 'vallee', '', '🐦', 'Cousin discret des pics, au plumage brun-gris. Il mange surtout des fourmis et peut tourner la tête presque à l''envers.', 8, 29, 'arbres', 5, true),
  ('Étourneau sansonnet', 'Sturnus vulgaris', 'vallee', '', '🐦', 'Oiseau sombre et tacheté, bavard, qui imite d''autres chants. Il vit souvent en grandes bandes.', 18, 69, 'sol', 5.5, true),
  ('Couleuvres', 'Colubridae', 'vallee', '', '🐍', 'Serpents non venimeux qui chassent des petits animaux (lézards, grenouilles, poissons ou rongeurs selon l''espèce). Beaucoup se chauffent ou se baignent au bord de l''eau. Déclinaisons : Couleuvre d''Esculape (Zamenis longissimus) ; Couleuvre de Montpellier (Malpolon monspessulanus) ; Couleuvre verte et jaune (Hierophis viridiflavus) ; Couleuvre vipérine (Natrix maura) ; Couleuvre à collier (Natrix natrix) ; Couleuvre à échelons (Rhinechis scalaris) ; Coronelle lisse (Coronella austriaca) ; Coronelle girondine (Coronella girondica).', 92, 63, 'sol', 12, true),
  ('Lézards', 'Lacertidae', 'vallee', '', '🦎', 'Reptiles à quatre pattes et longue queue, qui se chauffent au soleil sur les murs, les rochers et les lisières. Ils mangent des insectes et des araignées. Déclinaisons : Lézard des murailles (Podarcis muralis, 1 000 à 2 300 m, Ordesa) : Lézard des lisières forestières et des milieux rocheux ; Lézard vivipare (Zootoca vivipara) : Petit lézard des tourbières et des pâturages humides ; Lézard ocellé (Timon lepidus, jusqu''à environ 2 000 m, Ordesa) : Grand lézard des milieux méditerranéens, côté espagnol du massif ; Lézard vert occidental (Lacerta bilineata) ; Lézard catalan (Podarcis liolepis) ; Psammodrome oriental (Psammodromus jeanneae).', 18, 79, 'sol', 5.5, true),
  ('Tarente de Maurétanie', 'Tarentola mauritanica', 'vallee', '', '🦎', 'Gecko gris à peau rugueuse, qui vit sur les murs et les rochers chauds. Il sort surtout le soir.', 65, 63, 'sol', 4, true),
  ('Crapauds', 'Bufo, Alytes', 'vallee', '', '🐸', 'Amphibiens à peau verruqueuse qui marchent plus qu''ils ne sautent. L''alyte accoucheur est un petit crapaud : le mâle porte les œufs sur son dos. Déclinaisons : Crapaud épineux (Bufo spinosus, 780 à 2 400 m, Ordesa) : Crapaud présent dans tous les milieux aquatiques du parc d''Ordesa ; Crapaud calamite (Bufo calamita) ; Alyte accoucheur (Alytes obstetricans, jusqu''à environ 2 400 m, Ordesa) : Petit crapaud dont le mâle transporte les œufs sur son dos.', 57, 63, 'sol', 4, true),
  ('Rainette méridionale', 'Hyla meridionalis', 'vallee', '', '🐸', 'Petite grenouille verte qui grimpe grâce à ses doigts à ventouses. Le mâle chante fort au printemps.', 17, 29, 'arbres', 2.5, true),
  ('Belette d''Europe', 'Mustela nivalis', 'prairie', '', '🐾', 'Le plus petit carnivore d''Europe : corps très fin, pelage brun dessus et blanc dessous. Elle chasse les campagnols jusque dans leurs galeries.', 76, 65, 'sol', 6, true),
  ('Campagnols', 'Microtus, Arvicola, Chionomys, Clethrionomys', 'prairie', '', '🐀', 'Petits rongeurs trapus, au museau arrondi et aux petites oreilles. Ils creusent des galeries ou vivent dans les herbes, mangent des végétaux et servent de nourriture à de nombreux rapaces et petits carnivores. Déclinaisons : Campagnol agreste (Microtus agrestis) ; Campagnol amphibie (Arvicola sapidus) ; Campagnol basque (Microtus lusitanicus) ; Campagnol des Pyrénées (Microtus gerbei) ; Campagnol des champs (Microtus arvalis) ; Campagnol des neiges (Chionomys nivalis) ; Campagnol roux (Clethrionomys glareolus) ; Campagnol terrestre (Arvicola scherman).', 8, 74, 'sol', 4, true),
  ('Lièvre d''Europe', 'Lepus europaeus', 'prairie', '', '🐇', 'Plus grand que le lapin, avec de longues oreilles et de longues pattes. Il vit seul à découvert et s''échappe en courant très vite.', 92, 65, 'sol', 9.5, true),
  ('Taupe d''Europe', 'Talpa europaea', 'prairie', '', '🐾', 'Elle creuse des galeries sous terre, ce qui forme des taupinières, et mange surtout des vers de terre.', 69, 75, 'sol', 4.5, true),
  ('Alouette des champs', 'Alauda arvensis', 'prairie', '', '🐦', 'Oiseau brun qui chante en montant très haut dans le ciel. Elle niche au sol dans les prairies.', 92, 80, 'sol', 5, true),
  ('Bruants', 'Emberiza', 'prairie', '', '🐦', 'Petits oiseaux au bec court et épais, qui mangent surtout des graines. Les mâles ont souvent la tête colorée et chantent depuis un perchoir. Déclinaisons : Bruant fou (Emberiza cia) ; Bruant jaune (Emberiza citrinella) ; Bruant ortolan (Emberiza hortulana) ; Bruant proyer (Emberiza calandra) ; Bruant zizi (Emberiza cirlus).', 47, 80, 'sol', 5, true),
  ('Caille des blés', 'Coturnix coturnix', 'prairie', '', '🐦', 'Petit oiseau rond qui vit caché dans les hautes herbes des prairies. On l''entend plus qu''on ne la voit.', 38, 83, 'sol', 5, true),
  ('Engoulevent d''Europe', 'Caprimulgus europaeus', 'prairie', '', '🐦', 'Oiseau nocturne au plumage de feuilles mortes, très difficile à voir le jour. Il chasse les papillons de nuit au crépuscule.', 25, 83, 'sol', 6, true),
  ('Perdrix', 'Perdix, Alectoris', 'prairie', '', '🐦', 'Oiseaux ronds qui vivent au sol et s''envolent par à-coups en cas de danger. On les trouve sur les pelouses et les landes. Déclinaisons : Perdrix grise des Pyrénées (Perdix perdix hispaniensis) : Perdrix au plumage plus sombre que celle de plaine ; Perdrix rouge (Alectoris rufa).', 78, 83, 'sol', 7, true),
  ('Pie-grièche écorcheur', 'Lanius collurio', 'prairie', '', '🐦', 'Petit oiseau prédateur qui empale parfois ses proies (insectes, lézards) sur des épines. Il vit dans les haies et les landes.', 55, 53, 'arbres', 5, true),
  ('Tariers', 'Saxicola', 'prairie', '', '🐦', 'Petits oiseaux qui se perchent bien en vue sur une tige ou un piquet pour guetter les insectes. Ils vivent dans les prairies, les landes et les pâturages. Déclinaisons : Tarier des prés (Saxicola rubetra) ; Tarier pâtre (Saxicola torquatus).', 17, 74, 'sol', 4, true),
  ('Vipères', 'Vipera', 'prairie', 'jusqu''à 3 000 m selon les espèces', '🐍', 'Serpents venimeux à pupille verticale et à tête triangulaire, mais très discrets. Ils fuient l''humain et ne mordent qu''en cas de menace. Déclinaisons : Vipère aspic (Vipera aspis, jusqu''à 3 000 m) : Vipère de 50 à 85 cm au museau retroussé, de couleur très variable (jaune, brun, gris ou noir) ; Vipère de Seoane (Vipera seoanei, jusqu''à 1 300 m, France) : Serpent de 40 à 50 cm à bande dorsale continue bordée de denticules foncés ; Vipère de Lataste (Vipera latastei).', 8, 83, 'sol', 9.5, true),
  ('Azurés, argus et cuivrés', 'Lycaenidae', 'prairie', '800 à 2 500 m selon les espèces', '🦋', 'Petits papillons aux couleurs vives (bleu, brun ou cuivre) qui butinent les fleurs des prairies et des pelouses. Déclinaisons : Azuré des soldanelles (Agriades pyrenaicus, 1 500 à 2 500 m) : Papillon de jour des pelouses de montagne ; Argus castillan (Aricia morronensis, 800 à 2 500 m) : Papillon de jour des pelouses de montagne ; Argus de la sanguinaire (Eumedonia eumedon, observé à 1 760 m, La Glère, Laruns) : Petit papillon bleu-brun des pelouses ; Cuivré de la bistorte (Lycaena helle deslandesi, 1 000 à 1 900 m) : Papillon des prairies et marécages à bistorte.', 33, 65, 'sol', 2, true),
  ('Bourdons, abeilles et fourmis', 'Hymenoptera', 'prairie', '650 à 2 800 m selon les espèces', '🐝', 'Insectes qui butinent les fleurs ou chassent d''autres insectes, certains en société. Beaucoup aident à la pollinisation des fleurs de montagne. Déclinaisons : Bourdon de Rondou (Bombus monticola rondoui, 1 800 à 2 800 m) : Bourdon des pelouses et landes d''altitude ; Lasioglosse reflets-bleus (Lasioglossum subfasciatum, jusqu''à 2 000 m) : Petite abeille des lieux chauds et fleuris ; Temnothorax de Conat (Temnothorax conatensis, 650 à 700 m) : Petite fourmi des pentes rocheuses sèches ; Tenthrède (Tenthredo crassa, 700 à 1 600 m) : Insecte des hautes herbes humides de montagne.', 34, 74, 'sol', 1.5, true),
  ('Damiers', 'Euphydryas, Melitaea', 'prairie', 'jusqu''à 2 500 m selon les espèces', '🦋', 'Papillons orange, noir et blanc en damier, qui volent près des fleurs des prairies et des pelouses. Déclinaisons : Damier de la succise (Euphydryas aurinia pyrenesdebilis, jusqu''à 2 500 m) : Papillon des pelouses, prairies et landes ; Damier noir des Pyrénées (Melitaea diamina vernetensis, jusqu''à 2 200 m) : Papillon de jour des pelouses de montagne.', 16, 65, 'sol', 2.5, true),
  ('Demi-deuil', 'Melanargia galathea leucomelas', 'prairie', 'à partir de 1 800 m', '🦋', 'Papillon de jour des pelouses de montagne. Statut : Endémique pyrénéen (liste du Parc national des Pyrénées).', 78, 74, 'sol', 2.5, true),
  ('Nacrés', 'Boloria', 'prairie', '1 500 à 3 100 m selon les espèces', '🦋', 'Papillons orange tachetés de noir, au revers des ailes nacré. Ils butinent les fleurs des prairies humides et des pelouses. Déclinaisons : Nacré de la bistorte (Boloria eunomia, 1 500 à 2 000 m) : Papillon des prairies humides et lisières marécageuses ; Nacré des renouées (sous-espèce pyrénéenne) (Boloria napaea pyreneorientalis, jusqu''à 1 100 m) : Papillon de jour des pelouses de montagne ; Nacré subalpin des Pyrénées (Boloria pales pyrenesmiscens, 1 600 à 3 100 m) : Papillon de jour des pelouses de montagne.', 26, 74, 'sol', 3, true),
  ('Papillons de nuit et zygènes', 'Heterocera', 'prairie', '300 à 2 900 m selon les espèces', '🦋', 'Papillons surtout nocturnes ; les zygènes volent de jour et ont des couleurs vives. L''isabelle est un grand papillon de nuit des pinèdes. Déclinaisons : Zygène des sommets (Zygaena exulans, 2 000 à 2 900 m) : Papillon de jour des pelouses alpines et des combes à neige ; Hercyne des airelles (Metaxmeste schrankiana, 1 500 à 2 500 m) : Petit papillon des pelouses et landines ; Ocnogyne ibérique (Ocnogyna zoraida hemigena, 300 à 1 500 m) : Papillon de nuit des landes et de la végétation basse ; Isabelle (Actias isabellae paradisea, 900 à 1 700 m) : Grand papillon de nuit des pinèdes.', 16, 83, 'sol', 2.5, true),
  ('Piérides', 'Pieris, Euchloe, Pontia', 'prairie', '400 à 2 500 m selon les espèces', '🦋', 'Papillons blancs ou jaunâtres, proches du papillon du chou, dont les chenilles mangent des plantes de la famille du chou. Déclinaisons : Piéride de l''æthionème (Pieris ergane, 700 à 1 900 m) : Papillon des landes rocailleuses ; Piéride de la roquette pyrénéenne (Euchloe simplonia oberthuri, 400 à 2 500 m) : Papillon de jour des pelouses de montagne ; Piéride du velar (Pontia callidice, observée à 2 350 m, Gavarnie) : Papillon blanc de haute montagne.', 67, 65, 'sol', 2.5, true)
) as v (nom, latin, milieu, altitude, icone, description, position_x, position_y, zone, taille, etiquette_seule)
where not exists (select 1 from public.especes e where e.nom = v.nom);

--    Aigle royal : ses aires sont entre 200 et 2 500 m d'altitude (fiche INPN de l'espèce)
update public.especes set altitude = 'Niche entre 200 et 2 500 m' where nom = 'Aigle royal' and altitude = '';

update public.especes e set altitude = v.altitude
from (values
  ('Barbeaux, vandoises et cousins', 'Jusqu''à 800 m'),
  ('Bergeronnettes', 'Jusqu''à 2 000 m selon les espèces'),
  ('Bouscarle de Cetti', 'Jusqu''à 600 m'),
  ('Canard colvert', 'Jusqu''à 1 800 m'),
  ('Chabots', 'Jusqu''à 1 500 m'),
  ('Chevalier guignette', 'Jusqu''à 1 500 m'),
  ('Écrevisses', 'Jusqu''à 1 000 m'),
  ('Gallinule poule-d''eau', 'Jusqu''à 1 000 m'),
  ('Grèbe castagneux', 'Jusqu''à 1 000 m'),
  ('Lamproie de Planer', 'Jusqu''à 1 000 m'),
  ('Loches', 'Jusqu''à 1 000 m'),
  ('Loutre d''Europe', 'Jusqu''à 1 300 m'),
  ('Martin-pêcheur d''Europe', 'Jusqu''à 1 000 m'),
  ('Petit Gravelot', 'Jusqu''à 1 000 m'),
  ('Poissons migrateurs', 'Jusqu''à 600 m'),
  ('Putois d''Europe', 'Jusqu''à 1 500 m'),
  ('Ragondin', 'Jusqu''à 600 m'),
  ('Rat musqué', 'Jusqu''à 600 m'),
  ('Tritons', 'Jusqu''à 2 000 m selon les espèces'),
  ('Truites et ombles', 'Jusqu''à 2 500 m'),
  ('Vairons', 'Jusqu''à 1 800 m'),
  ('Vison d''Amérique', 'Jusqu''à 600 m'),
  ('Aigles', '200 à 2 500 m selon les espèces'),
  ('Autour et épervier', 'Jusqu''à 2 000 m selon les espèces'),
  ('Bécasse des bois', 'Jusqu''à 1 800 m'),
  ('Blaireau européen', 'Jusqu''à 1 800 m'),
  ('Buses, busards et bondrées', 'Jusqu''à 2 000 m selon les espèces'),
  ('Chat forestier', 'Jusqu''à 1 800 m'),
  ('Chouettes', 'Jusqu''à 2 000 m selon les espèces'),
  ('Coucou gris', 'Jusqu''à 2 200 m'),
  ('Fauvettes', 'Jusqu''à 2 000 m selon les espèces'),
  ('Genette commune', 'Jusqu''à 1 000 m'),
  ('Grimpereaux', 'Jusqu''à 2 000 m selon les espèces'),
  ('Grives et merles', 'Jusqu''à 2 400 m selon les espèces'),
  ('Loir et lérot', 'Jusqu''à 1 800 m selon les espèces'),
  ('Loup gris', 'Jusqu''à 2 500 m'),
  ('Mésanges', 'Jusqu''à 2 200 m selon les espèces'),
  ('Musaraignes', 'Jusqu''à 2 500 m selon les espèces'),
  ('Noctules', 'Jusqu''à 1 500 m'),
  ('Orvet fragile', 'Jusqu''à 2 000 m'),
  ('Pinsons et cousins', 'Jusqu''à 2 400 m selon les espèces'),
  ('Pouillots', 'Jusqu''à 2 000 m selon les espèces'),
  ('Roitelets', 'Jusqu''à 2 200 m'),
  ('Rougegorge familier', 'Jusqu''à 2 200 m'),
  ('Rougequeues', 'Jusqu''à 2 800 m selon les espèces'),
  ('Salamandre tachetée', 'Jusqu''à 2 000 m'),
  ('Sanglier', 'Jusqu''à 2 200 m'),
  ('Sittelle torchepot', 'Jusqu''à 1 800 m'),
  ('Troglodyte mignon', 'Jusqu''à 2 500 m'),
  ('Accenteurs', 'Jusqu''à 3 000 m selon les espèces'),
  ('Autres chauves-souris', 'Jusqu''à 2 000 m selon les espèces'),
  ('Bouquetin ibérique', '1 500 à 2 800 m'),
  ('Chocards et craves', '1 700 à 2 500 m selon les espèces'),
  ('Hiboux et ducs', 'Jusqu''à 2 000 m selon les espèces'),
  ('Martinets', 'Jusqu''à 2 500 m selon les espèces'),
  ('Monticole de roche', '1 500 à 2 700 m'),
  ('Mouflon méditerranéen', '800 à 2 200 m'),
  ('Niverolle alpine', '1 700 à 3 000 m'),
  ('Pipits', 'Jusqu''à 2 800 m selon les espèces'),
  ('Traquet motteux', 'Jusqu''à 2 800 m'),
  ('Vautours', 'Jusqu''à 2 500 m selon les espèces'),
  ('Alouette des champs', 'Jusqu''à 2 400 m'),
  ('Belette d''Europe', 'Jusqu''à 2 400 m'),
  ('Bruants', 'Jusqu''à 2 400 m selon les espèces'),
  ('Caille des blés', 'Jusqu''à 1 800 m'),
  ('Campagnols', 'Jusqu''à 3 000 m selon les espèces'),
  ('Engoulevent d''Europe', 'Jusqu''à 1 500 m'),
  ('Lièvre d''Europe', 'Jusqu''à 1 800 m'),
  ('Perdrix', 'Jusqu''à 2 200 m selon les espèces'),
  ('Pie-grièche écorcheur', 'Jusqu''à 2 000 m'),
  ('Tariers', 'Jusqu''à 2 000 m selon les espèces'),
  ('Taupe d''Europe', 'Jusqu''à 2 200 m'),
  ('Corbeaux, corneilles et geais', 'Jusqu''à 2 500 m selon les espèces'),
  ('Couleuvres', 'Jusqu''à 1 600 m selon les espèces'),
  ('Crapauds', 'Jusqu''à 2 000 m selon les espèces'),
  ('Étourneau sansonnet', 'Jusqu''à 1 500 m'),
  ('Faisan de Colchide', 'Jusqu''à 800 m'),
  ('Faucons', 'Jusqu''à 2 500 m selon les espèces'),
  ('Gobemouche gris', 'Jusqu''à 1 800 m'),
  ('Hérisson d''Europe', 'Jusqu''à 1 500 m'),
  ('Hirondelles', 'Jusqu''à 2 500 m selon les espèces'),
  ('Huppe fasciée', 'Jusqu''à 1 200 m'),
  ('Hypolaïs polyglotte', 'Jusqu''à 800 m'),
  ('Lapin de garenne', 'Jusqu''à 1 000 m'),
  ('Léiothrix jaune', 'Jusqu''à 600 m'),
  ('Lézards', 'Jusqu''à 2 400 m selon les espèces'),
  ('Milan noir', 'Jusqu''à 1 200 m'),
  ('Moineaux', 'Jusqu''à 2 000 m selon les espèces'),
  ('Murins', 'Jusqu''à 1 800 m selon les espèces'),
  ('Oreillards', 'Jusqu''à 2 000 m selon les espèces'),
  ('Pigeons et tourterelles', 'Jusqu''à 2 000 m selon les espèces'),
  ('Pipistrelles', 'Jusqu''à 2 000 m selon les espèces'),
  ('Rainette méridionale', 'Jusqu''à 800 m'),
  ('Rhinolophes', 'Jusqu''à 1 600 m selon les espèces'),
  ('Rossignol philomèle', 'Jusqu''à 1 200 m'),
  ('Souris, mulots et rats', 'Jusqu''à 2 400 m selon les espèces'),
  ('Tarente de Maurétanie', 'Jusqu''à 500 m'),
  ('Torcol fourmilier', 'Jusqu''à 1 800 m')
) as v (nom, altitude)
where e.nom = v.nom and btrim(e.altitude) = '';

update public.especes set image = 'images/animaux/isard.webp', position_x = 23, position_y = 46, zone = 'sol', taille = 8
  where nom = 'Isard' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/gypaete-barbu.webp', position_x = 85, position_y = 19, zone = 'air', taille = 12
  where nom = 'Gypaète barbu' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/marmotte-des-alpes.webp', position_x = 58, position_y = 74, zone = 'sol', taille = 8.5
  where nom = 'Marmotte des Alpes' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/apollon.webp', position_x = 42, position_y = 70, zone = 'sol', taille = 3.5
  where nom = 'Apollon' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/ours-brun.webp', position_x = 12, position_y = 84, zone = 'sol', taille = 10
  where nom = 'Ours brun' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/grand-tetras.webp', position_x = 81, position_y = 82, zone = 'sol', taille = 6
  where nom = 'Grand tétras' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/desman-des-pyrenees.webp', position_x = 24, position_y = 78, zone = 'eau', taille = 8
  where nom = 'Desman des Pyrénées' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/calotriton-des-pyrenees.webp', position_x = 65, position_y = 60, zone = 'eau', taille = 6
  where nom = 'Calotriton des Pyrénées' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/chevreuil.webp', position_x = 32, position_y = 76, zone = 'sol', taille = 13
  where nom = 'Chevreuil' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/milan-royal.webp', position_x = 62, position_y = 34, zone = 'air', taille = 15.5
  where nom = 'Milan royal' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/aigle-royal.webp', position_x = 11, position_y = 19, zone = 'air', taille = 8.5
  where nom = 'Aigle royal' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/vautour-fauve.webp', position_x = 53, position_y = 17, zone = 'air', taille = 9
  where nom = 'Vautour fauve' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/cerf-elaphe.webp', position_x = 43, position_y = 84, zone = 'sol', taille = 11
  where nom = 'Cerf élaphe' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/hermine.webp', position_x = 45, position_y = 79, zone = 'sol', taille = 6.5
  where nom = 'Hermine' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/lagopede-alpin.webp', position_x = 91, position_y = 64, zone = 'sol', taille = 6
  where nom = 'Lagopède alpin' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/renard-roux.webp', position_x = 59, position_y = 66, zone = 'sol', taille = 10.5
  where nom = 'Renard roux' and image not like 'images/animaux/%';
update public.especes set image = 'images/animaux/cincle-plongeur.webp', position_x = 44, position_y = 68, zone = 'eau', taille = 6
  where nom = 'Cincle plongeur' and image not like 'images/animaux/%';
update public.especes set photo = 'images/photos/isard.webp', credit = 'Photo : Tamás Cserkész · CC BY 2.0 · Wikimedia Commons'
  where nom = 'Isard' and photo = '';
update public.especes set photo = 'images/photos/gypaete-barbu.webp', credit = 'Photo : Juan Carlos Noreña · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Gypaète barbu' and photo = '';
update public.especes set photo = 'images/photos/marmotte-des-alpes.webp', credit = 'Photo : Bernie · domaine public · Wikimedia Commons'
  where nom = 'Marmotte des Alpes' and photo = '';
update public.especes set photo = 'images/photos/apollon.webp', credit = 'Photo : Francescapalli · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Apollon' and photo = '';
update public.especes set photo = 'images/photos/ours-brun.webp', credit = 'Photo : Isiwal · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Ours brun' and photo = '';
update public.especes set photo = 'images/photos/grand-tetras.webp', credit = 'Photo : Simon Bailey · CC BY 2.0 · Wikimedia Commons'
  where nom = 'Grand tétras' and photo = '';
update public.especes set photo = 'images/photos/desman-des-pyrenees.webp', credit = 'Photo : David Perez · CC BY 3.0 · Wikimedia Commons'
  where nom = 'Desman des Pyrénées' and photo = '';
update public.especes set photo = 'images/photos/calotriton-des-pyrenees.webp', credit = 'Photo : DAGOR53 · CC BY-SA 3.0 · Wikimedia Commons'
  where nom = 'Calotriton des Pyrénées' and photo = '';
update public.especes set photo = 'images/photos/chevreuil.webp', credit = 'Photo : Kristian Pikner · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Chevreuil' and photo = '';
update public.especes set photo = 'images/photos/milan-royal.webp', credit = 'Photo : Charles J. Sharp · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Milan royal' and photo = '';
update public.especes set photo = 'images/photos/aigle-royal.webp', credit = 'Photo : Rocky · CC BY 2.0 · Wikimedia Commons'
  where nom = 'Aigle royal' and photo = '';
update public.especes set photo = 'images/photos/vautour-fauve.webp', credit = 'Photo : Pierre Dalous · CC BY-SA 3.0 · Wikimedia Commons'
  where nom = 'Vautour fauve' and photo = '';
update public.especes set photo = 'images/photos/cerf-elaphe.webp', credit = 'Photo : Luc Viatour · CC BY-SA 3.0 · Wikimedia Commons'
  where nom = 'Cerf élaphe' and photo = '';
update public.especes set photo = 'images/photos/hermine.webp', credit = 'Photo : Marton Berntsen · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Hermine' and photo = '';
update public.especes set photo = 'images/photos/lagopede-alpin.webp', credit = 'Photo : Böhringer Friedrich · CC BY-SA 2.5 · Wikimedia Commons'
  where nom = 'Lagopède alpin' and photo = '';
update public.especes set photo = 'images/photos/renard-roux.webp', credit = 'Photo : Artemy Voikhansky · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Renard roux' and photo = '';
update public.especes set photo = 'images/photos/cincle-plongeur.webp', credit = 'Photo : Alun Williams333 · CC BY-SA 4.0 · Wikimedia Commons'
  where nom = 'Cincle plongeur' and photo = '';

-- Vérification 
select nom, milieu, zone, taille, image, photo, position_x, position_y, etiquette_seule
from public.especes
where image like 'images/animaux/%'
order by milieu, nom;
