-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Solo añade permisos y una vista. No borra ni modifica ningún dato.

begin;

-- 1. Buscar a otras personas: solo nombre y apellidos, sin email ni teléfono.
create view public.public_profiles as
    select id, first_name, last_name
    from public.profiles
    where role = 'user';

revoke all on public.public_profiles from anon, authenticated;
grant select on public.public_profiles to authenticated;

-- 2. Seguir a personas: cada uno ve y gestiona solo a quién sigue.
create policy "Users can view who they follow" on public.user_follows
    for select to authenticated using (auth.uid() = follower_id);

create policy "Users can follow users" on public.user_follows
    for insert to authenticated with check (auth.uid() = follower_id);

create policy "Users can unfollow users" on public.user_follows
    for delete to authenticated using (auth.uid() = follower_id);

-- 3. Reseñas: las ve cualquiera con sesión; cada uno escribe, edita y borra la suya.
create policy "Authenticated users can view reviews" on public.shelter_reviews
    for select to authenticated using (true);

create policy "Users can add their review" on public.shelter_reviews
    for insert to authenticated with check (auth.uid() = user_id);

create policy "Users can edit their review" on public.shelter_reviews
    for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users can delete their review" on public.shelter_reviews
    for delete to authenticated using (auth.uid() = user_id);

commit;
