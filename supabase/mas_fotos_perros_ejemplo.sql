-- Ejecutado en Supabase el 01/01/2027. No hace falta volver a ejecutarlo.
-- Añade otra foto a perros de ejemplo que solo tenían una. Fotos de Unsplash: https://unsplash.com/license
-- Solo toca a los que siguen con su única foto de ejemplo.

update public.dogs d set photo_urls = d.photo_urls || (select array_agg('https://images.unsplash.com/photo-' || p || '?w=1080&q=75&fm=jpg&fit=max' order by n) from unnest(v.ids) with ordinality as t(p, n))
from (values
('Zeus', '1550973078-ce53733d6117', array['1590419690008-905895e8fe0d']),
('Greta', '1580467277788-c6e040296602', array['1579698374511-6017bd6db7f2', '1580056398839-bd618a22e1a0']),
('Boss', '1662855608435-13fc6858de04', array['1763411341800-61bbddda0771']),
('Choco', '1546826225-da57010ffbe4', array['1570670597227-6b01d32f37e8']),
('Trufa', '1650132392843-cb49902dfcf1', array['1681853134483-4b9801215145']),
('Kira', '1550268729-a30bcee78dca', array['1702116162137-359f18767cf6'])
) as v(name, current, ids)
where d.name = v.name and cardinality(d.photo_urls) = 1 and d.photo_urls[1] like '%' || v.current || '%';
