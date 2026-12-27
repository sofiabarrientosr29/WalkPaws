-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Perros, paseos y reseñas de perros. Los paseos solo se crean y terminan con las funciones,
-- que comprueban en el servidor la distancia al refugio (200 m), la hora y los puntos (10 por km, máximo 100).

begin;

create table public.dogs (id uuid primary key default gen_random_uuid(), shelter_id uuid not null references public.shelters(id) on delete cascade, name text not null, breed text not null, sex text not null check (sex in ('male', 'female')), birth_date date, size text not null check (size in ('small', 'medium', 'large')), energy text not null check (energy in ('low', 'medium', 'high')), coat text not null default 'golden' check (coat in ('golden', 'brown', 'black', 'white', 'grey')), personality text[] not null default '{}', description text, walk_tips text, photo_urls text[] not null default '{}', status text not null default 'available' check (status in ('available', 'recovering', 'not_walkable')), status_note text, walks_count integer not null default 0, last_walk_at timestamptz, walking_since timestamptz, created_at timestamptz not null default now());

create index dogs_shelter_id_idx on public.dogs (shelter_id);

create table public.walks (id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade, dog_id uuid not null references public.dogs(id) on delete cascade, shelter_id uuid not null references public.shelters(id) on delete cascade, status text not null default 'active' check (status in ('active', 'completed', 'cancelled')), started_at timestamptz not null default now(), ended_at timestamptz, distance_m integer not null default 0 check (distance_m >= 0), points integer not null default 0 check (points >= 0));

create unique index walks_one_active_per_user on public.walks (user_id) where status = 'active';

create unique index walks_one_active_per_dog on public.walks (dog_id) where status = 'active';

create index walks_user_id_idx on public.walks (user_id);

create index walks_shelter_id_idx on public.walks (shelter_id);

create table public.dog_reviews (id uuid primary key default gen_random_uuid(), dog_id uuid not null references public.dogs(id) on delete cascade, user_id uuid not null references public.profiles(id) on delete cascade, rating integer not null check (rating between 1 and 5), comment text, created_at timestamptz not null default now(), unique (user_id, dog_id));

create index dog_reviews_dog_id_idx on public.dog_reviews (dog_id);

alter table public.dogs enable row level security;

alter table public.walks enable row level security;

alter table public.dog_reviews enable row level security;

revoke all on public.dogs, public.walks, public.dog_reviews from anon, authenticated;

grant select, insert, update, delete on public.dogs, public.dog_reviews to authenticated;

grant select on public.walks to authenticated;

create policy "Authenticated users can view dogs" on public.dogs for select to authenticated using (true);

create policy "Shelters can add their dogs" on public.dogs for insert to authenticated with check (exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = auth.uid()));

create policy "Shelters can edit their dogs" on public.dogs for update to authenticated using (exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = auth.uid())) with check (exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = auth.uid()));

create policy "Shelters can remove their dogs" on public.dogs for delete to authenticated using (exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = auth.uid()));

create policy "Walkers and shelters can view their walks" on public.walks for select to authenticated using (auth.uid() = user_id or exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = auth.uid()));

create policy "Authenticated users can view dog reviews" on public.dog_reviews for select to authenticated using (true);

create policy "Walkers can review dogs they walked" on public.dog_reviews for insert to authenticated with check (auth.uid() = user_id and exists (select 1 from public.walks w where w.dog_id = dog_reviews.dog_id and w.user_id = auth.uid() and w.status = 'completed'));

create policy "Users can edit their dog review" on public.dog_reviews for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id and exists (select 1 from public.walks w where w.dog_id = dog_reviews.dog_id and w.user_id = auth.uid() and w.status = 'completed'));

create policy "Users can remove their dog review" on public.dog_reviews for delete to authenticated using (auth.uid() = user_id);

create function public.distance_meters(lat1 double precision, lng1 double precision, lat2 double precision, lng2 double precision) returns double precision language sql immutable set search_path = '' as $f$ select 2 * 6371000 * asin(least(1, sqrt(power(sin(radians(lat2 - lat1) / 2), 2) + cos(radians(lat1)) * cos(radians(lat2)) * power(sin(radians(lng2 - lng1) / 2), 2)))); $f$;

create function public.start_walk(p_dog_id uuid, p_latitude double precision, p_longitude double precision) returns public.walks language plpgsql security definer set search_path = '' as $f$ declare d public.dogs; s public.shelters; w public.walks;

begin if not exists (select 1 from public.profiles where id = auth.uid() and role = 'user') then raise exception 'not_allowed'; end if;

select * into d from public.dogs where id = p_dog_id for update;

if d.id is null or d.status <> 'available' then raise exception 'dog_unavailable'; end if;

select * into s from public.shelters where id = d.shelter_id;

if p_latitude is null or p_longitude is null or s.latitude is null or s.longitude is null or public.distance_meters(p_latitude, p_longitude, s.latitude, s.longitude) > 200 then raise exception 'too_far'; end if;

if exists (select 1 from public.walks where user_id = auth.uid() and status = 'active') then raise exception 'already_walking'; end if;

update public.walks set status = 'cancelled', ended_at = now() where dog_id = d.id and status = 'active' and started_at < now() - interval '6 hours';

if exists (select 1 from public.walks where dog_id = d.id and status = 'active') then raise exception 'dog_unavailable'; end if;

insert into public.walks (user_id, dog_id, shelter_id) values (auth.uid(), d.id, s.id) returning * into w;

update public.dogs set walking_since = w.started_at where id = d.id;

return w; end; $f$;

create function public.finish_walk(p_walk_id uuid, p_latitude double precision, p_longitude double precision, p_distance_m integer) returns public.walks language plpgsql security definer set search_path = '' as $f$ declare w public.walks; s public.shelters; meters integer;

begin select * into w from public.walks where id = p_walk_id and user_id = auth.uid() and status = 'active' for update;

if w.id is null then raise exception 'walk_not_active'; end if;

select * into s from public.shelters where id = w.shelter_id;

if p_latitude is null or p_longitude is null or s.latitude is null or s.longitude is null or public.distance_meters(p_latitude, p_longitude, s.latitude, s.longitude) > 200 then raise exception 'too_far'; end if;

meters := least(greatest(coalesce(p_distance_m, 0), 0), floor(extract(epoch from now() - w.started_at) * 3.5))::integer;

update public.walks set status = 'completed', ended_at = now(), distance_m = meters, points = least(100, meters / 100) where id = w.id returning * into w;

update public.dogs set walking_since = null, last_walk_at = w.ended_at, walks_count = walks_count + 1 where id = w.dog_id;

return w; end; $f$;

create function public.cancel_walk(p_walk_id uuid) returns public.walks language plpgsql security definer set search_path = '' as $f$ declare w public.walks;

begin update public.walks set status = 'cancelled', ended_at = now() where id = p_walk_id and user_id = auth.uid() and status = 'active' returning * into w;

if w.id is null then raise exception 'walk_not_active'; end if;

update public.dogs set walking_since = null where id = w.dog_id;

return w; end; $f$;

revoke execute on function public.start_walk(uuid, double precision, double precision), public.finish_walk(uuid, double precision, double precision, integer), public.cancel_walk(uuid) from public, anon;

grant execute on function public.start_walk(uuid, double precision, double precision), public.finish_walk(uuid, double precision, double precision, integer), public.cancel_walk(uuid) to authenticated;

create function public.refresh_dogs_count() returns trigger language plpgsql security definer set search_path = '' as $f$ begin update public.shelters s set dogs_count = (select count(*) from public.dogs d where d.shelter_id = s.id) where s.id in (new.shelter_id, old.shelter_id);

return null; end; $f$;

revoke execute on function public.refresh_dogs_count() from public, anon, authenticated;

create trigger dogs_count_trigger after insert or delete or update of shelter_id on public.dogs for each row execute function public.refresh_dogs_count();

commit;
