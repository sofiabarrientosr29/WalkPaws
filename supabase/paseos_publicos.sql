-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Cada persona decide si sus paseos se ven en su perfil. Por defecto son privados.
-- Nunca se devuelve el recorrido: solo perro, refugio, fecha, km, tiempo y puntos.

begin;

alter table public.profiles add column walks_public boolean not null default false;

create or replace view public.public_profiles as select id, first_name, last_name, avatar_path, walks_public from public.profiles where role = 'user';

create function public.get_public_walks(p_user_id uuid) returns table (id uuid, started_at timestamptz, ended_at timestamptz, distance_m integer, points integer, dog jsonb, shelter jsonb)
language sql stable security definer set search_path = '' as $f$
select w.id, w.started_at, w.ended_at, w.distance_m, w.points, to_jsonb(d), to_jsonb(s)
from public.walks w
join public.profiles p on p.id = w.user_id
join public.dogs d on d.id = w.dog_id
join public.shelters s on s.id = w.shelter_id
where w.user_id = p_user_id and w.status = 'completed' and p.role = 'user' and p.walks_public
order by w.started_at desc limit 200;
$f$;

revoke execute on function public.get_public_walks(uuid) from public, anon;
grant execute on function public.get_public_walks(uuid) to authenticated;

commit;
