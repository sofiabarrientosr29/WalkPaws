-- Ejecutado en Supabase el 27/12/2026. No hace falta volver a ejecutarlo.
-- Nadie puede cambiar su tipo de cuenta (role) desde la app.
-- Desde el panel de Supabase sí se puede, por ejemplo para dar de alta un refugio.

begin;

create function public.protect_profile_role() returns trigger language plpgsql set search_path = '' as $f$
begin
if current_user in ('anon', 'authenticated') and ((tg_op = 'INSERT' and new.role <> 'user') or (tg_op = 'UPDATE' and new.role is distinct from old.role)) then
raise exception 'role_not_allowed' using errcode = '42501';
end if;
return new;
end;
$f$;

create trigger protect_profile_role before insert or update on public.profiles for each row execute function public.protect_profile_role();

commit;
