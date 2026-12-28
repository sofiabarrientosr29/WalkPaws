-- Ejecutado en Supabase el 28/12/2026. No hace falta volver a ejecutarlo.
-- Las publicaciones admiten también vídeos MP4. Cada archivo puede pesar hasta 25 MB (el mismo límite está en Core/VideoCompressor.swift).

update storage.buckets set allowed_mime_types = array['image/jpeg', 'video/mp4'], file_size_limit = 26214400 where id = 'posts';
