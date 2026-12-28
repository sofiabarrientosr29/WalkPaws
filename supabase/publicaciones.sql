-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Publicaciones de Social y recorrido de los paseos.
-- El perro, el refugio, los km, el tiempo y el mapa los copia Supabase del paseo: no se pueden inventar.

begin;

alter table public.walks add column route jsonb;

create function public.save_walk_route(p_walk_id uuid, p_route jsonb) returns void language plpgsql security definer set search_path = '' as $f$
begin
if jsonb_typeof(p_route) is distinct from 'array' or length(p_route::text) > 40000 then raise exception 'invalid_route'; end if;
if jsonb_array_length(p_route) not between 2 and 500 then raise exception 'invalid_route'; end if;
if exists (select 1 from jsonb_array_elements(p_route) e where jsonb_typeof(e) <> 'array' or jsonb_array_length(e) <> 2 or jsonb_typeof(e->0) <> 'number' or jsonb_typeof(e->1) <> 'number') then raise exception 'invalid_route'; end if;
if exists (select 1 from jsonb_array_elements(p_route) e where abs((e->>0)::numeric) > 90 or abs((e->>1)::numeric) > 180) then raise exception 'invalid_route'; end if;
update public.walks set route = p_route where id = p_walk_id and user_id = auth.uid() and status = 'completed' and route is null;
if not found then raise exception 'walk_not_found'; end if;
end; $f$;

revoke execute on function public.save_walk_route(uuid, jsonb) from public, anon;
grant execute on function public.save_walk_route(uuid, jsonb) to authenticated;

create table public.posts (
id uuid primary key default gen_random_uuid(),
user_id uuid not null references public.profiles(id) on delete cascade,
title text not null check (char_length(btrim(title)) between 1 and 80),
description text check (char_length(description) <= 1000),
photo_paths text[] not null default '{}' check (cardinality(photo_paths) <= 10),
walk_id uuid references public.walks(id) on delete set null,
dog_id uuid references public.dogs(id) on delete set null,
shelter_id uuid references public.shelters(id) on delete set null,
distance_m integer,
duration_s integer,
route jsonb,
created_at timestamptz not null default now());

create index posts_created_at_idx on public.posts (created_at desc);
create index posts_user_id_idx on public.posts (user_id);

create function public.prepare_post() returns trigger language plpgsql security definer set search_path = '' as $f$
declare w public.walks;
begin
new.user_id := auth.uid();
new.created_at := now();
if exists (select 1 from unnest(new.photo_paths) p where p is null or p not like auth.uid()::text || '/%') then raise exception 'invalid_photo'; end if;
if new.walk_id is not null then
select * into w from public.walks where id = new.walk_id and user_id = auth.uid() and status = 'completed';
if w.id is null then raise exception 'walk_not_found'; end if;
new.dog_id := w.dog_id;
new.shelter_id := w.shelter_id;
new.distance_m := w.distance_m;
new.duration_s := extract(epoch from w.ended_at - w.started_at)::integer;
new.route := w.route;
end if;
return new;
end; $f$;

revoke execute on function public.prepare_post() from public, anon, authenticated;
create trigger prepare_post before insert on public.posts for each row execute function public.prepare_post();

alter table public.posts enable row level security;
revoke all on public.posts from anon, authenticated;
grant select, delete on public.posts to authenticated;
grant insert (title, description, photo_paths, walk_id) on public.posts to authenticated;

create policy "Authenticated users can view posts" on public.posts for select to authenticated using (true);
create policy "Users can publish posts" on public.posts for insert to authenticated with check (auth.uid() = user_id);
create policy "Users can remove their posts" on public.posts for delete to authenticated using (auth.uid() = user_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('posts', 'posts', false, 5242880, array['image/jpeg']);

create policy "Authenticated users can view post photos" on storage.objects for select to authenticated using (bucket_id = 'posts');
create policy "Users can manage their post photos" on storage.objects for all to authenticated using (bucket_id = 'posts' and (storage.foldername(name))[1] = auth.uid()::text) with check (bucket_id = 'posts' and (storage.foldername(name))[1] = auth.uid()::text);

commit;
