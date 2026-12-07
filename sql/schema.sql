-- Toute la base du bestiaire (Supabase) : tables, droits d'accès, stockage des images et animaux de départ
-- On colle tout dans SQL Editor puis Run, et on peut le relancer sans risque
-- Si la table existe déjà sans les colonnes zone/taille/photo, lancer plutôt sql/mise-a-jour-taille-zone.sql

-- ---------- Table des animaux ----------
create table if not exists public.especes (
  id          uuid primary key default gen_random_uuid(),
  nom         text not null check (char_length(btrim(nom)) between 1 and 60),
  latin       text not null default '' check (char_length(latin) <= 80),
  milieu      text not null check (milieu in ('montagne', 'prairie', 'foret', 'cours-deau', 'vallee')),
  description text not null check (char_length(btrim(description)) between 1 and 1000),
  altitude    text not null default '' check (char_length(altitude) <= 40),
  icone       text not null default '🐾' check (char_length(icone) <= 8),
  image       text not null default '',   -- fichier du stockage "animaux", ou chemin "images/..." du site (vide : emoji)
  photo       text not null default '',   -- photo de l'animal dans son milieu (fiche) : même règle que image
  credit      text not null default '' check (char_length(credit) <= 200),  -- auteur et licence de la photo
  position_x  real not null default 50 check (position_x between 0 and 100),
  position_y  real not null default 60 check (position_y between 0 and 100),
  zone        text not null default 'sol' check (zone in ('sol', 'air', 'arbres', 'eau')),  -- où l'animal vit
  taille      real not null default 8 check (taille between 1 and 40),  -- taille à l'écran, en % de la largeur
  cree_le     timestamptz not null default now()
);

-- Le champ image peut être : vide (emoji), un fichier du stockage "animaux", ou un chemin images/animaux/ du site
alter table public.especes drop constraint if exists especes_image_simple;
alter table public.especes add constraint especes_image_simple check (
  image = ''
  or image ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,99}$'
  or image ~ '^images/animaux/[A-Za-z0-9][A-Za-z0-9._-]{0,80}$'
);

-- Pareil pour la photo, avec le dossier images/photos/
alter table public.especes drop constraint if exists especes_photo_simple;
alter table public.especes add constraint especes_photo_simple check (
  photo = ''
  or photo ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,99}$'
  or photo ~ '^images/photos/[A-Za-z0-9][A-Za-z0-9._-]{0,80}$'
);

-- ---------- Les comptes qui ont le droit de modifier (l'équipe) ----------
create table if not exists public.editeurs (
  id uuid primary key references auth.users (id) on delete cascade
);

alter table public.especes  enable row level security;
alter table public.editeurs enable row level security;   -- aucune règle : illisible depuis le site

-- Dit si la personne connectée est dans l'équipe
create or replace function public.est_editeur()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.editeurs where id = (select auth.uid()));
$$;

-- ---------- Droits d'accès (obligatoires sur les projets Supabase récents) ----------
revoke all on public.especes, public.editeurs from anon, authenticated;
grant select on public.especes to anon, authenticated;
grant insert, update, delete on public.especes to authenticated;
grant execute on function public.est_editeur() to anon, authenticated;

-- ---------- Règles : tout le monde peut lire, seule l'équipe peut écrire ----------
drop policy if exists especes_lecture on public.especes;
create policy especes_lecture on public.especes
  for select to anon, authenticated using (true);

drop policy if exists especes_ajout on public.especes;
create policy especes_ajout on public.especes
  for insert to authenticated with check ((select public.est_editeur()));

drop policy if exists especes_modification on public.especes;
create policy especes_modification on public.especes
  for update to authenticated
  using ((select public.est_editeur())) with check ((select public.est_editeur()));

drop policy if exists especes_suppression on public.especes;
create policy especes_suppression on public.especes
  for delete to authenticated using ((select public.est_editeur()));

-- ---------- Stockage des images (3 Mo max par fichier) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('animaux', 'animaux', true, 3145728, array['image/png', 'image/jpeg', 'image/webp'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists animaux_lecture_equipe on storage.objects;
create policy animaux_lecture_equipe on storage.objects
  for select to authenticated using (bucket_id = 'animaux' and (select public.est_editeur()));

drop policy if exists animaux_ajout on storage.objects;
create policy animaux_ajout on storage.objects
  for insert to authenticated with check (bucket_id = 'animaux' and (select public.est_editeur()));

drop policy if exists animaux_suppression on storage.objects;
create policy animaux_suppression on storage.objects
  for delete to authenticated using (bucket_id = 'animaux' and (select public.est_editeur()));

-- ---------- Les 10 animaux de départ (ajoutés seulement si la table est vide) ----------
-- Leurs images sont dans le site (images/animaux/ et images/photos/)
insert into public.especes (nom, latin, milieu, icone, image, photo, credit, position_x, position_y, zone, taille, description)
select * from (values
  ('Isard', 'Rupicapra pyrenaica', 'montagne', '🐐', 'images/animaux/isard.webp', 'images/photos/isard.webp', 'Photo : Tamás Cserkész · CC BY 2.0 · Wikimedia Commons', 24, 62, 'sol', 13,
   'Cousin du chamois, l''isard est à l''aise sur les pentes rocheuses. Il se nourrit d''herbes et d''autres plantes.'),
  ('Gypaète barbu', 'Gypaetus barbatus', 'montagne', '🦅', 'images/animaux/gypaete-barbu.webp', 'images/photos/gypaete-barbu.webp', 'Photo : Juan Carlos Noreña · CC BY-SA 4.0 · Wikimedia Commons', 66, 26, 'air', 20,
   'Ce grand vautour se nourrit surtout d''os. Il peut les laisser tomber sur des rochers pour les briser.'),
  ('Marmotte des Alpes', 'Marmota marmota', 'prairie', '🐿️', 'images/animaux/marmotte-des-alpes.webp', 'images/photos/marmotte-des-alpes.webp', 'Photo : Bernie · domaine public · Wikimedia Commons', 58, 74, 'sol', 8.5,
   'Ce rongeur vit en famille dans des terriers et hiberne en hiver. Il a été réintroduit dans les Pyrénées.'),
  ('Apollon', 'Parnassius apollo', 'prairie', '🦋', 'images/animaux/apollon.webp', 'images/photos/apollon.webp', 'Photo : Francescapalli · CC BY-SA 4.0 · Wikimedia Commons', 42, 70, 'sol', 3.5,
   'Grand papillon clair taché de noir, avec des ocelles rouges sur les ailes arrière. Il est protégé en France.'),
  ('Ours brun', 'Ursus arctos', 'foret', '🐻', 'images/animaux/ours-brun.webp', 'images/photos/ours-brun.webp', 'Photo : Isiwal · CC BY-SA 4.0 · Wikimedia Commons', 34, 76, 'sol', 16,
   'Grand omnivore qui mange surtout des végétaux. Sa population pyrénéenne a été renforcée par des réintroductions.'),
  ('Grand tétras', 'Tetrao urogallus', 'foret', '🐦', 'images/animaux/grand-tetras.webp', 'images/photos/grand-tetras.webp', 'Photo : Simon Bailey · CC BY 2.0 · Wikimedia Commons', 70, 78, 'sol', 11,
   'Gros oiseau forestier. Au printemps, les mâles paradent et chantent pour attirer les femelles.'),
  ('Desman des Pyrénées', 'Galemys pyrenaicus', 'cours-deau', '🐭', 'images/animaux/desman-des-pyrenees.webp', 'images/photos/desman-des-pyrenees.webp', 'Photo : David Perez · CC BY 3.0 · Wikimedia Commons', 24, 78, 'eau', 8,
   'Petit mammifère semi-aquatique au long museau mobile. Il chasse des larves d''insectes dans les eaux claires.'),
  ('Calotriton des Pyrénées', 'Calotriton asper', 'cours-deau', '🦎', 'images/animaux/calotriton-des-pyrenees.webp', 'images/photos/calotriton-des-pyrenees.webp', 'Photo : DAGOR53 · CC BY-SA 3.0 · Wikimedia Commons', 46, 63, 'eau', 6,
   'Amphibien à la peau rugueuse qui vit dans les torrents et les lacs frais.'),
  ('Chevreuil', 'Capreolus capreolus', 'vallee', '🦌', 'images/animaux/chevreuil.webp', 'images/photos/chevreuil.webp', 'Photo : Kristian Pikner · CC BY-SA 4.0 · Wikimedia Commons', 32, 76, 'sol', 13,
   'Petit cervidé discret des lisières et des prés. Les bois du mâle repoussent chaque année.'),
  ('Milan royal', 'Milvus milvus', 'vallee', '🪶', 'images/animaux/milan-royal.webp', 'images/photos/milan-royal.webp', 'Photo : Charles J. Sharp · CC BY-SA 4.0 · Wikimedia Commons', 62, 34, 'air', 15.5,
   'Rapace reconnaissable à sa queue rousse profondément échancrée.')
) as depart (nom, latin, milieu, icone, image, photo, credit, position_x, position_y, zone, taille, description)
where not exists (select 1 from public.especes);

-- ---------- DERNIÈRE ÉTAPE : donner les droits à l'équipe ----------
-- 1. Créer les comptes dans Authentication > Users > Add user (cocher "Auto Confirm User")
-- 2. Mettre les vraies adresses ci-dessous, enlever les "--" et lancer seulement ces lignes
--
-- insert into public.editeurs (id)
--   select id from auth.users
--   where email in ('premier@exemple.com', 'deuxieme@exemple.com', 'troisieme@exemple.com')
--   on conflict do nothing;
