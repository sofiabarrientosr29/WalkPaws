-- Ejecutado en Supabase el 29/12/2026. No hace falta volver a ejecutarlo.
-- Mensajes entre una persona y un refugio al que sigue, seguidores de un refugio y quién dona a sus perros.
-- Solo añade cosas: no borra ni modifica ningún dato.

begin;

-- 1. Mensajes. Una conversación es una persona y un refugio.
create table public.messages (id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade, shelter_id uuid not null references public.shelters(id) on delete cascade, from_shelter boolean not null, body text not null check (char_length(btrim(body)) between 1 and 1000), created_at timestamptz not null default now(), read_at timestamptz);
create index messages_conversation_idx on public.messages (user_id, shelter_id, created_at desc);
create index messages_shelter_id_idx on public.messages (shelter_id, created_at desc);

-- Solo los leen esa persona y ese refugio. Escribir y marcar como leído pasa por las funciones.
alter table public.messages enable row level security;
revoke all on public.messages from anon, authenticated;
grant select on public.messages to authenticated;
create policy "Both sides can view their messages" on public.messages for select to authenticated using ((select auth.uid()) = user_id or exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = (select auth.uid())));

-- Empieza siempre la persona. Si deja de seguir al refugio, nadie puede escribir.
create function public.send_message(p_user_id uuid, p_shelter_id uuid, p_body text) returns void language plpgsql security definer set search_path = '' as $f$
declare is_shelter boolean := exists (select 1 from public.shelters where id = p_shelter_id and profile_id = auth.uid());
begin
if not is_shelter and (p_user_id is distinct from auth.uid() or not exists (select 1 from public.profiles where id = auth.uid() and role = 'user')) then raise exception 'chat_not_allowed'; end if;
if not exists (select 1 from public.shelter_follows where user_id = p_user_id and shelter_id = p_shelter_id) then raise exception 'must_follow'; end if;
if is_shelter and not exists (select 1 from public.messages where user_id = p_user_id and shelter_id = p_shelter_id) then raise exception 'chat_not_allowed'; end if;
if (select count(*) from public.messages where user_id = p_user_id and shelter_id = p_shelter_id and from_shelter = is_shelter and created_at > now() - interval '1 minute') >= 20 then raise exception 'too_many_messages'; end if;
insert into public.messages (user_id, shelter_id, from_shelter, body) values (p_user_id, p_shelter_id, is_shelter, btrim(p_body));
end; $f$;

create function public.read_messages(p_user_id uuid, p_shelter_id uuid) returns void language plpgsql security definer set search_path = '' as $f$
declare is_shelter boolean := exists (select 1 from public.shelters where id = p_shelter_id and profile_id = auth.uid());
begin
if not is_shelter and p_user_id is distinct from auth.uid() then raise exception 'chat_not_allowed'; end if;
update public.messages set read_at = now() where user_id = p_user_id and shelter_id = p_shelter_id and from_shelter <> is_shelter and read_at is null;
end; $f$;

-- El último mensaje de cada conversación propia y cuántos quedan por leer.
create function public.get_conversations() returns table (id uuid, user_id uuid, shelter_id uuid, from_shelter boolean, body text, created_at timestamptz, unread integer) language sql stable security definer set search_path = '' as $f$
select distinct on (m.user_id, m.shelter_id) m.id, m.user_id, m.shelter_id, m.from_shelter, m.body, m.created_at,
(count(*) filter (where m.read_at is null and m.from_shelter = (m.user_id = auth.uid())) over (partition by m.user_id, m.shelter_id))::integer
from public.messages m join public.shelters s on s.id = m.shelter_id
where m.user_id = auth.uid() or s.profile_id = auth.uid()
order by m.user_id, m.shelter_id, m.created_at desc;
$f$;

-- 2. Cuántas personas siguen a un refugio. Quiénes son no se ve.
create function public.get_shelter_followers(p_shelter_id uuid) returns integer language sql stable security definer set search_path = '' as $f$ select count(*)::integer from public.shelter_follows where shelter_id = p_shelter_id; $f$;

-- 3. Donaciones a los perros del refugio, ahora con quién las hizo. Solo las ve ese refugio.
create function public.get_shelter_donors() returns table (id uuid, dog_id uuid, user_id uuid, points integer, created_at timestamptz) language sql stable security definer set search_path = '' as $f$ select p.id, p.dog_id, p.user_id, p.points, p.created_at from public.point_donations p join public.dogs d on d.id = p.dog_id join public.shelters s on s.id = d.shelter_id where s.profile_id = auth.uid() order by p.created_at desc limit 1000; $f$;

revoke execute on function public.send_message(uuid, uuid, text), public.read_messages(uuid, uuid), public.get_conversations(), public.get_shelter_followers(uuid), public.get_shelter_donors() from public, anon;
grant execute on function public.send_message(uuid, uuid, text), public.read_messages(uuid, uuid), public.get_conversations(), public.get_shelter_followers(uuid), public.get_shelter_donors() to authenticated;

commit;