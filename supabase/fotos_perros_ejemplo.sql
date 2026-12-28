-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Fotos de Unsplash para los perros de ejemplo. Licencia gratuita: https://unsplash.com/license
-- Al meter perros reales, cambia `photo_urls` por sus propias fotos.

update public.dogs d set photo_urls = (select array_agg('https://images.unsplash.com/photo-' || p || '?w=1080&q=75&fm=jpg&fit=max' order by n) from unnest(v.ids) with ordinality as t(p, n))
from (values
('Bruno', array['1509463545580-61e747a6a12f', '1509046856099-5ca77b63600e', '1552408862-94b948ad4fb4']),
('Canela', array['1743339496936-a84f2721f580', '1774440052293-35434686075d']),
('Coco', array['1656869929510-216b4976f854', '1656869929507-2d06268e3b11', '1656869929504-6654c0585ad9']),
('Kira', array['1550268729-a30bcee78dca']),
('Lola', array['1767112724517-d68e27451358', '1612774412771-005ed8e861d2']),
('Luna', array['1657110605851-ebd3a5fcf650']),
('Max', array['1718789439216-91ee54c9d8e3', '1718789439140-d2c0e59c13b2']),
('Nala', array['1693674648156-86f36cdbc2f8']),
('Nieve', array['1634680687995-159e560f1de2', '1778641321399-7392f389578c']),
('Pipa', array['1597513942294-f7e2cc5986d6', '1597513299114-bfab8234a241']),
('Rocky', array['1621951714491-3cde56a9cadf', '1621951714307-0f9b8070a9b0']),
('Simba', array['1762686038608-3122bf094d45']),
('Thor', array['1688482308915-074d77e560ef', '1688482308921-76d1645cd15a']),
('Toby', array['1572566830488-069bcc7fbcec', '1581864727889-c065732c1088', '1554199818-e19a3e4c9bc6'])
) as v(name, ids)
where d.name = v.name and d.photo_urls = '{}';
