-- Ejecutado en Supabase el 28/12/2026. No hace falta volver a ejecutarlo.
-- Perros, paseadores, paseos, reseñas, visitas y publicaciones INVENTADOS para el refugio de prueba "Rescue Dogs".
-- Nadie puede entrar con estas cuentas: no tienen contraseña y sus emails (@demo.example.com) no existen.
-- Fotos de Unsplash. Licencia gratuita: https://unsplash.com/license
--
-- ANTES DE PUBLICAR LA APP, borra todo lo inventado:
--     delete from auth.users where email like '%@demo.example.com';
--     delete from public.dogs where shelter_id = (select id from public.shelters where profile_id = 'ed66374b-7abe-4dae-8e3e-210429011d5e') and id::text like 'f0000000-%';
--     delete from public.posts where user_id = 'ed66374b-7abe-4dae-8e3e-210429011d5e' and id::text like 'b0000000-%';

-- PARTE 1
begin;

create function pg_temp.i(k text, n integer) returns uuid language sql as $f$ select (k || '0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $f$;

create function pg_temp.r() returns uuid language sql as $f$ select id from public.shelters where profile_id = 'ed66374b-7abe-4dae-8e3e-210429011d5e' $f$;

create function pg_temp.img(p text[]) returns text[] language sql as $f$ select array_agg('https://images.unsplash.com/photo-' || x || '?w=1080&q=75&fm=jpg&fit=max' order by n) from unnest(p) with ordinality t(x, n) $f$;

create function pg_temp.u() returns table (n integer, f text, l text, city text, bio text, a text, pub boolean, c text) language sql as $f$ values (201, 'Sara', 'Belmonte', 'Murcia', 'Paseo antes de entrar a trabajar. El café, después.', '1716725651795-6a4d8294119a', true, '2026-09-19T14:23:00Z'),
(202, 'Rubén', 'Alarcón', 'Alcantarilla', 'Senderista. Si hay cuesta, mejor.', '1586022045497-31fcf76fa6cc', true, '2026-09-26T04:10:00Z'),
(203, 'Laura', 'Sánchez-Mora', 'Murcia', 'Estudio Enfermería y desestreso paseando perros.', '1763783196474-72efba88d196', true, '2026-09-17T13:07:00Z'),
(204, 'Miguel Ángel', 'Tovar', 'Molina de Segura', 'Padre de dos y paseador de muchos.', '1762368229295-81f2742fb8a5', true, '2026-09-11T11:00:00Z'),
(205, 'Inés', 'Carrillo', 'Santomera', 'Me dan ternura los perros mayores.', '1734884176271-03bccfdd1c81', true, '2026-09-24T01:19:00Z'),
(206, 'Adrián', 'Hernández', 'Murcia', 'Corro, y ellos corren más.', '1506748686214-e9df14d4d9d0', true, '2026-09-25T00:55:00Z'),
(207, 'Rosa', 'Pellicer', 'Beniel', 'Jubilada. Vengo martes y jueves sin falta.', '1614548629184-cbb5b053eff4', true, '2026-09-13T07:49:00Z'),
(208, 'Samir', 'Haddad', 'Murcia', 'Nuevo en la ciudad. La conozco paseando.', '1700705624942-df8e99f9c2d8', true, '2026-09-12T07:15:00Z'),
(209, 'Claudia', 'Ros', 'Las Torres de Cotillas', null, '1763718346538-30e0821dd14f', false, '2026-09-18T15:58:00Z'),
(210, 'Óscar', 'Valero', 'Cieza', 'Mi perra Nana me enseñó todo lo que sé.', '1674126278178-fe793c5e4d5c', true, '2026-09-23T06:45:00Z'),
(211, 'Emma', 'Lindqvist', 'Murcia', 'De Suecia a Murcia. Cambié la nieve por el sol y los galgos.', null, true, '2026-10-14T05:30:00Z'),
(212, 'Tomás', 'Guirao', 'Archena', 'Fines de semana y fiestas de guardar.', null, true, '2026-09-29T03:43:00Z'),
(213, 'Noelia', 'Zamora', 'Murcia', null, '1651959644957-b529dd953c5a', true, '2026-10-08T03:56:00Z'),
(214, 'Iván', 'Costa', 'Cartagena', 'Vengo desde Cartagena solo por Goliat.', '1727829890710-f9bc3c9576d3', false, '2026-09-18T01:13:00Z') $f$;

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) select '00000000-0000-0000-0000-000000000000', pg_temp.i('d', n), 'authenticated', 'authenticated', 'demo' || n || '@demo.example.com', '', '{"provider":"email","providers":["email"]}', jsonb_build_object('first_name', f, 'last_name', l), c::timestamptz, now(), '', '', '', '' from pg_temp.u();

update public.profiles p set city = u.city, bio = u.bio, avatar_path = 'https://images.unsplash.com/photo-' || u.a || '?w=300&h=300&q=75&fm=jpg&fit=crop', walks_public = u.pub, created_at = u.c::timestamptz from pg_temp.u() u where p.id = pg_temp.i('d', u.n);

update public.shelters set profile_image_url = coalesce(profile_image_url, (pg_temp.img(array['1675701917667-d654fa82e536']))[1]), banner_image_url = coalesce(banner_image_url, (pg_temp.img(array['1689585190323-19b28892fb16']))[1]) where id = pg_temp.r();

insert into public.dogs (id, shelter_id, name, breed, sex, birth_date, size, energy, coat, personality, description, walk_tips, photo_urls, status, status_note, operation_title, operation_cost) select pg_temp.i('f', v.n), pg_temp.r(), v.name, v.breed, v.sex, v.birth::date, v.size, v.energy, v.coat, string_to_array(v.pers, ','), v.d, v.t, pg_temp.img(string_to_array(v.p, ',')), v.st, v.note, v.op, v.cost::integer from (values (201, 'Brisa', 'Galgo', 'female', '2020-05-14', 'large', 'medium', 'grey', 'Elegante,Sensible,Tranquila', 'Llegó muy delgada al acabar la temporada de caza. Hoy duerme panza arriba y pide mimos con la pata.', 'Lleva abrigo si refresca y arnés, nunca collar: es muy rápida.', '1552649555-90b2d30db9c7', 'available', null, null, null),
(202, 'Choco', 'Labrador', 'male', '2018-09-03', 'large', 'low', 'brown', 'Noble,Paciente,Comilón', 'Un abuelo tranquilo que saluda a todo el que entra. Ideal para tu primer paseo.', 'Ritmo suave y sombra. No le des comida: ya se la busca él.', '1546826225-da57010ffbe4', 'available', null, null, null),
(203, 'Cacao', 'Labrador', 'male', '2026-09-20', 'medium', 'high', 'brown', 'Juguetón,Curioso,Trasto', 'El pequeño del refugio. Todo lo muerde y todo lo quiere conocer.', 'Podrá salir cuando termine sus vacunas.', '1614178730713-4badc749c333,1614178730802-3bc587daa090', 'not_walkable', 'Le falta la última vacuna. Podrá pasear en unas semanas.', null, null),
(204, 'Lara', 'Pastor alemán', 'female', '2019-11-28', 'large', 'medium', 'golden', 'Leal,Serena,Lista', 'Vivió seis años con una familia que ya no podía cuidarla. Se entera de todo.', 'Camina a tu lado sin tirar. Le gustan las rutas conocidas.', '1758107991218-2aef59132600,1758107991050-ceae2adca650', 'available', null, null, null),
(205, 'Rex', 'Pastor alemán', 'male', '2022-02-10', 'large', 'high', 'black', 'Protector,Activo,Obediente', 'Sabe sentarse, tumbarse y dar la pata. Siempre quiere aprender algo más.', 'Mejor con experiencia. Guarda distancia con otros machos.', '1649571069618-99a265749d5b,1649571068845-31e82992f2c3', 'available', null, null, null),
(206, 'Pirata', 'Jack Russell', 'male', '2021-07-06', 'small', 'high', 'white', 'Listo,Incansable,Bromista', 'Pequeño de tamaño, gigante de energía. Si pierdes un calcetín, lo tiene él.', 'Ojo con los gatos. Le encanta buscar premios entre la hierba.', '1779649576562-ad31dd48e0cb,1779649576566-81cdb810e433', 'available', null, null, null),
(207, 'Boss', 'Bulldog francés', 'male', '2021-03-22', 'small', 'low', 'black', 'Cabezota,Cariñoso,Tranquilo', 'Pone cara de enfado, pero es un pedazo de pan.', 'Paseos cortos y nunca con calor: le cuesta respirar.', '1662855608435-13fc6858de04', 'available', null, null, null),
(208, 'Lupe', 'Chihuahua', 'female', '2019-08-15', 'small', 'medium', 'golden', 'Valiente,Mimosa,Desconfiada', 'Tarda un poco en fiarse. Cuando lo hace, no se separa de ti.', 'Agáchate y deja que se acerque ella. Evita calles con mucho ruido.', '1608228028188-acdf9ebd3044,1607386176712-d8baeb6178a7', 'available', null, null, null),
(209, 'Frida', 'Teckel', 'female', '2022-10-30', 'small', 'medium', 'black', 'Curiosa,Tozuda,Divertida', 'Hace el pino por un premio. Literalmente.', 'Sin escaleras ni saltos: hay que cuidarle la espalda.', '1681917920001-d4934319da30,1681917938312-5fcb13615ace', 'available', null, null, null),
(210, 'Rita', 'Mestiza', 'female', '2023-01-18', 'medium', 'medium', 'white', 'Dulce,Atenta,Prudente', 'La encontraron en una carretera cerca de Fortuna. Es la más agradecida del refugio.', 'Le asustan los camiones. Mejor por caminos tranquilos.', '1698597296170-0161f572c6da', 'available', null, null, null),
(211, 'Morena', 'Mestiza', 'female', '2022-06-25', 'medium', 'high', 'black', 'Libre,Alegre,Veloz', 'Feliz entre la hierba alta. Si la ves correr, se te olvida el día.', 'Lleva la correa larga: disfruta mucho más.', '1689585190323-19b28892fb16,1689585190228-024644195607', 'available', null, null, null),
(212, 'Panda', 'Mestizo', 'male', '2020-12-12', 'large', 'medium', 'white', 'Bonachón,Tranquilo,Grandote', 'Cuarenta kilos de calma con la cabeza negra y el corazón enorme.', 'Tira poco, pero pesa mucho. Agárrate en las bajadas.', '1789734900336-ce59656c9f30,1789734900306-f504911d51a5', 'available', null, null, null),
(213, 'Kiko', 'Mestizo', 'male', '2016-04-09', 'medium', 'low', 'black', 'Sabio,Cariñoso,Hablador', 'Diez años y medio de historias. Te las cuenta todas ladrando bajito.', 'Volverá a pasear cuando le arreglen la boca.', '1724367269355-3fcfa12e99c1,1724367251777-e784720d9404', 'recovering', 'Le duelen varias muelas y espera su operación.', 'Limpieza y extracción de muelas', 160),
(214, 'Bandido', 'Mestizo', 'male', '2023-05-01', 'small', 'high', 'golden', 'Simpático,Coqueto,Rápido', 'Corre con las orejas al viento y sonríe en todas las fotos.', 'Cepíllalo un poco al volver: le encanta.', '1778640954562-fc98aef0c56c', 'available', null, null, null),
(215, 'Goliat', 'Cane corso', 'male', '2021-09-19', 'large', 'medium', 'grey', 'Fuerte,Noble,Babeante', 'Impone de lejos. De cerca solo quiere que le rasques la barriga.', 'Solo para personas acostumbradas a perros grandes.', '1696800037125-fa70f8524d1a,1696798875536-7d362b04eb8c', 'available', null, null, null),
(216, 'Arena', 'Mestiza', 'female', '2024-02-08', 'medium', 'medium', 'golden', 'Relajada,Curiosa,Tierna', 'Una oreja para arriba y otra para abajo. No hay dos como ella.', 'Se para a mirarlo todo. Ve sin prisa.', '1573828257838-2cab0d1c9f02', 'available', null, null, null),
(217, 'Vera', 'Mestiza', 'female', '2017-10-02', 'large', 'low', 'brown', 'Calmada,Cariñosa,Fuerte', 'Pasó tres años en una perrera. Aquí por fin tiene cama y nombre.', 'Necesita operarse antes de volver a pasear.', '1605124927156-6af0ab6c0499', 'recovering', 'Tiene displasia de cadera y espera su operación.', 'Operación de cadera', 600)) v(n, name, breed, sex, birth, size, energy, coat, pers, d, t, p, st, note, op, cost);

commit;

select (select count(*) from auth.users where email like 'demo2__@%') || ' usuarios, ' || (select count(*) from public.dogs where id::text like 'f0000000-%2__') || ' perros, contador ' || (select dogs_count from public.shelters where name = 'Rescue Dogs') as r;

-- PARTE 2
begin;

create function pg_temp.i(k text, n integer) returns uuid language sql as $f$ select (k || '0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $f$;

create function pg_temp.r() returns uuid language sql as $f$ select id from public.shelters where profile_id = 'ed66374b-7abe-4dae-8e3e-210429011d5e' $f$;

insert into public.walks (id, user_id, dog_id, shelter_id, status, started_at, ended_at, distance_m, points, route) select pg_temp.i('a', w.n), pg_temp.i('d', w.u), pg_temp.i('f', w.d), s.id, 'completed', w.st, w.st + w.m / 1.1 * interval '1 second', w.m, least(100, w.m / 100), (select jsonb_agg(jsonb_build_array(round((s.latitude + w.m / 6.7 * (r * sin(t + w.n) - r0 * sin(w.n)) / 111320)::numeric, 6), round((s.longitude + w.m / 6.7 * (r * cos(t + w.n) - r0 * cos(w.n)) / (111320 * cos(radians(s.latitude))))::numeric, 6)) order by k) from (select k, k * pi() / 12 as t, 1 + 0.13 * sin(2 * k * pi() / 12 + w.n) + 0.08 * sin(3 * k * pi() / 12 + 2 * w.n) as r, 1 + 0.13 * sin(w.n) + 0.08 * sin(2 * w.n) as r0 from generate_series(0, 24) k) x) from (select (200 + o)::integer n, split_part(x, ' ', 1)::integer u, split_part(x, ' ', 2)::integer d, split_part(x, ' ', 3)::integer m, '2026-09-14T00:00:00Z'::timestamptz + split_part(x, ' ', 4)::integer * interval '1 minute' as st from unnest(string_to_array('204 217 935 2460,208 216 2695 3375,207 213 969 4789,203 208 1944 11167,214 217 1572 12013,207 207 926 12119,209 209 1897 12598,208 212 2469 13548,201 210 2026 14003,208 206 4008 14882,214 215 2412 14946,210 214 3747 19305,205 207 1382 20659,206 211 4291 22135,207 213 1124 22149,202 211 4734 23530,205 209 2560 23603,203 208 1818 24062,207 216 2238 25512,204 206 4157 25530,212 209 2069 27883,212 216 2078 29307,206 209 1920 32751,214 215 2585 34248,206 217 1166 35001,208 216 2018 35100,207 212 2846 35631,201 209 2555 37068,210 204 2176 39958,213 216 2412 40916,201 206 5312 44313,207 213 1494 45730,213 205 4133 45756,211 212 2651 49530,204 210 2598 50846,207 217 1046 52364,210 211 4973 53720,201 207 1501 53869,201 204 2344 55166,205 202 1114 56648,211 215 2935 57187,205 211 4594 58696,210 216 2985 59491,211 205 4880 60087,11 208 1701 61028,209 209 2805 61075,203 208 2158 61532,202 211 3158 62994,5 202 1248 64433,213 208 1894 64481,203 206 5360 65281,211 211 4834 65895,207 213 1280 65936,206 211 4812 66828,206 208 3173 68779,5 207 1063 69677,208 207 1671 70138,208 213 1150 71205,207 209 3056 72520,201 212 2516 73008,202 216 2149 74045,206 211 2758 75537,205 210 2268 76825,201 210 2084 76898,202 205 4641 76906,9 212 3054 77282,211 207 1611 77291,201 210 2923 78334,202 214 2881 78474,206 211 4901 78776,203 202 1428 79907,214 215 2447 84091,211 202 1755 84121,3 208 2280 84157,210 216 3168 84460,202 211 4665 84513,206 201 2489 85500,207 207 949 85633,13 211 5177 85674,202 211 2661 88382,209 209 1981 88414,212 209 2907 88854,211 201 1930 89871,203 210 2504 89900,209 216 2301 89945,204 205 5302 91369,210 216 1721 91721,202 216 3209 93090,205 209 2693 94199,210 216 1713 94614,209 209 3117 95620,202 213 1699 95696,207 208 3267 96008,9 212 2094 99875,212 208 2594 100025,214 215 2438 100292,202 216 2554 101382,6 211 4769 101737,214 215 3050 104694,204 208 2217 105677,1 212 2365 105767,203 208 2817 106030,202 205 5242 107083,206 206 3101 107215,204 214 4120 107470,201 204 2765 108605,206 205 4255 108684,6 209 2414 108943,212 209 3245 110391,203 208 2039 111804,210 214 5311 112889,207 211 5042 112927,206 209 2567 113024,213 216 2063 113338,209 208 2523 114299,211 201 2732 115743,207 202 1111 116189,1 210 3243 118769,212 209 2083 120036,201 210 2043 120446,206 205 3681 121559,213 208 2686 124403,205 214 5235 124520,208 216 2009 125777,211 201 2895 125915,205 202 961 127307,3 210 2787 127323,210 210 2621 127726,208 216 2250 128706,214 209 2742 129116,203 209 2215 130297,205 209 2855 131532,208 212 3057 131682,201 204 2732 131756,206 211 3750 131965,207 207 1322 133179,11 209 3105 134529,208 207 1239 134635,214 215 2471 134852,206 201 3135 134935,203 208 2199 135865,207 214 3141 135937,205 202 1734 136020,211 201 3038 136293,212 209 2687 138954,204 214 4458 139211,201 209 2109 140348,213 208 2105 140627,203 208 2826 141722,6 214 4834 142134,201 204 1825 143112,204 214 3802 143273,211 207 1792 144581,1 215 2680 144581,214 215 1746 144664,11 215 2213 144954,203 208 2879 146084,207 207 1182 146413,208 216 2722 146444,13 201 3158 147376,3 206 3801 147835,208 207 1201 148870,204 210 2494 148927', ',')) with ordinality z(x, o)) w, public.shelters s where s.id = pg_temp.r();

do $f$ begin if exists (select 1 from public.walks a join public.walks b on a.id <> b.id and (a.user_id = b.user_id or a.dog_id = b.dog_id) and a.started_at < b.ended_at and a.ended_at > b.started_at where a.shelter_id = pg_temp.r()) then raise exception 'paseos a la vez'; end if; end $f$;

insert into public.point_donations (user_id, dog_id, points, created_at) select pg_temp.i('d', u), pg_temp.i('f', d), p, c::timestamptz from (values (207, 213, 40, '2026-11-26T17:05:00Z'),
(205, 213, 35, '2026-11-29T11:40:00Z'),
(203, 213, 25, '2026-12-03T19:15:00Z'),
(201, 213, 20, '2026-12-08T08:30:00Z'),
(208, 213, 15, '2026-12-14T20:02:00Z'),
(204, 213, 15, '2026-12-19T16:45:00Z'),
(213, 213, 10, '2026-12-24T12:20:00Z'),
(206, 217, 90, '2026-11-18T18:00:00Z'),
(202, 217, 80, '2026-11-24T19:10:00Z'),
(214, 217, 60, '2026-12-02T21:30:00Z'),
(211, 217, 55, '2026-12-09T17:20:00Z'),
(210, 217, 40, '2026-12-15T13:05:00Z'),
(207, 217, 30, '2026-12-18T10:00:00Z'),
(206, 217, 25, '2026-12-26T18:40:00Z'),
(211, 201, 30, '2026-12-12T17:00:00Z'),
(214, 215, 30, '2026-12-20T16:10:00Z'),
(208, 212, 20, '2026-12-22T18:00:00Z'),
(203, 208, 15, '2026-12-23T15:30:00Z'),
(205, 202, 25, '2026-12-25T11:00:00Z'),
(201, 210, 20, '2026-12-26T09:30:00Z'),
(204, 203, 15, '2026-12-26T20:15:00Z'),
(212, 212, 15, '2026-12-27T19:10:00Z')) v(u, d, p, c);

insert into public.dog_reviews (user_id, dog_id, rating, comment, created_at) select pg_temp.i('d', u), pg_temp.i('f', d), r, t, c::timestamptz from (values (211, 201, 4, 'Camina que parece que flota. Preciosa.', '2026-12-17T18:46:02Z'),
(13, 201, 5, 'Muy tranquila. Le puse el abrigo y encantada.', '2026-12-25T09:08:51Z'),
(205, 202, 4, 'El mejor para empezar. Un señor.', '2026-12-17T14:37:16Z'),
(211, 202, 4, 'Intentó robarme el bocadillo. Lo consiguió.', '2026-11-11T13:22:35Z'),
(5, 202, 5, 'Paseo lento y muy agradable.', '2026-10-28T21:13:55Z'),
(201, 204, 5, 'Va pegada a tu pierna, una maravilla.', '2026-12-22T12:27:39Z'),
(210, 204, 5, 'Se nota que es muy lista. Repetiré.', '2026-10-11T19:39:58Z'),
(206, 205, 5, 'Mucha fuerza, pero hace caso a la primera.', '2026-12-07T11:53:46Z'),
(204, 205, 5, 'Necesita correr. Volví reventado y feliz.', '2026-11-16T16:23:20Z'),
(208, 206, 5, 'Un terremoto con patas. Muy divertido.', '2026-09-24T10:31:44Z'),
(3, 206, 4, 'Se para en cada arbusto, pero es graciosísimo.', '2026-12-25T20:33:35Z'),
(211, 207, 5, 'Ronca hasta andando. Me lo llevaría a casa.', '2026-12-23T12:59:09Z'),
(5, 207, 5, 'Paseo cortito y muchas risas.', '2026-11-01T13:05:06Z'),
(206, 208, 5, 'Al principio no quería, luego se me subió encima.', '2026-10-31T22:19:05Z'),
(204, 208, 5, 'Es un amor. Hay que darle su tiempo.', '2026-11-26T11:29:35Z'),
(207, 209, 4, 'Cabezota como ella sola, y me encanta.', '2026-11-03T13:43:18Z'),
(214, 209, 5, 'Muy graciosa, todo el mundo la saluda.', '2026-12-12T17:52:33Z'),
(201, 210, 5, 'Súper buena. Se asustó con un camión, pero se calmó enseguida.', '2026-12-06T18:03:57Z'),
(204, 210, 5, 'Te mira todo el rato para ver si vas bien.', '2026-12-26T13:07:47Z'),
(210, 211, 5, 'Con la correa larga es otra perra. ¡Cómo corre!', '2026-10-21T11:59:21Z'),
(13, 211, 5, 'Energía infinita. Ideal si te gusta trotar.', '2026-11-12T17:27:26Z'),
(208, 212, 4, 'Un oso de peluche gigante.', '2026-12-14T14:12:19Z'),
(201, 212, 5, 'Todo calma. En las bajadas hay que agarrarse.', '2026-11-03T20:29:07Z'),
(208, 213, 5, 'Un abuelete adorable. Ojalá se recupere pronto.', '2026-11-02T13:06:25Z'),
(202, 213, 5, 'Me fue contando su vida todo el camino.', '2026-11-19T13:08:45Z'),
(202, 214, 4, 'Sale guapo en todas las fotos, el tío.', '2026-11-07T13:00:39Z'),
(210, 214, 5, 'Rápido y muy simpático con la gente.', '2026-12-01T11:42:28Z'),
(214, 215, 4, 'Impone, pero es un trozo de pan.', '2026-12-23T13:23:27Z'),
(1, 215, 4, 'Babas por todas partes. Merece la pena.', '2026-12-23T12:55:36Z'),
(213, 216, 5, 'Esas orejas... Paseo tranquilo y bonito.', '2026-12-01T21:35:15Z'),
(207, 216, 4, 'Se para a mirar hasta las hormigas.', '2026-10-01T20:15:55Z'),
(207, 217, 5, 'Muy cariñosa. Se cansa pronto, pobre.', '2026-10-20T13:53:51Z'),
(214, 217, 5, 'Ojalá la operen pronto, se lo merece.', '2026-09-22T10:04:49Z')) v(u, d, r, t, c);

insert into public.shelter_reviews (user_id, shelter_id, rating, comment, created_at) select pg_temp.i('d', u), pg_temp.r(), r, t, c::timestamptz from (values (201, 5, 'Te explican todo antes de salir y los perros están cuidadísimos.', '2026-12-22T10:40:39Z'),
(202, 5, 'Buen sitio para salir hacia el campo. Trato de diez.', '2026-11-27T11:04:25Z'),
(203, 5, 'Fui sin experiencia y me ayudaron con todo.', '2026-12-24T12:30:37Z'),
(204, 4, 'Muy buena gente. Los sábados hay un poco de espera.', '2026-12-26T11:48:47Z'),
(205, 5, 'Se nota que quieren a los perros mayores tanto como a los cachorros.', '2026-12-17T12:31:16Z'),
(207, 5, 'Voy dos veces por semana. Ya es mi segunda casa.', '2026-12-24T17:37:55Z'),
(208, 5, 'Gracias a ellos conozco media Murcia.', '2026-12-26T10:36:12Z'),
(210, 4, 'Instalaciones sencillas, pero limpias y con mucho cariño.', '2026-12-11T18:35:43Z'),
(211, 5, 'Cuidan muy bien a los galgos. Gracias por salvarlos.', '2026-12-23T11:19:09Z'),
(212, 4, 'Aparcar es complicado, lo demás genial.', '2026-12-19T13:46:43Z'),
(214, 5, 'Me emparejaron con Goliat y acertaron.', '2026-12-23T12:44:27Z'),
(6, 4, 'Perros con mucha energía, justo lo que buscaba.', '2026-12-21T19:13:15Z'),
(11, 5, 'Paraíso para una fotógrafa de perros.', '2026-12-23T17:38:32Z')) v(u, r, t, c);

insert into public.user_follows (follower_id, following_id) select pg_temp.i('d', a), pg_temp.i('d', b) from (select n from generate_series(1, 14) n union select n from generate_series(201, 214) n) x(a), (select n from generate_series(1, 14) n union select n from generate_series(201, 214) n) y(b) where a <> b and (a > 200 or b > 200) and (a * 5 + b * 3) % 11 < 4;

insert into public.shelter_follows (user_id, shelter_id) select pg_temp.i('d', u), pg_temp.r() from (select n from generate_series(201, 214) n union select unnest(array[1, 3, 6, 9, 11, 13])) x(u);

insert into public.shelter_visits (user_id, shelter_id, dog_id, starts_at, ends_at, note, status, answer, created_at) select pg_temp.i('d', u), pg_temp.r(), pg_temp.i('f', d), a::timestamptz, b::timestamptz, t, s, r, c::timestamptz from (values (207, 202, '2026-12-29T16:00:00Z', '2026-12-29T17:00:00Z', 'Como todos los martes. Llevo su manta.', 'accepted', '¡Te esperamos, Rosa!', '2026-12-25T13:00:00Z'),
(201, 204, '2026-12-30T08:00:00Z', '2026-12-30T09:00:00Z', 'Voy antes del trabajo, sobre las nueve.', 'pending', null, '2026-12-27T20:21:00Z'),
(206, 211, '2026-12-30T10:00:00Z', '2026-12-30T12:00:00Z', '¿Podemos hacer una ruta larga?', 'pending', null, '2026-12-27T20:26:00Z'),
(214, 215, '2027-01-02T09:00:00Z', '2027-01-02T11:00:00Z', 'Vengo desde Cartagena, por si podéis confirmarme pronto.', 'pending', null, '2026-12-27T20:34:00Z'),
(212, 212, '2027-01-02T10:00:00Z', '2027-01-02T11:00:00Z', 'Voy con mi sobrina de doce años.', 'accepted', 'Perfecto. Panda es ideal para ella.', '2026-12-27T20:32:00Z'),
(211, 201, '2027-01-03T11:00:00Z', '2027-01-03T12:00:00Z', null, 'pending', null, '2026-12-27T20:31:00Z'),
(204, null, '2027-01-03T09:00:00Z', '2027-01-03T11:00:00Z', 'Somos cuatro. ¿Qué perro nos recomendáis?', 'pending', null, '2026-12-27T20:24:00Z'),
(208, 216, '2026-12-31T15:00:00Z', '2026-12-31T16:00:00Z', 'Me gustaría despedir el año con ella.', 'rejected', 'Ese día cerramos a mediodía. ¿Te va bien el día 2?', '2026-12-27T12:00:00Z'),
(203, 208, '2026-12-22T16:00:00Z', '2026-12-22T17:00:00Z', 'Le llevo premios blanditos.', 'accepted', 'Genial, le encantan.', '2026-12-17T13:00:00Z'),
(210, 216, '2026-12-19T10:00:00Z', '2026-12-19T11:00:00Z', null, 'accepted', null, '2026-12-16T07:00:00Z'),
(202, 205, '2026-12-26T08:00:00Z', '2026-12-26T10:00:00Z', 'Subiremos al monte.', 'cancelled', null, '2026-12-22T05:00:00Z')) v(u, d, a, b, t, s, r, c);

update public.dogs d set walks_count = (select count(*) from public.walks x where x.dog_id = d.id and x.status = 'completed'), last_walk_at = (select max(x.ended_at) from public.walks x where x.dog_id = d.id and x.status = 'completed'), points_received = (select coalesce(sum(x.points), 0) from public.point_donations x where x.dog_id = d.id), operation_raised = case when d.operation_cost is null then 0 else (select coalesce(sum(x.points), 0) from public.point_donations x where x.dog_id = d.id) end where d.shelter_id = pg_temp.r();

commit;

select json_build_object('paseos', count(*), 'usuarios', count(distinct user_id), 'futuro', count(*) filter (where ended_at > now()), 'op', (select json_agg(name || ' ' || operation_raised || '/' || operation_cost) from public.dogs where operation_cost is not null and id::text like 'f0000000-%2__'), 'visitas', (select count(*) from public.shelter_visits where user_id::text like 'd0000000-%')) as r from public.walks where id::text like 'a0000000-%' and right(id::text, 3)::integer > 200;

-- PARTE 3
begin;

create function pg_temp.i(k text, n integer) returns uuid language sql as $f$ select (k || '0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $f$;

create function pg_temp.r() returns uuid language sql as $f$ select id from public.shelters where profile_id = 'ed66374b-7abe-4dae-8e3e-210429011d5e' $f$;

alter table public.posts disable trigger prepare_post;

insert into public.posts (id, user_id, title, description, photo_paths, walk_id, dog_id, shelter_id, distance_m, duration_s, route, created_at) select pg_temp.i('b', v.n), w.user_id, v.t, v.x, d.photo_urls, w.id, w.dog_id, w.shelter_id, w.distance_m, extract(epoch from w.ended_at - w.started_at)::integer, w.route, v.c::timestamptz from (values (201, 335, 'Morena vuela', 'He mirado el reloj y no me lo creía. Ella, como si nada.', '2026-12-14T16:42:49Z'),
(202, 358, 'Paseo corto, siesta larga', 'Boss ha decidido que ya estaba bien a la segunda esquina. Yo también.', '2026-12-24T17:30:55Z'),
(203, 344, 'Los galgos también se merecen un sofá', 'Brisa llegó con miedo a todo. Hoy ha saludado a tres personas ella sola.', '2026-12-17T17:43:02Z'),
(204, 333, 'Conociendo Murcia con Panda', 'Llevo dos meses en la ciudad y él ya me la ha enseñado entera.', '2026-12-14T12:23:19Z'),
(205, 357, 'Lupe se ha dormido en mis brazos', 'Hace un mes no dejaba que me acercara. Hoy, esto.', '2026-12-24T12:08:37Z'),
(206, 303, 'Rex, compañero de ruta', 'Se ha portado de lujo toda la subida. Ha aprendido a esperar en los cruces.', '2026-11-27T10:23:25Z'),
(207, 355, 'Una hora de coche por este grandullón', 'Y la haría mil veces más. Aviso: llevad toalla para las babas.', '2026-12-23T12:49:27Z'),
(208, 320, 'Buenos días con Rita', 'Empezar así el día debería ser obligatorio.', '2026-12-06T17:16:57Z'),
(209, 352, 'Modelo profesional', 'Mis hijos querían hacerle una foto. Se han traído cuarenta.', '2026-12-22T13:53:36Z'),
(210, 343, 'Choco no tiene prisa', 'Y qué gusto ir a su paso. Hemos saludado a todo el barrio.', '2026-12-17T12:55:16Z'),
(211, 290, 'La chica de las orejas desparejadas', 'Una escucha para delante y la otra para atrás. No se le escapa nada.', '2026-11-18T18:34:57Z'),
(212, 345, 'Frida contra las hojas secas', 'Ha ganado Frida. Por goleada.', '2026-12-19T12:56:43Z')) v(n, w, t, x, c) join public.walks w on w.id = pg_temp.i('a', v.w) join public.dogs d on d.id = w.dog_id;

insert into public.posts (id, user_id, title, description, photo_paths, created_at) select pg_temp.i('b', v.n), 'ed66374b-7abe-4dae-8e3e-210429011d5e', v.t, v.x, (select array_agg(d.photo_urls[1] order by d.id) from public.dogs d where d.shelter_id = pg_temp.r() and d.name = any (string_to_array(v.g, ','))), v.c::timestamptz from (values (221, '¡Kiko ya tiene su operación pagada!', 'Entre todos habéis llegado al 100 %. Le arreglaremos la boca y podrá volver a pasear. Gracias, de corazón.', 'Kiko', '2026-12-24T13:00:00Z'),
(222, 'Vera necesita un empujón', 'Tiene displasia de cadera y le duele al andar. Ya vamos por más de la mitad de su operación. Cada punto cuenta.', 'Vera', '2026-12-19T09:30:00Z'),
(223, 'Os presentamos a Cacao', 'Tiene tres meses y muchas ganas de morderlo todo. En cuanto acabe sus vacunas podréis pasearlo.', 'Cacao', '2026-12-16T11:15:00Z'),
(224, 'Cómo pasear a un galgo', 'Arnés siempre, correa bien sujeta y abrigo si hace frío. Brisa os lo agradecerá.', 'Brisa', '2026-12-10T16:00:00Z'),
(225, 'Buscamos manos para enero', 'Lara, Rex y Panda necesitan paseos entre semana. Proponed vuestra visita desde la app y os esperamos.', 'Lara,Rex,Panda', '2026-12-27T10:45:00Z')) v(n, t, x, g, c);

alter table public.posts enable trigger prepare_post;

insert into public.post_likes (post_id, user_id) select p.id, pg_temp.i('d', u) from (select id, user_id, right(id::text, 3)::integer n from public.posts where id in (select pg_temp.i('b', n) from generate_series(201, 225) n)) p, (select n from generate_series(1, 14) n union select n from generate_series(201, 214) n) x(u) where p.user_id <> pg_temp.i('d', u) and (p.n * 5 + u * 11) % 17 < case when p.n > 220 then 13 else 5 + p.n * 7 % 7 end;

insert into public.post_comments (post_id, user_id, body, created_at) select p.id, pg_temp.i('d', v.u), v.b, p.created_at + (12 + row_number() over (partition by v.p order by v.k) * 23) * interval '1 minute' from (values (1, 201, 202, 'Yo la he sacado una vez y tardé dos días en recuperarme.'),
(2, 201, 6, '¡Tengo que probar!'),
(3, 202, 205, 'Ese perro sabe vivir.'),
(4, 203, 210, 'Me ha emocionado. Qué bonito trabajo hacéis con ella.'),
(5, 203, 201, '¡Vamos, Brisa!'),
(6, 203, 9, 'Qué elegancia de perra.'),
(7, 204, 204, 'Bienvenido, Samir. Si queréis, un día os acompañamos.'),
(8, 204, 208, '¡Hecho! Panda dice que sí.'),
(9, 205, 213, 'A mí todavía me ladra, jajaja.'),
(10, 205, 203, 'Dale tiempo y unas salchichas.'),
(11, 206, 206, 'Qué máquina. ¿Por dónde subisteis?'),
(12, 206, 202, 'Por el camino del monte, sin asfalto.'),
(13, 207, 11, 'Quiero hacerle fotos con las babas al viento.'),
(14, 208, 207, 'Yo coincidí con vosotras. Iba tan contenta.'),
(15, 209, 209, 'Envíame alguna para el fondo de pantalla.'),
(16, 210, 207, 'Mi Choquito.'),
(17, 211, 213, 'Es la mejor. No hay más preguntas.'),
(18, 212, 203, 'Me la imagino perfectamente.'),
(19, 221, 205, '¡Qué alegría! Ya echaba de menos sus charlas.'),
(20, 221, 207, 'He llorado un poquito. Gracias a todos.'),
(21, 221, 203, '¡Ánimo, abuelete!'),
(22, 222, 206, 'Acabo de donar lo que tenía. ¡Vamos, Vera!'),
(23, 222, 214, 'Cuando camine la semana que viene, dono más.'),
(24, 222, 11, 'Voy a contárselo a mis amigos.'),
(25, 223, 204, 'Mis hijos ya están haciendo cola.'),
(26, 223, 208, 'Esa cara tiene mucho peligro.'),
(27, 224, 211, 'Y paciencia con las escaleras, que no las conocen.'),
(28, 225, 201, 'Yo puedo los miércoles a primera hora.'),
(29, 225, 212, 'Me apunto el primer sábado de enero.')) v(k, p, u, b) join public.posts p on p.id = pg_temp.i('b', v.p);

commit;

select json_build_object('posts', count(*), 'sin_foto', count(*) filter (where photo_paths = '{}' or array_position(photo_paths, null) is not null), 'ruta', count(*) filter (where jsonb_array_length(route) = 25), 'futuro', count(*) filter (where created_at > now()), 'likes', (select count(*) from public.post_likes where right(post_id::text, 3)::text ~ '^2' and post_id::text like 'b0000000-%'), 'com', (select count(*) from public.post_comments where post_id::text ~ '^b0000000-.*2..$'), 'trigger', (select tgenabled from pg_trigger where tgname = 'prepare_post')) as r from public.posts where id::text ~ '^b0000000-.*2..$';
