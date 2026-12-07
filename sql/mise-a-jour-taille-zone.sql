-- Met à jour les 16 animaux déjà faits : zone, taille, image détourée et photo de la fiche
-- On colle dans Supabase > SQL Editor puis Run, et on peut le relancer sans risque :
-- un animal est modifié seulement s'il a pas encore son image détourée, donc les réglages faits après sur le site sont gardés
-- Pour un nouvel animal : une ligne « update » dans la partie 3 (image) et une dans la partie 4 (photo)

-- 1. Deux nouvelles colonnes
--    zone   : "sol", "air", "arbres" ou "eau" (voir ZONES dans js/data.js)
--    taille : taille à l'écran en % de la largeur (voir TAILLE_PAR_DEFAUT dans js/data.js)
alter table public.especes add column if not exists zone text not null default 'sol';
alter table public.especes add column if not exists taille real not null default 8;

alter table public.especes drop constraint if exists especes_zone_check;
alter table public.especes add constraint especes_zone_check check (zone in ('sol', 'air', 'arbres', 'eau'));

alter table public.especes drop constraint if exists especes_taille_check;
alter table public.especes add constraint especes_taille_check check (taille between 1 and 40);

-- 2. Le champ image peut être : vide (emoji), un fichier du stockage "animaux", ou un chemin images/animaux/ du site
alter table public.especes drop constraint if exists especes_image_simple;
alter table public.especes add constraint especes_image_simple check (
  image = ''
  or image ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,99}$'
  or image ~ '^images/animaux/[A-Za-z0-9][A-Za-z0-9._-]{0,80}$'
);

-- La fiche montre une photo de l'animal dans la nature (colonne photo) avec son crédit (auteur et licence)
-- photo : vide, un fichier du stockage "animaux", ou un chemin images/photos/ du site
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

-- 3. Les animaux détourés : image, place, zone et taille
--    Une ligne par animal, toujours le même format
--    D'abord les 10 animaux de départ, puis aigle royal, vautour fauve, cerf élaphe, hermine, lagopède alpin et renard roux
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

-- 4. Les photos de la fiche et leur crédit
--    Une ligne par animal, toujours le même format (photos de Wikimedia Commons, auteur et licence dans le crédit)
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

-- 5. Vérification : on doit voir 16 lignes, chacune avec son image et sa photo
select nom, milieu, zone, taille, image, photo, position_x, position_y
from public.especes
where image like 'images/animaux/%'
order by milieu, nom;
