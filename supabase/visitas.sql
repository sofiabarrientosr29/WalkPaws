-- Calendario: una persona propone ir a un refugio un día, de una hora a otra, y el refugio acepta o rechaza.
-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.

begin;

create table public.shelter_visits (id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade, shelter_id uuid not null references public.shelters(id) on delete cascade, dog_id uuid references public.dogs(id) on delete set null, starts_at timestamptz not null, ends_at timestamptz not null, note text check (char_length(note) <= 200), status text not null default 'pending' check (status in ('pending', 'accepted', 'rejected', 'cancelled')), answer text check (char_length(answer) <= 200), created_at timestamptz not null default now(), check (ends_at - starts_at between interval '30 minutes' and interval '4 hours'));
create index shelter_visits_user_id_idx on public.shelter_visits (user_id, starts_at);
create index shelter_visits_shelter_id_idx on public.shelter_visits (shelter_id, starts_at);
create index shelter_visits_dog_id_idx on public.shelter_visits (dog_id);

-- Solo la ven quien la propone y el refugio. Los cambios pasan por las funciones.
alter table public.shelter_visits enable row level security;
revoke all on public.shelter_visits from anon, authenticated;
grant select on public.shelter_visits to authenticated;
create policy "Visitor and shelter can view visits" on public.shelter_visits for select to authenticated using ((select auth.uid()) = user_id or exists (select 1 from public.shelters s where s.id = shelter_id and s.profile_id = (select auth.uid())));

-- Hasta 60 días antes, sin solaparse con otra propia y con 10 abiertas como mucho.
create function public.request_visit(p_shelter_id uuid, p_dog_id uuid, p_starts_at timestamptz, p_ends_at timestamptz, p_note text) returns void language plpgsql security definer set search_path = '' as $f$
begin
perform 1 from public.profiles where id = auth.uid() and role = 'user' for update;
if not found then raise exception 'not_allowed'; end if;
if p_starts_at < now() or p_starts_at > now() + interval '61 days' then raise exception 'invalid_date'; end if;
if p_dog_id is not null and not exists (select 1 from public.dogs where id = p_dog_id and shelter_id = p_shelter_id and status = 'available' and archived_at is null) then raise exception 'dog_unavailable'; end if;
if exists (select 1 from public.shelter_visits where user_id = auth.uid() and status in ('pending', 'accepted') and starts_at < p_ends_at and ends_at > p_starts_at) then raise exception 'visit_overlap'; end if;
if (select count(*) from public.shelter_visits where user_id = auth.uid() and status in ('pending', 'accepted') and ends_at > now()) >= 10 then raise exception 'too_many_visits'; end if;
insert into public.shelter_visits (user_id, shelter_id, dog_id, starts_at, ends_at, note) values (auth.uid(), p_shelter_id, p_dog_id, p_starts_at, p_ends_at, nullif(btrim(p_note), ''));
end; $f$;

create function public.cancel_visit(p_visit_id uuid) returns void language plpgsql security definer set search_path = '' as $f$
begin
update public.shelter_visits set status = 'cancelled' where id = p_visit_id and user_id = auth.uid() and status in ('pending', 'accepted') and starts_at > now();
if not found then raise exception 'visit_closed'; end if;
end; $f$;

-- El refugio responde, y también puede anular una visita que ya había aceptado.
create function public.answer_visit(p_visit_id uuid, p_accept boolean, p_answer text) returns void language plpgsql security definer set search_path = '' as $f$
declare v public.shelter_visits;
begin
select x.* into v from public.shelter_visits x join public.shelters s on s.id = x.shelter_id where x.id = p_visit_id and s.profile_id = auth.uid() for update of x;
if v.id is null or p_accept is null then raise exception 'not_allowed'; end if;
if v.starts_at < now() or not (v.status = 'pending' or (v.status = 'accepted' and not p_accept)) then raise exception 'visit_closed'; end if;
if p_accept and v.dog_id is not null then
perform 1 from public.dogs where id = v.dog_id for update;
if exists (select 1 from public.shelter_visits where dog_id = v.dog_id and status = 'accepted' and starts_at < v.ends_at and ends_at > v.starts_at) then raise exception 'dog_busy'; end if;
end if;
update public.shelter_visits set status = case when p_accept then 'accepted' else 'rejected' end, answer = nullif(btrim(p_answer), '') where id = v.id;
end; $f$;

revoke execute on function public.request_visit(uuid, uuid, timestamptz, timestamptz, text), public.cancel_visit(uuid), public.answer_visit(uuid, boolean, text) from public, anon;
grant execute on function public.request_visit(uuid, uuid, timestamptz, timestamptz, text), public.cancel_visit(uuid), public.answer_visit(uuid, boolean, text) to authenticated;

commit;
