-- Cuentas de refugio: solicitud con revisión, gestión de perros, cobro ficticio y facturas.
-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
--
-- REVISAR SOLICITUDES (desde el editor SQL de Supabase; la app no puede hacerlo):
--     select user_id, name, cif, address, city, phone, document_path from public.shelter_requests where status = 'pending';
--     El documento está en Storage > shelter-documents, con la ruta de document_path.
--     select public.approve_shelter('user_id');
--     select public.reject_shelter('user_id', 'Motivo que verá en la app');
-- REVISAR FACTURAS:
--     select id, title, amount, invoice_path from public.operation_payouts where invoice_at is not null;
--     select public.reject_invoice('id', 'Motivo que verá en la app');   -- vuelve a tener 7 días para subirla

begin;

-- 1. Solicitudes. La cuenta sigue siendo normal hasta que se aprueba.
create table public.shelter_requests (user_id uuid primary key references public.profiles(id) on delete cascade, name text not null check (char_length(btrim(name)) between 2 and 80), cif text not null check (cif ~ '^[A-Z][0-9]{7}[0-9A-Z]$'), address text not null check (char_length(btrim(address)) between 5 and 160), city text not null check (char_length(btrim(city)) between 2 and 60), latitude double precision not null check (abs(latitude) <= 90), longitude double precision not null check (abs(longitude) <= 180), phone text not null check (char_length(phone) between 6 and 20), description text check (char_length(description) <= 600), document_path text not null, status text not null default 'pending' check (status in ('pending', 'approved', 'rejected', 'cancelled')), note text, created_at timestamptz not null default now(), reviewed_at timestamptz);
create unique index shelter_requests_cif_idx on public.shelter_requests (cif) where status in ('pending', 'approved');
alter table public.shelter_requests enable row level security;
revoke all on public.shelter_requests from anon, authenticated;
grant select on public.shelter_requests to authenticated;
create policy "Users can view their request" on public.shelter_requests for select to authenticated using (auth.uid() = user_id);

-- Quien espera la revisión no aparece como paseador.
create or replace view public.public_profiles as select id, first_name, last_name, avatar_path, walks_public, bio, city from public.profiles p where role = 'user' and not exists (select 1 from public.shelter_requests r where r.user_id = p.id and r.status <> 'cancelled');

-- 2. Archivos. Fotos públicas (perros y refugio) y documentos privados (acreditación y facturas).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('shelter-photos', 'shelter-photos', true, 5242880, array['image/jpeg']), ('shelter-documents', 'shelter-documents', false, 10485760, array['image/jpeg', 'application/pdf']);
create function public.is_shelter() returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.shelters where profile_id = auth.uid()); $f$;

-- 3. Cobros. Uno por operación; la factura se entrega en 15 días.
create table public.operation_payouts (id uuid primary key default gen_random_uuid(), dog_id uuid not null references public.dogs(id) on delete cascade, shelter_id uuid not null references public.shelters(id) on delete cascade, title text not null, amount integer not null check (amount > 0), collected_at timestamptz not null default now(), invoice_due_at timestamptz not null default now() + interval '15 days', invoice_path text, invoice_at timestamptz, invoice_note text);
create index operation_payouts_shelter_id_idx on public.operation_payouts (shelter_id);
create index operation_payouts_dog_id_idx on public.operation_payouts (dog_id);
alter table public.operation_payouts enable row level security;
revoke all on public.operation_payouts from anon, authenticated;
grant select (id, dog_id, shelter_id, title, amount, collected_at, invoice_due_at, invoice_at) on public.operation_payouts to authenticated;
create policy "Authenticated users can view payouts" on public.operation_payouts for select to authenticated using (true);

create function public.is_document_used(p_path text) returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.shelter_requests where document_path = p_path and status in ('pending', 'approved')) or exists (select 1 from public.operation_payouts where invoice_path = p_path); $f$;
create policy "Shelters can manage their photos" on storage.objects for all to authenticated using (bucket_id = 'shelter-photos' and (storage.foldername(name))[1] = auth.uid()::text and public.is_shelter()) with check (bucket_id = 'shelter-photos' and (storage.foldername(name))[1] = auth.uid()::text and public.is_shelter());
create policy "Users can upload their documents" on storage.objects for insert to authenticated with check (bucket_id = 'shelter-documents' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users can view their documents" on storage.objects for select to authenticated using (bucket_id = 'shelter-documents' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users can remove unused documents" on storage.objects for delete to authenticated using (bucket_id = 'shelter-documents' and (storage.foldername(name))[1] = auth.uid()::text and not public.is_document_used(name));

-- 4. Enviar o retirar la solicitud.
create function public.submit_shelter_request(p_name text, p_cif text, p_address text, p_city text, p_latitude double precision, p_longitude double precision, p_phone text, p_description text, p_document_path text) returns void language plpgsql security definer set search_path = '' as $f$
begin
perform 1 from public.profiles where id = auth.uid() and role = 'user' for update;
if not found then raise exception 'not_allowed'; end if;
if exists (select 1 from public.shelter_requests where user_id = auth.uid() and status in ('pending', 'approved')) then raise exception 'already_sent'; end if;
if p_document_path not like auth.uid()::text || '/%' or not exists (select 1 from storage.objects where bucket_id = 'shelter-documents' and name = p_document_path) then raise exception 'invalid_document'; end if;
if exists (select 1 from public.shelter_requests where cif = upper(btrim(p_cif)) and status in ('pending', 'approved')) then raise exception 'cif_in_use'; end if;
insert into public.shelter_requests (user_id, name, cif, address, city, latitude, longitude, phone, description, document_path) values (auth.uid(), btrim(p_name), upper(btrim(p_cif)), btrim(p_address), btrim(p_city), p_latitude, p_longitude, btrim(p_phone), nullif(btrim(p_description), ''), p_document_path)
on conflict (user_id) do update set name = excluded.name, cif = excluded.cif, address = excluded.address, city = excluded.city, latitude = excluded.latitude, longitude = excluded.longitude, phone = excluded.phone, description = excluded.description, document_path = excluded.document_path, status = 'pending', note = null, created_at = now(), reviewed_at = null;
end; $f$;

create function public.cancel_shelter_request() returns void language sql security definer set search_path = '' as $f$ update public.shelter_requests set status = 'cancelled' where user_id = auth.uid() and status <> 'approved'; $f$;

-- 5. Revisión. Solo desde el panel de Supabase.
create function public.approve_shelter(p_user_id uuid) returns text language plpgsql set search_path = '' as $f$
declare r public.shelter_requests;
begin
select * into r from public.shelter_requests where user_id = p_user_id and status = 'pending' for update;
if r.user_id is null then raise exception 'No hay ninguna solicitud pendiente de esa cuenta'; end if;
if exists (select 1 from public.walks where user_id = p_user_id and status = 'active') then raise exception 'Esa cuenta tiene un paseo en marcha'; end if;
update public.profiles set role = 'shelter' where id = p_user_id;
insert into public.shelters (profile_id, name, description, address, city, latitude, longitude, phone) values (r.user_id, r.name, r.description, r.address, r.city, r.latitude, r.longitude, r.phone);
update public.shelter_requests set status = 'approved', note = null, reviewed_at = now() where user_id = p_user_id;
return r.name || ' ya es un refugio';
end; $f$;

create function public.reject_shelter(p_user_id uuid, p_note text) returns text language plpgsql set search_path = '' as $f$
begin
update public.shelter_requests set status = 'rejected', note = p_note, reviewed_at = now() where user_id = p_user_id and status = 'pending';
if not found then raise exception 'No hay ninguna solicitud pendiente de esa cuenta'; end if;
return 'Solicitud rechazada';
end; $f$;

create function public.reject_invoice(p_payout_id uuid, p_note text) returns text language plpgsql set search_path = '' as $f$
begin
update public.operation_payouts set invoice_at = null, invoice_path = null, invoice_note = p_note, invoice_due_at = now() + interval '7 days' where id = p_payout_id and invoice_at is not null;
if not found then raise exception 'Ese cobro no tiene factura'; end if;
return 'Factura rechazada';
end; $f$;

-- 6. Ficha del refugio: el nombre y la dirección se revisaron, así que no se cambian desde la app.
revoke insert, update, delete on public.shelters from anon, authenticated;
grant update (description, phone, profile_image_url, banner_image_url) on public.shelters to authenticated;
create policy "Shelters can edit their page" on public.shelters for update to authenticated using (auth.uid() = profile_id) with check (auth.uid() = profile_id);

create function public.is_own_photo(p_url text) returns boolean language sql stable set search_path = '' as $f$ select starts_with(p_url, 'https://oyrhazrswpfivdzbavkz.supabase.co/storage/v1/object/public/shelter-photos/' || auth.uid()::text || '/'); $f$;
create function public.protect_shelter() returns trigger language plpgsql set search_path = '' as $f$
begin
if current_user = 'authenticated' and ((new.profile_image_url is distinct from old.profile_image_url and not public.is_own_photo(new.profile_image_url)) or (new.banner_image_url is distinct from old.banner_image_url and not public.is_own_photo(new.banner_image_url))) then raise exception 'invalid_photo'; end if;
return new;
end; $f$;
create trigger protect_shelter before update on public.shelters for each row execute function public.protect_shelter();

-- 7. Perros. No se borran si tienen paseos o donaciones: se archivan, y nadie pierde su historial ni sus puntos.
alter table public.dogs add column archived_at timestamptz, add column operation_collected_at timestamptz, add constraint dogs_operation_check check ((operation_title is null) = (operation_cost is null) and operation_cost <= 50000), add constraint dogs_photos_check check (cardinality(photo_urls) <= 8);
revoke delete on public.dogs from authenticated;

create function public.has_overdue_invoice(p_shelter_id uuid) returns boolean language sql stable security definer set search_path = '' as $f$ select exists (select 1 from public.operation_payouts where shelter_id = p_shelter_id and invoice_at is null and invoice_due_at < now()); $f$;

create function public.protect_dog() returns trigger language plpgsql set search_path = '' as $f$
declare changed boolean := new.operation_cost is not null; known text[] := '{}';
begin
if current_user <> 'authenticated' then return new; end if;
if tg_op = 'UPDATE' then
if old.archived_at is not null then raise exception 'dog_archived'; end if;
known := old.photo_urls;
changed := new.operation_cost is distinct from old.operation_cost or new.operation_title is distinct from old.operation_title;
if changed and old.operation_collected_at is not null then
if exists (select 1 from public.operation_payouts where dog_id = old.id and invoice_at is null) then raise exception 'invoice_pending'; end if;
new.operation_raised := 0;
new.operation_collected_at := null;
elsif changed and old.operation_raised > 0 then raise exception 'operation_locked';
end if;
end if;
if changed and new.operation_cost is not null and public.has_overdue_invoice(new.shelter_id) then raise exception 'invoice_overdue'; end if;
if exists (select 1 from unnest(new.photo_urls) u where u is null or not (u = any (known) or public.is_own_photo(u))) then raise exception 'invalid_photo'; end if;
return new;
end; $f$;
create trigger protect_dog before insert or update on public.dogs for each row execute function public.protect_dog();

create function public.archive_dog(p_dog_id uuid) returns void language plpgsql security definer set search_path = '' as $f$
declare d public.dogs;
begin
select x.* into d from public.dogs x join public.shelters s on s.id = x.shelter_id where x.id = p_dog_id and s.profile_id = auth.uid() and x.archived_at is null for update of x;
if d.id is null then raise exception 'not_allowed'; end if;
if exists (select 1 from public.walks where dog_id = d.id and status = 'active' and started_at > now() - interval '6 hours') then raise exception 'dog_walking'; end if;
if d.operation_raised > 0 and d.operation_collected_at is null then raise exception 'operation_open'; end if;
if exists (select 1 from public.operation_payouts where dog_id = d.id and invoice_at is null) then raise exception 'invoice_pending'; end if;
update public.dogs set archived_at = now(), status = 'not_walkable', operation_title = case when operation_collected_at is null then null else operation_title end, operation_cost = case when operation_collected_at is null then null else operation_cost end where id = d.id;
end; $f$;

create function public.mark_dog_walked(p_dog_id uuid) returns void language plpgsql security definer set search_path = '' as $f$
begin
update public.dogs d set last_walk_at = now() from public.shelters s where d.id = p_dog_id and s.id = d.shelter_id and s.profile_id = auth.uid() and d.archived_at is null;
if not found then raise exception 'not_allowed'; end if;
end; $f$;

create or replace function public.refresh_dogs_count() returns trigger language plpgsql security definer set search_path = '' as $f$ begin update public.shelters s set dogs_count = (select count(*) from public.dogs d where d.shelter_id = s.id and d.archived_at is null) where s.id in (new.shelter_id, old.shelter_id);
return null; end; $f$;
create trigger dogs_archived_trigger after update of archived_at on public.dogs for each row execute function public.refresh_dogs_count();

-- 8. Donaciones: el refugio ve cuánto y cuándo, pero no quién.
create function public.get_shelter_donations() returns table (id uuid, dog_id uuid, points integer, created_at timestamptz) language sql stable security definer set search_path = '' as $f$ select p.id, p.dog_id, p.points, p.created_at from public.point_donations p join public.dogs d on d.id = p.dog_id join public.shelters s on s.id = d.shelter_id where s.profile_id = auth.uid() order by p.created_at desc limit 200; $f$;
create function public.get_invoice_notes() returns table (id uuid, note text) language sql stable security definer set search_path = '' as $f$ select p.id, p.invoice_note from public.operation_payouts p join public.shelters s on s.id = p.shelter_id where s.profile_id = auth.uid() and p.invoice_at is null and p.invoice_note is not null; $f$;

create function public.collect_operation(p_dog_id uuid) returns void language plpgsql security definer set search_path = '' as $f$
declare d public.dogs;
begin
select x.* into d from public.dogs x join public.shelters s on s.id = x.shelter_id where x.id = p_dog_id and s.profile_id = auth.uid() for update of x;
if d.id is null then raise exception 'not_allowed'; end if;
if d.operation_cost is null or d.operation_raised < d.operation_cost or d.operation_collected_at is not null then raise exception 'not_ready'; end if;
if public.has_overdue_invoice(d.shelter_id) then raise exception 'invoice_overdue'; end if;
insert into public.operation_payouts (dog_id, shelter_id, title, amount) values (d.id, d.shelter_id, d.operation_title, d.operation_raised);
update public.dogs set operation_collected_at = now() where id = d.id;
end; $f$;

create function public.submit_invoice(p_payout_id uuid, p_path text) returns void language plpgsql security definer set search_path = '' as $f$
begin
if p_path not like auth.uid()::text || '/%' or public.is_document_used(p_path) or not exists (select 1 from storage.objects where bucket_id = 'shelter-documents' and name = p_path) then raise exception 'invalid_document'; end if;
update public.operation_payouts p set invoice_path = p_path, invoice_at = now(), invoice_note = null from public.shelters s where p.id = p_payout_id and s.id = p.shelter_id and s.profile_id = auth.uid() and p.invoice_at is null;
if not found then raise exception 'not_allowed'; end if;
end; $f$;

create or replace function public.donate_points(p_dog_id uuid, p_points integer) returns integer language plpgsql security definer set search_path = '' as $f$
declare d public.dogs;
begin
perform 1 from public.profiles where id = auth.uid() and role = 'user' for update;
if not found then raise exception 'not_allowed'; end if;
if p_points is null or p_points <= 0 then raise exception 'invalid_points'; end if;
if p_points > public.points_balance() then raise exception 'not_enough_points'; end if;
select * into d from public.dogs where id = p_dog_id and archived_at is null for update;
if d.id is null then raise exception 'dog_unavailable'; end if;
if public.has_overdue_invoice(d.shelter_id) then raise exception 'shelter_blocked'; end if;
if d.operation_cost is not null and p_points > d.operation_cost - d.operation_raised then raise exception 'goal_reached'; end if;
update public.dogs set points_received = points_received + p_points, operation_raised = operation_raised + case when d.operation_cost is null then 0 else p_points end where id = p_dog_id;
insert into public.point_donations (user_id, dog_id, points) values (auth.uid(), p_dog_id, p_points);
return public.points_balance();
end; $f$;

-- 9. Quién puede llamar a cada función.
revoke execute on function public.approve_shelter(uuid), public.reject_shelter(uuid, text), public.reject_invoice(uuid, text), public.protect_shelter(), public.protect_dog() from public, anon, authenticated;
revoke execute on function public.is_shelter(), public.is_document_used(text), public.is_own_photo(text), public.has_overdue_invoice(uuid), public.submit_shelter_request(text, text, text, text, double precision, double precision, text, text, text), public.cancel_shelter_request(), public.archive_dog(uuid), public.mark_dog_walked(uuid), public.get_shelter_donations(), public.get_invoice_notes(), public.collect_operation(uuid), public.submit_invoice(uuid, text) from public, anon;
grant execute on function public.is_shelter(), public.is_document_used(text), public.is_own_photo(text), public.has_overdue_invoice(uuid), public.submit_shelter_request(text, text, text, text, double precision, double precision, text, text, text), public.cancel_shelter_request(), public.archive_dog(uuid), public.mark_dog_walked(uuid), public.get_shelter_donations(), public.get_invoice_notes(), public.collect_operation(uuid), public.submit_invoice(uuid, text) to authenticated;

-- 10. Dato de ejemplo: la operación de Greta ya está cobrada y con su factura.
insert into public.operation_payouts (dog_id, shelter_id, title, amount, collected_at, invoice_path, invoice_at) select id, shelter_id, operation_title, operation_raised, now() - interval '3 hours', 'ejemplo', now() - interval '1 hour' from public.dogs where id = 'f0000000-0000-4000-8000-000000000008' and operation_raised = operation_cost;
update public.dogs set operation_collected_at = now() - interval '3 hours' where id = 'f0000000-0000-4000-8000-000000000008' and operation_raised = operation_cost;

commit;
