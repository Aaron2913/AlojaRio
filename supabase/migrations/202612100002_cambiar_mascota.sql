-- Cambia únicamente la mascota del perfil autenticado.
create or replace function public.alojario_update_mascot(p_mascot text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_mascot not in ('Goti','Tuga','Coli') then
    raise exception 'Compañero inválido';
  end if;
  update public.player_profiles
    set mascot=p_mascot,updated_at=now()
    where user_id=v_uid;
  if not found then raise exception 'No existe un perfil activo'; end if;
end;
$$;
revoke all on function public.alojario_update_mascot(text) from public, anon;
grant execute on function public.alojario_update_mascot(text) to authenticated;
