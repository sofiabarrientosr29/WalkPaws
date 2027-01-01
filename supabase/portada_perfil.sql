-- Ejecutado en Supabase el 01/01/2027. No hace falta volver a ejecutarlo.
-- Portada del perfil. Se guarda en la misma carpeta que la foto (`avatars`), con sus mismos permisos.

begin;

alter table public.profiles add column cover_path text;

create or replace view public.public_profiles as select id, first_name, last_name, avatar_path, walks_public, bio, city, cover_path from public.profiles p where role = 'user' and not exists (select 1 from public.shelter_requests r where r.user_id = p.id and r.status <> 'cancelled');

commit;
