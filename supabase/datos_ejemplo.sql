-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Personas, refugios, perros, paseos, reseñas y publicaciones INVENTADOS para probar la app.
-- Nadie puede entrar con estas cuentas: no tienen contraseña y sus emails (@demo.example.com) no existen.
-- Fotos de Unsplash. Licencia gratuita: https://unsplash.com/license
--
-- ANTES DE PUBLICAR LA APP, borra todo lo inventado. Al borrar las cuentas se va también lo que cuelga de ellas:
--     delete from auth.users where email like '%@demo.example.com';
-- Después ejecuta el `update public.dogs` de la parte 2 para recalcular los contadores de los demás perros.

-- PARTE 1
begin;

create function pg_temp.i(k text, n integer) returns uuid language sql as $f$ select (k || '0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $f$;

create function pg_temp.img(p text[]) returns text[] language sql as $f$ select array_agg('https://images.unsplash.com/photo-' || x || '?w=1080&q=75&fm=jpg&fit=max' order by n) from unnest(p) with ordinality t(x, n) $f$;

create temporary table u (n integer, f text, l text, city text, bio text, a text, pub boolean) on commit drop;

insert into u values (1, 'Lucía', 'Martínez', 'Murcia', 'Paseo por las mañanas antes de clase. Fan de los mestizos.', '1625481725655-bfe65d0b2f8c', true),
(2, 'Carlos', 'Vera', 'Cartagena', 'Corredor de domingos y paseador entre semana.', null, true),
(3, 'Marta', 'Soler', 'Murcia', 'Maestra. Siempre llevo premios en el bolsillo.', '1503256207526-0d5d80fa2f47', true),
(4, 'Javier', 'Ibáñez', 'Molina de Segura', 'Aprendiendo a ir al ritmo de los perros mayores.', null, false),
(5, 'Elena', 'Cánovas', 'Lorca', 'Veterinaria en prácticas.', '1535909339361-ef56e179d637', true),
(6, 'Pablo', 'Nicolás', 'Murcia', 'Rutas largas y perros con mucha energía.', '1563889362352-b0492c224f62', true),
(7, 'Nerea', 'Gil', 'San Javier', 'Playa, sol y perros.', null, true),
(8, 'Andrés', 'Moreno', 'Alcantarilla', 'Me apunté por un amigo y ya no hay quien me pare.', null, false),
(9, 'Carmen', 'Rosique', 'Cartagena', 'Jubilada con mucho tiempo y muchas ganas.', '1526440847959-4e38e7f00b04', true),
(10, 'Hugo', 'Pardo', 'Caravaca de la Cruz', 'Montaña y perros grandes.', null, true),
(11, 'Irene', 'Lozano', 'Murcia', 'Fotógrafa aficionada. Mis modelos son de cuatro patas.', '1601525449158-4910e736c19c', true),
(12, 'Diego', 'Cerezo', 'Lorca', null, null, false),
(13, 'Paula', 'Meseguer', 'Molina de Segura', 'Paseo con mi hija los fines de semana.', null, true),
(14, 'Álvaro', 'Rubio', 'San Javier', 'Buscando compañero de cuatro patas.', null, true),
(101, 'Huellas del Sur', 'Refugio', 'Lorca', null, null, false),
(102, 'Costa Canina', 'Refugio', 'San Javier', null, null, false),
(103, 'Colitas de la Sierra', 'Refugio', 'Caravaca de la Cruz', null, null, false);

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) select '00000000-0000-0000-0000-000000000000', pg_temp.i('d', n), 'authenticated', 'authenticated', 'demo' || n || '@demo.example.com', '', '{"provider":"email","providers":["email"]}', jsonb_build_object('first_name', f, 'last_name', l), '2026-07-01T10:00:00Z'::timestamptz + n % 100 * interval '9 days', now(), '', '', '', '' from u;

update public.profiles p set city = u.city, bio = u.bio, avatar_path = 'https://images.unsplash.com/photo-' || u.a || '?w=300&h=300&q=75&fm=jpg&fit=crop', walks_public = u.pub, created_at = '2026-07-01T10:00:00Z'::timestamptz + u.n % 100 * interval '9 days', role = case when u.n > 100 then 'shelter' else 'user' end::public.user_role from u where p.id = pg_temp.i('d', u.n);

insert into public.shelters (id, profile_id, name, city, address, latitude, longitude, profile_image_url, banner_image_url, description) select pg_temp.i('e', v.n), pg_temp.i('d', 100 + v.n), v.s, v.c, v.a, v.la, v.lo, (pg_temp.img(array[v.p]))[1], (pg_temp.img(array[v.p]))[1], v.d from (values (1, 'Huellas del Sur', 'Lorca', 'Camino de la Rambla 12', 37.6712, -1.7017, '1594004844563-536a03a6e532', 'Refugio familiar con patios amplios. Cuidamos sobre todo de perros mayores y de perros que necesitan una operación.'),
(2, 'Costa Canina', 'San Javier', 'Calle del Faro 5', 37.8060, -0.8370, '1558947530-cbcf6e9aeeae', 'A diez minutos de la playa. Nuestros perros adoran los paseos junto al mar.'),
(3, 'Colitas de la Sierra', 'Caravaca de la Cruz', 'Paraje de las Fuentes 3', 38.1070, -1.8600, '1675701917791-debd2d61cc4a', 'Refugio de montaña rodeado de senderos. Ideal para paseos largos.')) v(n, s, c, a, la, lo, p, d);

insert into public.dogs (id, shelter_id, name, breed, sex, birth_date, size, energy, coat, personality, description, walk_tips, photo_urls, status, status_note, operation_title, operation_cost) select pg_temp.i('f', v.n), pg_temp.i('e', v.s), v.name, v.breed, v.sex, v.birth::date, v.size, v.energy, v.coat, string_to_array(v.pers, ','), v.d, v.t, pg_temp.img(string_to_array(v.p, ',')), case when v.note is null then 'available' else 'recovering' end, v.note, v.op, v.cost from (values (1, 3, 'Duna', 'Border collie', 'female', '2022-04-11', 'medium', 'high', 'black', 'Lista,Juguetona,Atenta', 'Aprende un truco nuevo cada semana. Necesita moverse y pensar.', 'Lleva una pelota: es su premio favorito.', '1503256207526-0d5d80fa2f47,1779261346525-47aed8bf72a0', null, null, null::integer),
(2, 2, 'Bimba', 'Cocker spaniel', 'female', '2025-09-02', 'medium', 'medium', 'golden', 'Dulce,Curiosa,Mimosa', 'Todavía es muy joven y todo le llama la atención.', 'Paseos tranquilos y con muchas paradas para oler.', '1762445333028-f3388852bb40,1762445332835-2e41fe3bcc22', null, null, null),
(3, 3, 'Zeus', 'Husky siberiano', 'male', '2021-01-20', 'large', 'high', 'grey', 'Aventurero,Hablador,Fuerte', 'Le encanta el frío y contarte su día con aullidos.', 'Tira al principio. Mejor si sales a primera hora.', '1550973078-ce53733d6117', null, null, null),
(4, 2, 'Tango', 'Bóxer', 'male', '2023-06-15', 'large', 'high', 'brown', 'Alegre,Cariñoso,Payaso', 'Saluda a todo el mundo como si os conocierais de siempre.', 'Evita las horas de calor: se cansa rápido.', '1762080109478-2e1cd33a1582,1765403595009-0c198f9f2162', null, null, null),
(5, 2, 'Chispa', 'Pomerania', 'female', '2020-10-08', 'small', 'medium', 'golden', 'Valiente,Presumida,Alegre', 'Pequeña, pero se cree la jefa del refugio.', 'Con media hora tiene de sobra.', '1690985211290-208bc862142b,1690985210626-885a2b0ba5ce,1690985210992-3a5f9e1aaaaf', null, null, null),
(6, 3, 'Dominó', 'Dálmata', 'male', '2022-12-01', 'large', 'high', 'white', 'Elegante,Activo,Sociable', 'Un atleta con lunares que se lleva bien con todos.', 'Disfruta mucho si alternas paseo y trote.', '1626435872665-2e39a0614b4e,1626435872652-674a80247929', null, null, null),
(7, 1, 'Churro', 'Carlino', 'male', '2019-05-23', 'small', 'low', 'golden', 'Tranquilo,Glotón,Cariñoso', 'Experto en siestas. Ronca, pero se le perdona todo.', 'Paseos cortos cuando se recupere.', '1767175416253-9fd884a070d4,1783780339726-0ef844c9d413', 'Respira con dificultad y espera su operación.', 'Operación para respirar mejor', 250),
(8, 1, 'Greta', 'Schnauzer', 'female', '2017-03-30', 'medium', 'medium', 'grey', 'Noble,Observadora,Leal', 'Una señora con barba y mucho carácter.', 'Avísala con la voz antes de tocarla: ve poquito.', '1580467277788-c6e040296602', null, 'Operación de cataratas', 180),
(9, 1, 'Noa', 'American Staffordshire', 'female', '2021-08-17', 'large', 'medium', 'brown', 'Fiel,Sonriente,Mimosa', 'Su sonrisa conquista a todo el que entra por la puerta.', 'Podrá volver a pasear después de su operación.', '1504610836619-43e2346fb2b8', 'Tiene una lesión en la rodilla y espera su operación.', 'Operación de rodilla', 200),
(10, 3, 'Sombra', 'Mestiza', 'female', '2023-11-05', 'medium', 'high', 'black', 'Tímida,Dulce,Rápida', 'Al principio guarda las distancias. A los diez minutos no se separa de ti.', 'Deja que sea ella quien se acerque.', '1646065514337-b147cd7aeb49,1646065514308-443c93ef56d1', null, null, null),
(11, 2, 'Trufa', 'Yorkshire', 'female', '2018-07-19', 'small', 'medium', 'brown', 'Despierta,Cariñosa,Coqueta', 'Le gusta ir en brazos casi tanto como pasear.', 'Lleva agua: se para a beber a menudo.', '1650132392843-cb49902dfcf1', null, null, null),
(12, 3, 'Argos', 'Pastor belga malinois', 'male', '2020-02-14', 'large', 'high', 'golden', 'Obediente,Protector,Incansable', 'Muy inteligente y con ganas de trabajar en equipo.', 'Mejor con paseadores que tengan experiencia.', '1697881884856-b9f030fe3991,1603724121245-661e39b69a14', null, null, null)) v(n, s, name, breed, sex, birth, size, energy, coat, pers, d, t, p, note, op, cost);

commit;

select (select count(*) from profiles)::text || ' perfiles, ' || (select count(*) from shelters) || ' refugios, ' || (select count(*) from dogs) || ' perros' as r;

-- PARTE 2
begin;

create function pg_temp.i(k text, n integer) returns uuid language sql as $f$ select (k || '0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $f$;

insert into public.walks (id, user_id, dog_id, shelter_id, status, started_at, ended_at, distance_m, points, route) select pg_temp.i('a', w.n), pg_temp.i('d', w.u), d.id, s.id, 'completed', w.st, w.st + w.m / 1.1 * interval '1 second', w.m, least(100, w.m / 100), case when w.n <= 14 then (select jsonb_agg(jsonb_build_array(round((s.latitude + w.m / 6.7 * (r * sin(t + w.n) - r0 * sin(w.n)) / 111320)::numeric, 6), round((s.longitude + w.m / 6.7 * (r * cos(t + w.n) - r0 * cos(w.n)) / (111320 * cos(radians(s.latitude))))::numeric, 6)) order by k) from (select k, k * pi() / 12 as t, 1 + 0.13 * sin(2 * k * pi() / 12 + w.n) + 0.08 * sin(3 * k * pi() / 12 + 2 * w.n) as r, 1 + 0.13 * sin(w.n) + 0.08 * sin(2 * w.n) as r0 from generate_series(0, 24) k) x) end from (select v.n, v.u, v.dog, (v.km * 1000)::integer + v.n * 37 % 90 as m, '2026-12-27T00:00:00Z'::timestamptz - v.days * interval '1 day' + v.h * interval '1 hour' + v.n * 13 % 60 * interval '1 minute' as st from (values (1, 1, 'Dominó', 1, 16, 3.1),
(2, 7, 'Chispa', 1, 11, 1.4),
(3, 6, 'Zeus', 2, 8, 4.6),
(4, 11, 'Sombra', 3, 15, 2.3),
(5, 3, 'Lola', 4, 16, 2.0),
(6, 9, 'Trufa', 5, 11, 1.1),
(7, 2, 'Bruno', 6, 17, 1.6),
(8, 10, 'Argos', 8, 9, 5.2),
(9, 5, 'Greta', 9, 16, 1.8),
(10, 13, 'Pipa', 10, 10, 2.4),
(11, 14, 'Tango', 12, 16, 2.7),
(12, 1, 'Toby', 14, 8, 2.2),
(13, 6, 'Duna', 16, 9, 4.1),
(14, 3, 'Coco', 20, 16, 1.5)) v(n, u, dog, days, h, km) union all select 14 + (u - 1) * 3 + k, u, (array['Luna', 'Max', 'Simba', 'Nala', 'Canela', 'Lola', 'Coco', 'Toby', 'Pipa', 'Bruno', 'Duna', 'Bimba', 'Zeus', 'Tango', 'Chispa', 'Dominó', 'Greta', 'Sombra', 'Trufa', 'Argos'])[1 + (u * 7 + k * 5) % 20], (1200 + (u * 13 + k * 17) % 34 * 100), '2026-12-24T00:00:00Z'::timestamptz - (u * 5 + k * 11) % 35 * interval '1 day' + (8 + (u * 3 + k * 4) % 9) * interval '1 hour' + (u * 7 + k * 13) % 60 * interval '1 minute' from generate_series(1, 14) u, generate_series(1, 3) k) w join public.dogs d on d.name = w.dog join public.shelters s on s.id = d.shelter_id;

insert into public.point_donations (user_id, dog_id, points, created_at) select pg_temp.i('d', g.u), d.id, v.p, '2026-12-26T18:00:00Z'::timestamptz - g.u * interval '3 hours' from (values ('Noa', 1, 6, 20),
('Greta', 5, 14, 18),
('Churro', 1, 3, 15),
('Luna', 8, 9, 10),
('Sombra', 11, 11, 20),
('Bruno', 12, 12, 15)) v(dog, a, b, p) cross join lateral generate_series(v.a, v.b) g(u) join public.dogs d on d.name = v.dog;

do $f$ begin if exists (select 1 from public.point_donations x where x.user_id::text like 'd0000000-%' group by x.user_id having sum(x.points) > (select sum(w.points) from public.walks w where w.user_id = x.user_id)) then raise exception 'saldo negativo'; end if; end $f$;

insert into public.dog_reviews (user_id, dog_id, rating, comment, created_at) select w.user_id, w.dog_id, case when count(*) over () > 0 and row_number() over (order by w.user_id, w.dog_id) % 4 = 0 then 4 else 5 end, (array['Un encanto de principio a fin.', 'Repetiré seguro, se porta de maravilla.', 'Me ha alegrado la tarde.', 'Muy buen paseo, aunque se distrae con todo.', 'No quería que acabara el paseo.', 'Al principio tira un poco, pero luego va genial.'])[1 + (row_number() over (order by w.user_id, w.dog_id) % 6)::integer], w.t + interval '20 minutes' from (select user_id, dog_id, max(ended_at) t from public.walks where user_id::text like 'd0000000-%' group by 1, 2) w where hashtext(w.user_id::text || w.dog_id::text) % 3 <> 0;

insert into public.shelter_reviews (user_id, shelter_id, rating, comment, created_at) select pg_temp.i('d', u), s.id, (array[5, 4, 5, 5, 3, 4, 5])[1 + (u * 3 + s.n * 2) % 7], (array['Te explican todo muy bien antes de salir.', 'Los perros están muy bien cuidados.', 'Gente encantadora. Se nota que les importan los animales.', 'Fácil de encontrar y con sitio para aparcar.', 'Buen ambiente y muchos perros con ganas de pasear.'])[1 + (u + s.n * 2) % 5], '2026-12-26T12:00:00Z'::timestamptz - (u * 7 + s.n * 5) % 60 * interval '1 day' from (select id, row_number() over (order by name)::integer n from public.shelters) s, generate_series(1, 14) u where (u * 7 + s.n * 3) % 10 < 4;

insert into public.user_follows (follower_id, following_id) select pg_temp.i('d', a), pg_temp.i('d', b) from generate_series(1, 14) a, generate_series(1, 14) b where a <> b and (a * 5 + b * 3) % 7 < 3;

update public.dogs d set walks_count = (select count(*) from public.walks x where x.dog_id = d.id and x.status = 'completed'), last_walk_at = (select max(x.ended_at) from public.walks x where x.dog_id = d.id and x.status = 'completed'), points_received = (select coalesce(sum(x.points), 0) from public.point_donations x where x.dog_id = d.id), operation_raised = case when d.operation_cost is null then 0 else (select coalesce(sum(x.points), 0) from public.point_donations x where x.dog_id = d.id) end where d.id is not null;

commit;

select json_build_object('paseos', (select count(*) from walks), 'rp', (select count(*) from dog_reviews), 'rr', (select count(*) from shelter_reviews), 'sig', (select count(*) from user_follows), 'op', (select json_agg(name || ' ' || operation_raised || '/' || operation_cost) from dogs where operation_cost is not null), 'luna', (select walks_count || ' ' || points_received from dogs where name = 'Luna')) as r;

-- PARTE 3
begin;

create function pg_temp.i(k text, n integer) returns uuid language sql as $f$ select (k || '0000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $f$;

alter table public.posts disable trigger prepare_post;

insert into public.posts (id, user_id, title, description, photo_paths, walk_id, dog_id, shelter_id, distance_m, duration_s, route, created_at) select pg_temp.i('b', v.n), w.user_id, v.t, v.x, d.photo_urls, w.id, w.dog_id, w.shelter_id, w.distance_m, extract(epoch from w.ended_at - w.started_at)::integer, w.route, w.ended_at + interval '25 minutes' from (values (1, '¡Menudo ritmo lleva Dominó!', 'Tres kilómetros y todavía quería más. Yo he vuelto con agujetas y él con una sonrisa.'),
(2, 'Paseo junto al mar', 'Chispa ha ladrado a todas las olas. Han ganado las olas.'),
(3, 'Madrugar con Zeus merece la pena', 'Hacía dos grados y él estaba encantado. Yo, un poco menos.'),
(4, 'Sombra ya confía en mí', 'El primer día no se dejaba tocar. Hoy me ha dado la pata al despedirnos.'),
(5, 'La mejor compañera para desconectar', 'Después de una semana larga, un paseo con Lola lo arregla todo.'),
(6, 'Trufa y sus veinte paradas', 'Hemos tardado más en oler que en andar, y tan contentas.'),
(7, 'Bruno, el rey del barrio', 'No hemos podido dar dos pasos sin que alguien quisiera saludarlo.'),
(8, 'Ruta de montaña con Argos', 'No se cansa nunca. Si tienes experiencia con perros grandes, te lo recomiendo.'),
(9, 'Una señora con mucha clase', 'Greta ve poquito, pero se orienta de maravilla. Hay que avisarla con la voz.'),
(10, 'Domingo en familia', 'Mi hija ha elegido a Pipa y Pipa ha elegido a mi hija.'),
(11, 'Tango me ha robado el corazón', 'Creo que he encontrado a mi compañero de cuatro patas.'),
(12, 'Toby y su súper olfato', 'Ha encontrado medio bocadillo antes de que me diera cuenta. Ojo con él.'),
(13, 'Duna corre más que yo', 'Llevad una pelota. En serio, llevad una pelota.'),
(14, 'Rizos al viento', 'Coco es puro amor. Primer paseo juntos y ya quiero repetir.')) v(n, t, x) join public.walks w on w.id = pg_temp.i('a', v.n) join public.dogs d on d.id = w.dog_id;

insert into public.posts (id, user_id, title, description, photo_paths, created_at) select pg_temp.i('b', v.n), s.profile_id, v.t, v.x, (select array_agg(d.photo_urls[v.k] order by array_position(string_to_array(v.dogs, ','), d.name)) from public.dogs d where d.name = any (string_to_array(v.dogs, ','))), '2026-12-27T00:00:00Z'::timestamptz - v.days * interval '1 day' + v.h * interval '1 hour' from (values (15, 'Huellas del Sur', 0, 12, '¡Greta ya tiene su operación cubierta!', 'Gracias a vuestros puntos hemos llegado al 100 %. Os contaremos cómo va.', 'Greta', 1),
(16, 'Huellas del Sur', 3, 10, 'Noa necesita vuestra ayuda', 'Tiene una lesión en la rodilla y ya vamos por más de la mitad de su operación. Cada punto cuenta.', 'Noa', 1),
(17, 'Costa Canina', 2, 13, 'Paseos de Navidad', 'Estas fiestas abrimos todas las mañanas. Venid a estirar las piernas con nosotros.', 'Bimba,Tango', 1),
(18, 'Colitas de la Sierra', 5, 9, 'Buscamos paseadores con energía', 'Zeus, Duna y Argos necesitan rutas largas. ¿Quién se anima este fin de semana?', 'Zeus,Duna,Argos', 1),
(19, 'Patitas Felices', 7, 12, 'Hoy ha sido un gran día', 'Seis paseadores y seis perros agotados y felices. Gracias por venir.', 'Lola', 1),
(20, 'Huella Animal', 11, 16, 'Recordad traer agua', 'Aunque haga fresco, los perros también tienen sed. Una botella y un cuenco plegable bastan.', 'Toby', 2)) v(n, s, days, h, t, x, dogs, k) join public.shelters s on s.name = v.s;

alter table public.posts enable trigger prepare_post;

insert into public.post_likes (post_id, user_id) select p.id, pg_temp.i('d', u) from public.posts p, generate_series(1, 14) u where p.id::text like 'b0000000-%' and p.user_id <> pg_temp.i('d', u) and (right(p.id::text, 2)::integer * 5 + u * 11) % 17 < 3 + right(p.id::text, 2)::integer * 7 % 9;

insert into public.post_comments (post_id, user_id, body, created_at) select p.id, pg_temp.i('d', v.u), v.b, least(p.created_at + (20 + row_number() over (order by v.k) * 9) * interval '1 minute', now()) from (values (1, 1, 4, '¡Qué guapo sale en todas las fotos!'),
(2, 1, 6, 'La próxima vez lo saco yo, avisado queda.'),
(3, 2, 9, 'Me la imagino perfectamente, jajaja.'),
(4, 2, 14, '¿Por qué zona fuisteis?'),
(5, 2, 7, 'Cerca de la playa, casi todo en llano.'),
(6, 3, 10, 'Zeus es mucho perro. ¡Bien hecho!'),
(7, 4, 3, 'Qué bonito. Con paciencia todo llega.'),
(8, 4, 1, '¡Qué ilusión leer esto!'),
(9, 5, 8, 'Lola es terapia pura.'),
(10, 6, 2, 'Así son los mejores paseos.'),
(11, 7, 11, 'Tengo que hacerle una sesión de fotos.'),
(12, 8, 6, 'Me apunto esa ruta.'),
(13, 9, 9, 'Ojalá la operen pronto.'),
(14, 10, 1, '¡Qué gran equipo!'),
(15, 11, 7, '¡Adóptalo ya!'),
(16, 13, 3, 'Tomo nota de lo de la pelota.'),
(17, 15, 5, '¡Qué buena noticia! Mucha suerte, Greta.'),
(18, 15, 9, 'Me habéis alegrado el día.'),
(19, 16, 6, 'Acabo de donar mis puntos.'),
(20, 16, 2, 'Vamos, Noa, que ya queda poco.'),
(21, 17, 7, 'Nos vemos mañana.'),
(22, 18, 10, 'Contad conmigo el sábado.'),
(23, 19, 3, 'Fue un día estupendo.')) v(k, p, u, b) join public.posts p on p.id = pg_temp.i('b', v.p);

commit;

select json_build_object('posts', (select count(*) from posts), 'con_ruta', (select count(*) from posts where jsonb_array_length(route) = 25), 'sin_foto', (select count(*) from posts where photo_paths = '{}' or array_position(photo_paths, null) is not null), 'likes', (select count(*) from post_likes), 'com', (select count(*) from post_comments), 'futuro', (select count(*) from posts where created_at > now()), 'trigger', (select tgenabled from pg_trigger where tgname = 'prepare_post')) as r;
