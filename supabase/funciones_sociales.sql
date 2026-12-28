-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Me gusta, comentarios, perros favoritos, seguidores, presentación del perfil y operaciones de los perros.

begin;

-- 1. Presentación y ciudad del perfil. Se ven en el perfil público.
alter table public.profiles add column bio text check (char_length(bio) <= 200), add column city text check (char_length(city) <= 60);

create or replace view public.public_profiles as select id, first_name, last_name, avatar_path, walks_public, bio, city from public.profiles where role = 'user';

-- 2. Me gusta.
create table public.post_likes (post_id uuid not null references public.posts(id) on delete cascade, user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade, created_at timestamptz not null default now(), primary key (post_id, user_id));
create index post_likes_user_id_idx on public.post_likes (user_id);
alter table public.post_likes enable row level security;
revoke all on public.post_likes from anon, authenticated;
grant select, delete on public.post_likes to authenticated;
grant insert (post_id) on public.post_likes to authenticated;
create policy "Authenticated users can view likes" on public.post_likes for select to authenticated using (true);
create policy "Users can like posts" on public.post_likes for insert to authenticated with check (auth.uid() = user_id);
create policy "Users can remove their like" on public.post_likes for delete to authenticated using (auth.uid() = user_id);

-- 3. Comentarios. Los borra quien los escribe o el autor de la publicación.
create table public.post_comments (id uuid primary key default gen_random_uuid(), post_id uuid not null references public.posts(id) on delete cascade, user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade, body text not null check (char_length(btrim(body)) between 1 and 500), created_at timestamptz not null default now());
create index post_comments_post_id_idx on public.post_comments (post_id, created_at);
create index post_comments_user_id_idx on public.post_comments (user_id);
alter table public.post_comments enable row level security;
revoke all on public.post_comments from anon, authenticated;
grant select, delete on public.post_comments to authenticated;
grant insert (post_id, body) on public.post_comments to authenticated;
create policy "Authenticated users can view comments" on public.post_comments for select to authenticated using (true);
create policy "Users can comment" on public.post_comments for insert to authenticated with check (auth.uid() = user_id);
create policy "Authors can remove comments" on public.post_comments for delete to authenticated using (auth.uid() = user_id or exists (select 1 from public.posts p where p.id = post_id and p.user_id = auth.uid()));

-- 4. Perros favoritos: cada persona solo ve los suyos.
create table public.dog_favorites (user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade, dog_id uuid not null references public.dogs(id) on delete cascade, created_at timestamptz not null default now(), primary key (user_id, dog_id));
create index dog_favorites_dog_id_idx on public.dog_favorites (dog_id);
alter table public.dog_favorites enable row level security;
revoke all on public.dog_favorites from anon, authenticated;
grant select, delete on public.dog_favorites to authenticated;
grant insert (dog_id) on public.dog_favorites to authenticated;
create policy "Users can view their favorites" on public.dog_favorites for select to authenticated using (auth.uid() = user_id);
create policy "Users can add favorites" on public.dog_favorites for insert to authenticated with check (auth.uid() = user_id);
create policy "Users can remove favorites" on public.dog_favorites for delete to authenticated using (auth.uid() = user_id);

-- 5. Seguidores: de los demás solo se ve el número. La lista solo la ve cada uno en su perfil.
create function public.get_follow_counts(p_user_id uuid) returns table (followers integer, following integer) language sql stable security definer set search_path = '' as $f$
select (select count(*) from public.user_follows where following_id = p_user_id)::integer, (select count(*) from public.user_follows where follower_id = p_user_id)::integer;
$f$;
create function public.get_my_followers() returns setof public.public_profiles language sql stable security definer set search_path = '' as $f$
select p.* from public.public_profiles p join public.user_follows f on f.follower_id = p.id where f.following_id = auth.uid() order by f.created_at desc;
$f$;
revoke execute on function public.get_follow_counts(uuid), public.get_my_followers() from public, anon;
grant execute on function public.get_follow_counts(uuid), public.get_my_followers() to authenticated;

-- 6. Operaciones: 1 punto donado cuenta como 1 euro simbólico. Al llegar al coste ya no se puede donar más.
alter table public.dogs add column operation_title text, add column operation_cost integer check (operation_cost > 0), add column operation_raised integer not null default 0 check (operation_raised >= 0);
grant insert (operation_title, operation_cost), update (operation_title, operation_cost) on public.dogs to authenticated;

create or replace function public.donate_points(p_dog_id uuid, p_points integer) returns integer language plpgsql security definer set search_path = '' as $f$
declare d public.dogs;
begin
perform 1 from public.profiles where id = auth.uid() and role = 'user' for update;
if not found then raise exception 'not_allowed'; end if;
if p_points is null or p_points <= 0 then raise exception 'invalid_points'; end if;
if p_points > public.points_balance() then raise exception 'not_enough_points'; end if;
select * into d from public.dogs where id = p_dog_id for update;
if d.id is null then raise exception 'dog_unavailable'; end if;
if d.operation_cost is not null and p_points > d.operation_cost - d.operation_raised then raise exception 'goal_reached'; end if;
update public.dogs set points_received = points_received + p_points, operation_raised = operation_raised + case when d.operation_cost is null then 0 else p_points end where id = p_dog_id;
insert into public.point_donations (user_id, dog_id, points) values (auth.uid(), p_dog_id, p_points);
return public.points_balance();
end; $f$;

commit;
