-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Donar puntos a un perro. El saldo se calcula y se comprueba siempre en el servidor.

begin;

alter table public.dogs add column points_received integer not null default 0 check (points_received >= 0);

create table public.point_donations (id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade, dog_id uuid not null references public.dogs(id) on delete cascade, points integer not null check (points > 0), created_at timestamptz not null default now());

create index point_donations_user_id_idx on public.point_donations (user_id);

create index point_donations_dog_id_idx on public.point_donations (dog_id);

alter table public.point_donations enable row level security;

revoke all on public.point_donations from anon, authenticated;

grant select on public.point_donations to authenticated;

create policy "Users can view their donations" on public.point_donations for select to authenticated using (auth.uid() = user_id);

revoke insert, update on public.dogs from authenticated;

grant insert (shelter_id, name, breed, sex, birth_date, size, energy, coat, personality, description, walk_tips, photo_urls, status, status_note), update (name, breed, sex, birth_date, size, energy, coat, personality, description, walk_tips, photo_urls, status, status_note) on public.dogs to authenticated;

create function public.points_balance() returns integer language sql stable security definer set search_path = '' as $f$ select (coalesce((select sum(w.points) from public.walks w where w.user_id = auth.uid() and w.status = 'completed'), 0) - coalesce((select sum(d.points) from public.point_donations d where d.user_id = auth.uid()), 0))::integer; $f$;

create function public.donate_points(p_dog_id uuid, p_points integer) returns integer language plpgsql security definer set search_path = '' as $f$ begin perform 1 from public.profiles where id = auth.uid() and role = 'user' for update;

if not found then raise exception 'not_allowed'; end if;

if p_points is null or p_points <= 0 then raise exception 'invalid_points'; end if;

if p_points > public.points_balance() then raise exception 'not_enough_points'; end if;

update public.dogs set points_received = points_received + p_points where id = p_dog_id;

if not found then raise exception 'dog_unavailable'; end if;

insert into public.point_donations (user_id, dog_id, points) values (auth.uid(), p_dog_id, p_points);

return public.points_balance(); end; $f$;

revoke execute on function public.points_balance(), public.donate_points(uuid, integer) from public, anon;

grant execute on function public.points_balance(), public.donate_points(uuid, integer) to authenticated;

commit;
