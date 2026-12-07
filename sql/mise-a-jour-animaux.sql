-- Mise à jour des animaux (Supabase > SQL Editor) : ajoute les espèces qui manquent, met à jour les descriptions et remplit les altitudes vides
-- On garde les images, la place sur le site, les crédits « Photo : ... » en fin de description et les altitudes déjà remplies
-- On peut le relancer, ça fait pas de doublons

-- ---------- 1. Nouveaux animaux (ajoutés seulement s'ils existent pas déjà) ----------

insert into public.especes (nom, latin, milieu, icone, position_x, position_y, altitude, description)
select * from (values
  ('Aigle royal', 'Aquila chrysaetos', 'montagne', '🦅', 42, 30, '',
   'Grand rapace de 3 à 6,5 kg pour 1,90 à 2,20 m d''envergure. Actif le jour, il chasse notamment des marmottes et de jeunes isards au-dessus des hauts pâturages. Les couples restent fidèles à leur territoire, près des falaises.'),
  ('Vautour fauve', 'Gyps fulvus', 'montagne', '🦅', 49, 49, '',
   'Rapace de 6 à 11 kg dont l''envergure atteint environ 2,60 m. Ce charognard se nourrit d''animaux morts. Il vit en colonies sur les falaises et dans les gorges, et plusieurs oiseaux se rassemblent autour d''une carcasse.'),
  ('Hermine', 'Mustela erminea', 'montagne', '🐾', 49, 76, '',
   'Petit carnivore de 150 à 350 g, long d''environ 25 cm sans la queue. L''hermine vit seule dans les éboulis et les murets de pierre sèche, et chasse de jour comme de nuit. En hiver, elle devient blanche mais garde le bout de la queue noir.'),
  ('Lagopède alpin', 'Lagopus muta', 'montagne', '🐦', 60, 72, 'Au-dessus de 2 000 m',
   'Oiseau d''environ 35 cm pour moins de 500 g. Il vit seul ou en petits groupes sur les crêtes et les éboulis, et se nourrit de végétaux. Brun en été, il devient blanc en hiver pour se confondre avec la neige. C''est une espèce protégée depuis 2026.'),
  ('Cerf élaphe', 'Cervus elaphus', 'foret', '🦌', 43, 50, '',
   'Ce grand cervidé mesure 1,20 à 1,50 m au garrot et peut atteindre 200 kg. Herbivore actif au crépuscule, il vit en forêt et en lisière. Mâles et femelles vivent à part en dehors de la reproduction. De mi-septembre à mi-octobre, on entend le brame.'),
  ('Renard roux', 'Vulpes vulpes', 'vallee', '🦊', 59, 66, '',
   'Ce cousin du chien pèse 5 à 8 kg pour 60 à 90 cm, sans compter la queue. Omnivore et solitaire, il sort surtout au crépuscule et la nuit. On le rencontre presque partout, des forêts jusqu''aux abords des villages.')
) as nouveau (nom, latin, milieu, icone, position_x, position_y, altitude, description)
where not exists (
  select 1 from public.especes e
  where lower(e.latin) = lower(nouveau.latin) or lower(e.nom) = lower(nouveau.nom)
);

-- ---------- 2. Descriptions (le crédit photo déjà collé est gardé) ----------

update public.especes as e
set description = v.texte || coalesce(' ' || substring(e.description from '(?i)Photo[^:]{0,3}:.*$'), '')
from (values
  ('Rupicapra pyrenaica', 'Isard',
   'Cousin du chamois, l''isard pèse environ 24 à 40 kg pour près de 70 cm au garrot. Actif le jour, il broute sur les hauts pâturages et les vires rocheuses. Il vit en hardes, tandis que les vieux mâles restent souvent seuls. Il n''hiberne pas.'),
  ('Gypaetus barbatus', 'Gypaète barbu',
   'Ce grand rapace de 5 à 7 kg atteint environ 2,80 m d''envergure. Il se nourrit surtout d''os, qu''il lâche sur les rochers pour les briser. Les couples restent toute l''année près de leurs falaises. Longtemps persécuté, il a failli disparaître.'),
  ('Marmota marmota', 'Marmotte des Alpes',
   'Ce rongeur de 40 à 60 cm pèse entre 2,5 et 8 kg. Herbivore et active le jour, la marmotte vit en famille dans les prairies d''altitude et hiberne d''octobre à avril. « Marmotte des Alpes » est le nom de son espèce : disparue des Pyrénées à la préhistoire, elle y a été réintroduite à partir de 1948 avec des animaux venus des Alpes.'),
  ('Ursus arctos', 'Ours brun',
   'Cet omnivore d''environ 150 à 250 kg peut mesurer près de 2 m debout. Solitaire, il vit dans les forêts tranquilles, sort surtout au crépuscule et la nuit, et hiberne de décembre à mars. Au moins 108 ours ont été détectés dans les Pyrénées en 2025. Il évite l''homme et se laisse très rarement voir.'),
  ('Tetrao urogallus', 'Grand tétras',
   'Le mâle de ce gros oiseau peut atteindre 5 kg pour environ 1 m de long. Discret et solitaire, il vit dans les vieilles forêts d''altitude et mange surtout des végétaux. Au printemps, les mâles paradent et chantent. Rare et sensible au dérangement, c''est une espèce protégée depuis 2026.'),
  ('Galemys pyrenaicus', 'Desman des Pyrénées',
   'Petit mammifère semi-aquatique, parent de la taupe, au museau en forme de trompe. Il chasse surtout la nuit des larves et d''autres invertébrés dans les ruisseaux froids et clairs. On ne le trouve que dans les Pyrénées et le nord-ouest de la péninsule Ibérique. Menacé, il est très difficile à observer.'),
  ('Capreolus capreolus', 'Chevreuil',
   'Petit cervidé d''environ 20 à 25 kg, surtout actif au crépuscule. Herbivore, il fréquente les lisières et les clairières, seul ou en petits groupes. Les bois du mâle repoussent chaque année.'),
  ('Aquila chrysaetos', 'Aigle royal',
   'Grand rapace de 3 à 6,5 kg pour 1,90 à 2,20 m d''envergure. Actif le jour, il chasse notamment des marmottes et de jeunes isards au-dessus des hauts pâturages. Les couples restent fidèles à leur territoire, près des falaises.'),
  ('Gyps fulvus', 'Vautour fauve',
   'Rapace de 6 à 11 kg dont l''envergure atteint environ 2,60 m. Ce charognard se nourrit d''animaux morts. Il vit en colonies sur les falaises et dans les gorges, et plusieurs oiseaux se rassemblent autour d''une carcasse.'),
  ('Mustela erminea', 'Hermine',
   'Petit carnivore de 150 à 350 g, long d''environ 25 cm sans la queue. L''hermine vit seule dans les éboulis et les murets de pierre sèche, et chasse de jour comme de nuit. En hiver, elle devient blanche mais garde le bout de la queue noir.'),
  ('Lagopus muta', 'Lagopède alpin',
   'Oiseau d''environ 35 cm pour moins de 500 g. Il vit seul ou en petits groupes sur les crêtes et les éboulis, et se nourrit de végétaux. Brun en été, il devient blanc en hiver pour se confondre avec la neige. C''est une espèce protégée depuis 2026.'),
  ('Cervus elaphus', 'Cerf élaphe',
   'Ce grand cervidé mesure 1,20 à 1,50 m au garrot et peut atteindre 200 kg. Herbivore actif au crépuscule, il vit en forêt et en lisière. Mâles et femelles vivent à part en dehors de la reproduction. De mi-septembre à mi-octobre, on entend le brame.'),
  ('Vulpes vulpes', 'Renard roux',
   'Ce cousin du chien pèse 5 à 8 kg pour 60 à 90 cm, sans compter la queue. Omnivore et solitaire, il sort surtout au crépuscule et la nuit. On le rencontre presque partout, des forêts jusqu''aux abords des villages.')
) as v (latin, nom, texte)
where lower(e.latin) = lower(v.latin) or lower(e.nom) = lower(v.nom);

-- ---------- 3. Altitudes (seulement celles qui sont vides) ----------

update public.especes as e set altitude = v.altitude
from (values
  ('Rupicapra pyrenaica', 'Isard', '1 000 à 2 800 m'),
  ('Gypaetus barbatus', 'Gypaète barbu', 'Niche entre 900 et 2 550 m'),
  ('Marmota marmota', 'Marmotte des Alpes', '1 500 à 2 500 m'),
  ('Ursus arctos', 'Ours brun', 'Surtout 1 300 à 1 800 m'),
  ('Tetrao urogallus', 'Grand tétras', '900 à 2 400 m'),
  ('Galemys pyrenaicus', 'Desman des Pyrénées', 'Jusqu''à 2 700 m'),
  ('Capreolus capreolus', 'Chevreuil', 'Jusqu''à 2 000 m'),
  ('Parnassius apollo', 'Apollon', 'Surtout 500 à 2 500 m'),
  ('Calotriton asper', 'Calotriton des Pyrénées', 'Jusqu''à 2 400 m'),
  ('Milvus milvus', 'Milan royal', 'Niche surtout sous 1 000 m'),
  ('Aquila chrysaetos', 'Aigle royal', 'Niche entre 200 et 2 500 m'),
  ('Gyps fulvus', 'Vautour fauve', 'Niche entre 200 et 1 600 m'),
  ('Mustela erminea', 'Hermine', 'Surtout 1 000 à 3 000 m'),
  ('Lagopus muta', 'Lagopède alpin', 'Au-dessus de 2 000 m'),
  ('Cervus elaphus', 'Cerf élaphe', 'Jusqu''à 2 300 m'),
  ('Vulpes vulpes', 'Renard roux', 'Jusqu''à 2 500 m')
) as v (latin, nom, altitude)
where (lower(e.latin) = lower(v.latin) or lower(e.nom) = lower(v.nom))
  and e.altitude in ('', 'À compléter');

-- ---------- Vérification : la liste complète ----------
select nom, milieu, altitude, image, description from public.especes order by milieu, nom;