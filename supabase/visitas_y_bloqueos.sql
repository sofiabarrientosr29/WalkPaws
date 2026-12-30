-- Ejecutado en Supabase el 30/12/2026.
-- Entre cuentas bloqueadas, en cualquiera de los dos sentidos, no se pueden proponer visitas. Las que ya existían no cambian.

begin;

create function public.check_visit_block() returns trigger language plpgsql security definer set search_path = '' as $f$ begin if exists (select 1 from public.shelters where id = new.shelter_id and public.is_blocked(profile_id)) then raise exception 'visit_not_allowed'; end if; return new; end; $f$;
create trigger check_visit_block before insert on public.shelter_visits for each row execute function public.check_visit_block();
revoke execute on function public.check_visit_block() from public, anon, authenticated;

commit;
