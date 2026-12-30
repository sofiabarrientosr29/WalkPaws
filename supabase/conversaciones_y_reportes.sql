-- Ejecutado en Supabase el 30/12/2026.
-- Conversaciones entre dos cuentas (personas o refugios) con solicitud previa, visto, fotos y vídeos; bloqueos, reportes y listas de seguidores.
-- No borra ningún dato: copia los mensajes de `messages`, que deja de usarse.
--
-- ADMINISTRADORES (revisan los reportes en Perfil > Reportes). Se nombran desde el editor SQL:
--     insert into public.admins (user_id) values ('id de la cuenta');

begin;

-- 1. Bloqueos.
create table public.user_blocks (blocker_id uuid not null references public.profiles(id) on delete cascade, blocked_id uuid not null references public.profiles(id) on delete cascade, created_at timestamptz not null default now(), primary key (blocker_id, blocked_id), check (blocker_id <> blocked_id));
create index user_blocks_blocked_id_idx on public.user_blocks (blocked_id);
alter table public.user_blocks enable row level security;
revoke all on public.user_blocks from anon, authenticated;
grant select on public.user_blocks to authenticated;
create policy "Users can view who they block" on public.user_blocks for select to authenticated using ((select auth.uid()) = blocker_id);

-- Entre la cuenta que pregunta y la otra, en cualquiera de los dos sentidos.
create function public.is_blocked(p_user_id uuid) returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.user_blocks where (blocker_id = auth.uid() and blocked_id = p_user_id) or (blocker_id = p_user_id and blocked_id = auth.uid())); $f$;

-- Al bloquear, las dos cuentas dejan de seguirse.
create function public.set_block(p_user_id uuid, p_blocked boolean) returns void language plpgsql security definer set search_path = '' as $f$
begin
if auth.uid() is null or p_user_id = auth.uid() then raise exception 'not_allowed'; end if;
if not p_blocked then
delete from public.user_blocks where blocker_id = auth.uid() and blocked_id = p_user_id;
return;
end if;
insert into public.user_blocks (blocker_id, blocked_id) values (auth.uid(), p_user_id) on conflict do nothing;
delete from public.user_follows where (follower_id = auth.uid() and following_id = p_user_id) or (follower_id = p_user_id and following_id = auth.uid());
delete from public.shelter_follows f using public.shelters s where s.id = f.shelter_id and ((f.user_id = auth.uid() and s.profile_id = p_user_id) or (f.user_id = p_user_id and s.profile_id = auth.uid()));
end; $f$;

create function public.check_user_follow() returns trigger language plpgsql security definer set search_path = '' as $f$ begin if public.is_blocked(new.following_id) then raise exception 'user_blocked'; end if; return new; end; $f$;
create function public.check_shelter_follow() returns trigger language plpgsql security definer set search_path = '' as $f$ begin if exists (select 1 from public.shelters where id = new.shelter_id and public.is_blocked(profile_id)) then raise exception 'user_blocked'; end if; return new; end; $f$;
create trigger check_user_follow before insert on public.user_follows for each row execute function public.check_user_follow();
create trigger check_shelter_follow before insert on public.shelter_follows for each row execute function public.check_shelter_follow();

-- Quien está bloqueado no ve las publicaciones ni los comentarios de la otra cuenta, y al revés.
alter policy "Authenticated users can view posts" on public.posts using (not public.is_blocked(user_id));
alter policy "Authenticated users can view comments" on public.post_comments using (not public.is_blocked(user_id));

-- 2. Conversaciones. Quien recibe el primer mensaje decide si la acepta.
create table public.conversations (id uuid primary key default gen_random_uuid(), starter_id uuid not null references public.profiles(id) on delete cascade, other_id uuid not null references public.profiles(id) on delete cascade, status text not null default 'pending' check (status in ('pending', 'accepted', 'declined')), created_at timestamptz not null default now(), check (starter_id <> other_id));
create unique index conversations_pair_idx on public.conversations (least(starter_id, other_id), greatest(starter_id, other_id));
create index conversations_starter_id_idx on public.conversations (starter_id);
create index conversations_other_id_idx on public.conversations (other_id);
-- Sin permiso de lectura: quien la pide no debe saber si se la han rechazado.
alter table public.conversations enable row level security;
revoke all on public.conversations from anon, authenticated;

create function public.in_conversation(p_id uuid) returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.conversations where id = p_id and auth.uid() in (starter_id, other_id)); $f$;

create table public.chat_messages (id uuid primary key default gen_random_uuid(), conversation_id uuid not null references public.conversations(id) on delete cascade, sender_id uuid not null references public.profiles(id) on delete cascade, body text not null default '' check (char_length(body) <= 1000), media_path text, created_at timestamptz not null default now(), read_at timestamptz, check (media_path is not null or char_length(btrim(body)) > 0));
create index chat_messages_conversation_idx on public.chat_messages (conversation_id, created_at desc);
create index chat_messages_sender_id_idx on public.chat_messages (sender_id);
alter table public.chat_messages enable row level security;
revoke all on public.chat_messages from anon, authenticated;
grant select on public.chat_messages to authenticated;
create policy "Both sides can view their messages" on public.chat_messages for select to authenticated using (public.in_conversation(conversation_id));

insert into public.conversations (starter_id, other_id, status, created_at) select m.user_id, s.profile_id, case when bool_or(m.from_shelter) then 'accepted' else 'pending' end, min(m.created_at) from public.messages m join public.shelters s on s.id = m.shelter_id where s.profile_id is not null group by m.user_id, s.profile_id;
insert into public.chat_messages (id, conversation_id, sender_id, body, created_at, read_at) select m.id, c.id, case when m.from_shelter then s.profile_id else m.user_id end, m.body, m.created_at, m.read_at from public.messages m join public.shelters s on s.id = m.shelter_id join public.conversations c on c.starter_id = m.user_id and c.other_id = s.profile_id;

-- Para empezar hay que seguir a la otra cuenta. Hasta que acepta: 3 mensajes como mucho y solo texto. Si responde quien la recibe, queda aceptada.
create function public.send_chat_message(p_user_id uuid, p_body text, p_media_path text) returns void language plpgsql security definer set search_path = '' as $f$
declare c public.conversations; me uuid := auth.uid();
begin
if me is null or p_user_id = me or not exists (select 1 from public.profiles where id = p_user_id) or public.is_blocked(p_user_id) then raise exception 'chat_not_allowed'; end if;
select * into c from public.conversations where least(starter_id, other_id) = least(me, p_user_id) and greatest(starter_id, other_id) = greatest(me, p_user_id) for update;
if c.id is null then
if not exists (select 1 from public.user_follows where follower_id = me and following_id = p_user_id) and not exists (select 1 from public.shelter_follows f join public.shelters s on s.id = f.shelter_id where f.user_id = me and s.profile_id = p_user_id) then raise exception 'must_follow'; end if;
insert into public.conversations (starter_id, other_id) values (me, p_user_id) returning * into c;
elsif c.status <> 'accepted' and c.other_id = me then
update public.conversations set status = 'accepted' where id = c.id returning * into c;
end if;
if c.status <> 'accepted' and (p_media_path is not null or (select count(*) from public.chat_messages where conversation_id = c.id) >= 3) then raise exception 'wait_for_answer'; end if;
if p_media_path is not null and (p_media_path not like c.id::text || '/' || me::text || '/%' or not exists (select 1 from storage.objects where bucket_id = 'chat' and name = p_media_path)) then raise exception 'invalid_photo'; end if;
if (select count(*) from public.chat_messages where conversation_id = c.id and sender_id = me and created_at > now() - interval '1 minute') >= 20 then raise exception 'too_many_messages'; end if;
insert into public.chat_messages (conversation_id, sender_id, body, media_path) values (c.id, me, btrim(coalesce(p_body, '')), p_media_path);
end; $f$;

create function public.answer_conversation(p_id uuid, p_accept boolean) returns void language plpgsql security definer set search_path = '' as $f$
begin
update public.conversations set status = case when p_accept then 'accepted' else 'declined' end where id = p_id and other_id = auth.uid() and status <> 'accepted';
if not found then raise exception 'chat_not_allowed'; end if;
end; $f$;

-- El visto solo se da en las conversaciones aceptadas.
create function public.read_chat(p_id uuid) returns void language sql security definer set search_path = '' as $f$ update public.chat_messages m set read_at = now() from public.conversations c where c.id = p_id and c.status = 'accepted' and auth.uid() in (c.starter_id, c.other_id) and m.conversation_id = c.id and m.sender_id <> auth.uid() and m.read_at is null; $f$;

-- Un rechazo le sale como pendiente a quien la pidió. Las cuentas que bloqueo no salen en la lista.
create function public.get_chats() returns table (id uuid, user_id uuid, is_mine boolean, status text, body text, media_path text, sender_id uuid, created_at timestamptz, unread integer) language sql stable security definer set search_path = '' as $f$
select c.id, o.id, c.starter_id = auth.uid(), case when c.starter_id = auth.uid() and c.status = 'declined' then 'pending' else c.status end, m.body, m.media_path, m.sender_id, m.created_at, (select count(*)::integer from public.chat_messages u where u.conversation_id = c.id and u.sender_id <> auth.uid() and u.read_at is null)
from public.conversations c
cross join lateral (select case when c.starter_id = auth.uid() then c.other_id else c.starter_id end as id) o
cross join lateral (select x.* from public.chat_messages x where x.conversation_id = c.id order by x.created_at desc limit 1) m
where auth.uid() in (c.starter_id, c.other_id) and not exists (select 1 from public.user_blocks b where b.blocker_id = auth.uid() and b.blocked_id = o.id)
order by m.created_at desc;
$f$;

-- Fotos y vídeos: carpeta de la conversación y, dentro, la de quien los envía.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('chat', 'chat', false, 26214400, array['image/jpeg', 'video/mp4']);
create function public.can_see_chat_file(p_path text) returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.conversations where id::text = split_part(p_path, '/', 1) and auth.uid() in (starter_id, other_id)); $f$;
create function public.can_send_chat_file(p_path text) returns boolean language sql stable security definer set search_path = '' as $f$ select split_part(p_path, '/', 2) = auth.uid()::text and exists (select 1 from public.conversations c where c.id::text = split_part(p_path, '/', 1) and c.status = 'accepted' and auth.uid() in (c.starter_id, c.other_id) and not public.is_blocked(case when c.starter_id = auth.uid() then c.other_id else c.starter_id end)); $f$;
create function public.is_chat_file_used(p_path text) returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.chat_messages where media_path = p_path); $f$;
create policy "Both sides can view chat files" on storage.objects for select to authenticated using (bucket_id = 'chat' and public.can_see_chat_file(name));
create policy "Users can send chat files" on storage.objects for insert to authenticated with check (bucket_id = 'chat' and public.can_send_chat_file(name));
create policy "Users can remove unsent chat files" on storage.objects for delete to authenticated using (bucket_id = 'chat' and (storage.foldername(name))[2] = auth.uid()::text and not public.is_chat_file_used(name));

-- 3. Reportes. Solo los ven los administradores; la persona reportada no se entera.
create table public.admins (user_id uuid primary key references public.profiles(id) on delete cascade);
alter table public.admins enable row level security;
revoke all on public.admins from anon, authenticated;
create function public.is_admin() returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.admins where user_id = auth.uid()); $f$;

create table public.user_reports (id uuid primary key default gen_random_uuid(), reporter_id uuid not null references public.profiles(id) on delete cascade, reported_id uuid not null references public.profiles(id) on delete cascade, reason text not null check (reason in ('spam', 'harassment', 'inappropriate', 'fake', 'animal_abuse', 'other')), details text check (char_length(details) <= 500), status text not null default 'pending' check (status in ('pending', 'dismissed', 'warned')), created_at timestamptz not null default now(), reviewed_at timestamptz, check (reporter_id <> reported_id));
create unique index user_reports_pending_idx on public.user_reports (reporter_id, reported_id) where status = 'pending';
create index user_reports_reported_id_idx on public.user_reports (reported_id);
alter table public.user_reports enable row level security;
revoke all on public.user_reports from anon, authenticated;
grant select on public.user_reports to authenticated;
create policy "Admins can view reports" on public.user_reports for select to authenticated using ((select public.is_admin()));

-- Si ya había uno sin revisar de la misma persona, se actualiza.
create function public.report_user(p_user_id uuid, p_reason text, p_details text) returns void language plpgsql security definer set search_path = '' as $f$
begin
if auth.uid() is null or p_user_id = auth.uid() then raise exception 'not_allowed'; end if;
insert into public.user_reports (reporter_id, reported_id, reason, details) values (auth.uid(), p_user_id, p_reason, nullif(btrim(p_details), ''))
on conflict (reporter_id, reported_id) where status = 'pending' do update set reason = excluded.reason, details = excluded.details, created_at = now();
end; $f$;

-- El aviso es ficticio: solo queda anotado.
create function public.review_report(p_id uuid, p_status text) returns void language plpgsql security definer set search_path = '' as $f$
begin
if not public.is_admin() or p_status not in ('dismissed', 'warned') then raise exception 'not_allowed'; end if;
update public.user_reports set status = p_status, reviewed_at = now() where id = p_id;
end; $f$;

-- 4. Seguidores y seguidos de cualquier cuenta. Devuelve los perfiles; los refugios, con el de su cuenta.
create function public.get_follow_list(p_user_id uuid, p_kind text) returns table (user_id uuid) language sql stable security definer set search_path = '' as $f$
select l.id from (
select f.follower_id as id, to_jsonb(f)->>'created_at' as at from public.user_follows f where p_kind = 'followers' and f.following_id = p_user_id
union all select f.user_id, to_jsonb(f)->>'created_at' from public.shelter_follows f join public.shelters s on s.id = f.shelter_id where p_kind = 'followers' and s.profile_id = p_user_id
union all select f.following_id, to_jsonb(f)->>'created_at' from public.user_follows f where p_kind = 'following' and f.follower_id = p_user_id
union all select s.profile_id, to_jsonb(f)->>'created_at' from public.shelter_follows f join public.shelters s on s.id = f.shelter_id where p_kind = 'following' and f.user_id = p_user_id and s.profile_id is not null
) l where not public.is_blocked(l.id) order by l.at desc nulls last limit 200;
$f$;

create function public.get_profile_totals(p_user_id uuid) returns table (followers integer, following integer, posts integer) language sql stable security definer set search_path = '' as $f$
select ((select count(*) from public.user_follows where following_id = p_user_id) + (select count(*) from public.shelter_follows f join public.shelters s on s.id = f.shelter_id where s.profile_id = p_user_id))::integer, ((select count(*) from public.user_follows where follower_id = p_user_id) + (select count(*) from public.shelter_follows f join public.shelters s on s.id = f.shelter_id where f.user_id = p_user_id and s.profile_id is not null))::integer, (select count(*) from public.posts where user_id = p_user_id)::integer;
$f$;

revoke execute on function public.check_user_follow(), public.check_shelter_follow() from public, anon, authenticated;
revoke execute on function public.is_blocked(uuid), public.set_block(uuid, boolean), public.in_conversation(uuid), public.send_chat_message(uuid, text, text), public.answer_conversation(uuid, boolean), public.read_chat(uuid), public.get_chats(), public.can_see_chat_file(text), public.can_send_chat_file(text), public.is_chat_file_used(text), public.is_admin(), public.report_user(uuid, text, text), public.review_report(uuid, text), public.get_follow_list(uuid, text), public.get_profile_totals(uuid) from public, anon;
grant execute on function public.is_blocked(uuid), public.set_block(uuid, boolean), public.in_conversation(uuid), public.send_chat_message(uuid, text, text), public.answer_conversation(uuid, boolean), public.read_chat(uuid), public.get_chats(), public.can_see_chat_file(text), public.can_send_chat_file(text), public.is_chat_file_used(text), public.is_admin(), public.report_user(uuid, text, text), public.review_report(uuid, text), public.get_follow_list(uuid, text), public.get_profile_totals(uuid) to authenticated;

commit;
