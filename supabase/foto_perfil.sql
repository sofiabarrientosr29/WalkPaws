-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Foto de perfil privada: cada usuario solo puede ver y cambiar la suya.

begin;

alter table public.profiles add column avatar_path text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 2097152, array['image/jpeg']);

create policy "Users can manage their own avatar" on storage.objects for all to authenticated
using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

commit;
