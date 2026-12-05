-- Base de données du bestiaire des Pyrénées (Supabase).
-- Coller tout le fichier dans SQL Editor puis cliquer sur Run. On peut le relancer sans risque.

-- ---------- Les animaux ----------
create table if not exists public.especes (
  id          uuid primary key default gen_random_uuid(),
  nom         text not null check (char_length(btrim(nom)) between 1 and 60),
  latin       text not null default '' check (char_length(latin) <= 80),
  milieu      text not null check (milieu in ('montagne', 'prairie', 'foret', 'cours-deau', 'vallee')),
  description text not null check (char_length(btrim(description)) between 1 and 1000),
  altitude    text not null default '' check (char_length(altitude) <= 40),
  icone       text not null default '🐾' check (char_length(icone) <= 8),
  image       text not null default '',   -- nom du fichier dans le stockage "animaux" (vide : emoji)
  position_x  real not null default 50 check (position_x between 0 and 100),
  position_y  real not null default 60 check (position_y between 0 and 100),
  cree_le     timestamptz not null default now()
);

-- ---------- Les comptes autorisés à modifier le bestiaire ----------
create table if not exists public.editeurs (
  id uuid primary key references auth.users (id) on delete cascade
);

alter table public.especes  enable row level security;
alter table public.editeurs enable row level security;   -- aucune règle : illisible depuis le site

-- Dit si la personne connectée fait partie de l'équipe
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

-- ---------- Règles : tout le monde lit, seule l'équipe écrit ----------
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

-- ---------- Stockage des images (3 Mo maximum par fichier) ----------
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
insert into public.especes (nom, latin, milieu, icone, position_x, position_y, description)
select * from (values
  ('Isard', 'Rupicapra pyrenaica', 'montagne', '🐐', 40, 72,
   'Cousin du chamois, l''isard est à l''aise sur les pentes rocheuses. Il se nourrit d''herbes et d''autres plantes.'),
  ('Gypaète barbu', 'Gypaetus barbatus', 'montagne', '🦅', 60, 30,
   'Ce grand vautour se nourrit surtout d''os. Il peut les laisser tomber sur des rochers pour les briser.'),
  ('Marmotte des Alpes', 'Marmota marmota', 'prairie', '🐿️', 58, 70,
   'Ce rongeur vit en famille dans des terriers et hiberne en hiver. Il a été réintroduit dans les Pyrénées.'),
  ('Apollon', 'Parnassius apollo', 'prairie', '🦋', 41, 52,
   'Grand papillon clair taché de noir, avec des ocelles rouges sur les ailes arrière. Il est protégé en France.'),
  ('Ours brun', 'Ursus arctos', 'foret', '🐻', 60, 66,
   'Grand omnivore qui mange surtout des végétaux. Sa population pyrénéenne a été renforcée par des réintroductions.'),
  ('Grand tétras', 'Tetrao urogallus', 'foret', '🐦', 40, 74,
   'Gros oiseau forestier. Au printemps, les mâles paradent et chantent pour attirer les femelles.'),
  ('Desman des Pyrénées', 'Galemys pyrenaicus', 'cours-deau', '🐭', 56, 78,
   'Petit mammifère semi-aquatique au long museau mobile. Il chasse des larves d''insectes dans les eaux claires.'),
  ('Calotriton des Pyrénées', 'Calotriton asper', 'cours-deau', '🦎', 43, 65,
   'Amphibien à la peau rugueuse qui vit dans les torrents et les lacs frais.'),
  ('Chevreuil', 'Capreolus capreolus', 'vallee', '🦌', 40, 60,
   'Petit cervidé discret des lisières et des prés. Les bois du mâle repoussent chaque année.'),
  ('Milan royal', 'Milvus milvus', 'vallee', '🪶', 62, 36,
   'Rapace reconnaissable à sa queue rousse profondément échancrée.')
) as depart (nom, latin, milieu, icone, position_x, position_y, description)
where not exists (select 1 from public.especes);

-- ---------- DERNIÈRE ÉTAPE : donner les droits à l'équipe ----------
-- 1. Créer les comptes dans Authentication > Users > Add user (cocher "Auto Confirm User").
-- 2. Remplacer les adresses ci-dessous, retirer les "--" et exécuter seulement ces lignes.
--
-- insert into public.editeurs (id)
--   select id from auth.users
--   where email in ('premier@exemple.com', 'deuxieme@exemple.com', 'troisieme@exemple.com')
--   on conflict do nothing;
