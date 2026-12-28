-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- La foto de perfil pasa a verse por otros usuarios con sesión iniciada (Social). El email y el teléfono siguen ocultos.

begin;

create or replace view public.public_profiles as select id, first_name, last_name, avatar_path from public.profiles where role = 'user';

create policy "Authenticated users can view avatars" on storage.objects for select to authenticated using (bucket_id = 'avatars');

commit;
