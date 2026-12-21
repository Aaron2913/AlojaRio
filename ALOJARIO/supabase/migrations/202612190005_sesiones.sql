-- Fase 6. La sesión debe pertenecer a la misma cuenta y seguir registrada
-- en Auth. La verificación del JWT y su caducidad corresponden a Supabase.
begin;

-- Si la instalación no tiene las dependencias necesarias, no hacer cambios.
select s.id,s.user_id,auth.jwt() from auth.sessions s limit 0;

create function alojario_private.sesion_vigente() returns boolean
language plpgsql stable security definer set search_path='' as $$
declare
  u uuid := auth.uid();
  sid text := auth.jwt()->>'session_id';
begin
  if u is null then raise exception 'Debes iniciar sesión'; end if;
  if sid is null or sid !~* '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$' then
    raise exception using errcode='PT401',message='Sesión no disponible';
  end if;
  if not exists(select 1 from auth.sessions s where s.id=sid::uuid and s.user_id=u) then
    raise exception using errcode='PT401',message='Sesión no disponible';
  end if;
  return true;
end;
$$;
revoke all on function alojario_private.sesion_vigente() from public,anon,authenticated;
-- RLS invoca la función por referencia. No se concede USAGE del esquema privado.
grant execute on function alojario_private.sesion_vigente() to authenticated;

alter policy player_profiles_read_own on public.player_profiles
  using ((select auth.uid())=user_id and (select alojario_private.sesion_vigente()));
alter policy player_activities_read_own on public.player_activities
  using ((select auth.uid())=user_id and (select alojario_private.sesion_vigente()));
alter policy player_inventory_read_own on public.player_inventory
  using ((select auth.uid())=user_id and (select alojario_private.sesion_vigente()));
alter policy player_game_progress_read_own on public.player_game_progress
  using ((select auth.uid())=user_id and (select alojario_private.sesion_vigente()));

-- player_state se ejecuta con RLS del invocador. Las demás RPC actúan con
-- permisos del propietario. Conservar su contrato y proteger cada entrada
-- sin copiar las reglas del juego ni dar acceso directo a su implementación.

alter function public.alojario_register_player(text,text) set schema alojario_private;
revoke all on function alojario_private.alojario_register_player(text,text) from public,anon,authenticated;
create function public.alojario_register_player(p_name text,p_mascot text)
returns void language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  perform alojario_private.alojario_register_player(p_name,p_mascot);
end;
$$;
revoke all on function public.alojario_register_player(text,text) from public,anon,authenticated;
grant execute on function public.alojario_register_player(text,text) to authenticated;

alter function public.alojario_update_mascot(text) set schema alojario_private;
revoke all on function alojario_private.alojario_update_mascot(text) from public,anon,authenticated;
create function public.alojario_update_mascot(p_mascot text)
returns void language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  perform alojario_private.alojario_update_mascot(p_mascot);
end;
$$;
revoke all on function public.alojario_update_mascot(text) from public,anon,authenticated;
grant execute on function public.alojario_update_mascot(text) to authenticated;

alter function public.alojario_rename_player(text,text) set schema alojario_private;
revoke all on function alojario_private.alojario_rename_player(text,text) from public,anon,authenticated;
create function public.alojario_rename_player(p_previous text,p_name text)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_rename_player(p_previous,p_name);
end;
$$;
revoke all on function public.alojario_rename_player(text,text) from public,anon,authenticated;
grant execute on function public.alojario_rename_player(text,text) to authenticated;

alter function public.alojario_equip_accessory(text) set schema alojario_private;
revoke all on function alojario_private.alojario_equip_accessory(text) from public,anon,authenticated;
create function public.alojario_equip_accessory(p_accessory_id text)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_equip_accessory(p_accessory_id);
end;
$$;
revoke all on function public.alojario_equip_accessory(text) from public,anon,authenticated;
grant execute on function public.alojario_equip_accessory(text) to authenticated;

alter function public.alojario_unequip_accessory(text) set schema alojario_private;
revoke all on function alojario_private.alojario_unequip_accessory(text) from public,anon,authenticated;
create function public.alojario_unequip_accessory(p_accessory_id text)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_unequip_accessory(p_accessory_id);
end;
$$;
revoke all on function public.alojario_unequip_accessory(text) from public,anon,authenticated;
grant execute on function public.alojario_unequip_accessory(text) to authenticated;

alter function public.alojario_purchase_accessory(text) set schema alojario_private;
revoke all on function alojario_private.alojario_purchase_accessory(text) from public,anon,authenticated;
create function public.alojario_purchase_accessory(p_accessory_id text)
returns text language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_purchase_accessory(p_accessory_id);
end;
$$;
revoke all on function public.alojario_purchase_accessory(text) from public,anon,authenticated;
grant execute on function public.alojario_purchase_accessory(text) to authenticated;

alter function public.alojario_purchase_at_price(text,integer) set schema alojario_private;
revoke all on function alojario_private.alojario_purchase_at_price(text,integer) from public,anon,authenticated;
create function public.alojario_purchase_at_price(p_accessory_id text,p_price integer)
returns text language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_purchase_at_price(p_accessory_id,p_price);
end;
$$;
revoke all on function public.alojario_purchase_at_price(text,integer) from public,anon,authenticated;
grant execute on function public.alojario_purchase_at_price(text,integer) to authenticated;

-- El esquema privado ya conserva el cálculo de premios de la migración 7.
alter function public.alojario_complete_activity(text,integer) rename to alojario_complete_activity_v9;

alter function public.alojario_complete_activity_v9(text,integer) set schema alojario_private;
revoke all on function alojario_private.alojario_complete_activity_v9(text,integer) from public,anon,authenticated;
create function public.alojario_complete_activity(p_activity_id text,p_score integer default null)
returns jsonb language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_complete_activity_v9(p_activity_id,p_score);
end;
$$;
revoke all on function public.alojario_complete_activity(text,integer) from public,anon,authenticated;
grant execute on function public.alojario_complete_activity(text,integer) to authenticated;

alter function public.alojario_save_game_progress(text,jsonb) set schema alojario_private;
revoke all on function alojario_private.alojario_save_game_progress(text,jsonb) from public,anon,authenticated;
create function public.alojario_save_game_progress(p_game_id text,p_progress jsonb)
returns void language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  perform alojario_private.alojario_save_game_progress(p_game_id,p_progress);
end;
$$;
revoke all on function public.alojario_save_game_progress(text,jsonb) from public,anon,authenticated;
grant execute on function public.alojario_save_game_progress(text,jsonb) to authenticated;

alter function public.alojario_save_checked_progress(text,jsonb) set schema alojario_private;
revoke all on function alojario_private.alojario_save_checked_progress(text,jsonb) from public,anon,authenticated;
create function public.alojario_save_checked_progress(p_game_id text,p_progress jsonb)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_save_checked_progress(p_game_id,p_progress);
end;
$$;
revoke all on function public.alojario_save_checked_progress(text,jsonb) from public,anon,authenticated;
grant execute on function public.alojario_save_checked_progress(text,jsonb) to authenticated;

alter function public.alojario_save_exploration(text,integer,integer) set schema alojario_private;
revoke all on function alojario_private.alojario_save_exploration(text,integer,integer) from public,anon,authenticated;
create function public.alojario_save_exploration(p_activity_id text,p_step integer,p_revision integer)
returns jsonb language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_save_exploration(p_activity_id,p_step,p_revision);
end;
$$;
revoke all on function public.alojario_save_exploration(text,integer,integer) from public,anon,authenticated;
grant execute on function public.alojario_save_exploration(text,integer,integer) to authenticated;

alter function public.alojario_discard_progress(text,timestamptz) set schema alojario_private;
revoke all on function alojario_private.alojario_discard_progress(text,timestamptz) from public,anon,authenticated;
create function public.alojario_discard_progress(p_game_id text,p_updated_at timestamptz)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_discard_progress(p_game_id,p_updated_at);
end;
$$;
revoke all on function public.alojario_discard_progress(text,timestamptz) from public,anon,authenticated;
grant execute on function public.alojario_discard_progress(text,timestamptz) to authenticated;

alter function public.alojario_pending_games() set schema alojario_private;
revoke all on function alojario_private.alojario_pending_games() from public,anon,authenticated;
create function public.alojario_pending_games()
returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_pending_games();
end;
$$;
revoke all on function public.alojario_pending_games() from public,anon,authenticated;
grant execute on function public.alojario_pending_games() to authenticated;

alter function public.alojario_game_catalog() set schema alojario_private;
revoke all on function alojario_private.alojario_game_catalog() from public,anon,authenticated;
create function public.alojario_game_catalog()
returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_game_catalog();
end;
$$;
revoke all on function public.alojario_game_catalog() from public,anon,authenticated;
grant execute on function public.alojario_game_catalog() to authenticated;

alter function public.alojario_league() set schema alojario_private;
revoke all on function alojario_private.alojario_league() from public,anon,authenticated;
create function public.alojario_league()
returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  perform alojario_private.sesion_vigente();
  return alojario_private.alojario_league();
end;
$$;
revoke all on function public.alojario_league() from public,anon,authenticated;
grant execute on function public.alojario_league() to authenticated;

commit;
