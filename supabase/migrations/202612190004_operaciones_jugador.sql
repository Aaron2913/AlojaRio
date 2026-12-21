-- Fase 5. Solo opera sobre el perfil autenticado. No borra datos al instalarse.
begin;

create function public.alojario_rename_player(p_previous text,p_name text)
returns boolean language plpgsql security definer set search_path='' as $$
declare
  u uuid := auth.uid();
  nombre text := alojario_private.apodo_limpio(p_name);
begin
  if u is null then raise exception 'Debes iniciar sesión'; end if;
  if nombre is null or char_length(nombre) not between 1 and 24 then
    raise exception 'Apodo inválido';
  end if;
  -- La comprobación del nombre anterior evita sobrescribir una edición ajena.
  update public.player_profiles set display_name=nombre,updated_at=now()
    where user_id=u and display_name=p_previous;
  return found;
end;
$$;

create function public.alojario_unequip_accessory(p_accessory_id text)
returns boolean language plpgsql security definer set search_path='' as $$
declare u uuid := auth.uid();
begin
  if u is null then raise exception 'Debes iniciar sesión'; end if;
  if p_accessory_id='mochila' then
    update public.player_profiles set equipped_back=null,updated_at=now()
      where user_id=u and equipped_back=p_accessory_id;
  else
    update public.player_profiles set equipped_accessory=null,updated_at=now()
      where user_id=u and equipped_accessory=p_accessory_id;
  end if;
  return found;
end;
$$;

-- La sopa combina palabras de varias solicitudes. Las demás partidas se
-- guardan completas. Comprobar el resultado en la misma transacción.
create function public.alojario_save_checked_progress(p_game_id text,p_progress jsonb)
returns boolean language plpgsql security definer set search_path='' as $$
declare guardado jsonb;
begin
  perform public.alojario_save_game_progress(p_game_id,p_progress);
  select progress into strict guardado from public.player_game_progress
    where user_id=auth.uid() and game_id=p_game_id;
  if p_game_id ~ '^sopa_letras_nivel_[1-5]$' then
    if not (guardado @> (p_progress-'completado')) or
       (p_progress->'completado'='true'::jsonb and guardado->'completado'<>'true'::jsonb)
      then raise exception 'No se confirmó la sopa'; end if;
  elsif guardado is distinct from p_progress then
    raise exception 'No se confirmó el avance';
  end if;
  return true;
end;
$$;

-- now() se mantiene constante dentro de una transacción. Cada cambio del
-- mismo tablero debe invalidar el identificador de la lectura anterior.
create function alojario_private.actualizar_fecha_partida() returns trigger
language plpgsql security invoker set search_path='' as $$
begin
  new.updated_at := greatest(clock_timestamp(),old.updated_at + interval '1 microsecond');
  return new;
end;
$$;
revoke all on function alojario_private.actualizar_fecha_partida() from public,anon,authenticated;
create trigger actualizar_fecha_partida before update of progress on public.player_game_progress
  for each row execute function alojario_private.actualizar_fecha_partida();

-- Misma selección para listar y descartar. No se ofrecen claves antiguas
-- sin pantalla ni tableros de sopa ya resueltos a la espera del premio.
create view alojario_private.partidas_pendientes as
  select g.user_id,g.game_id,g.updated_at
  from public.player_game_progress g
  where g.user_id=auth.uid()
    and (g.game_id in ('trivia_clasica','viaje_pasado','reto_descubre','reto_recoge','reto_album')
      or g.game_id ~ '^(limpia_rio|mito_verdad|memoria|sopa_letras|crucigrama|clasifica|trivia|sauces_norte)_nivel_[1-5]$'
      or g.game_id ~ '^historia_[a-z0-9_]+$')
    and not (g.progress @> '{"completado":true}')
    and not exists (select 1 from public.player_activities a
      where a.user_id=g.user_id and a.activity_id=case when g.game_id='trivia_clasica'
        then 'trivia_agua' else g.game_id end);
revoke all on alojario_private.partidas_pendientes from public,anon,authenticated;

create function public.alojario_pending_games()
returns jsonb language sql stable security definer set search_path='' as $$
  select coalesce(jsonb_object_agg(game_id,updated_at),'{}'::jsonb)
    from alojario_private.partidas_pendientes where user_id=auth.uid()
$$;

create function public.alojario_discard_progress(p_game_id text,p_updated_at timestamptz)
returns boolean language plpgsql security definer set search_path='' as $$
declare u uuid := auth.uid();
begin
  if u is null then raise exception 'Debes iniciar sesión'; end if;
  -- El mismo bloqueo que guardado, recompensas y exploración. Si el tablero
  -- cambió desde que el jugador lo eligió, debe revisar la lista de nuevo.
  perform alojario_private.verificar_requisitos(u,array[]::text[]);
  delete from public.player_game_progress g
    where g.user_id=u and g.game_id=p_game_id and g.updated_at=p_updated_at
      and exists(select 1 from alojario_private.partidas_pendientes p
        where p.user_id=u and p.game_id=g.game_id);
  return found;
end;
$$;

revoke all on function public.alojario_rename_player(text,text),
  public.alojario_unequip_accessory(text),public.alojario_save_checked_progress(text,jsonb),
  public.alojario_pending_games(),public.alojario_discard_progress(text,timestamptz)
  from public,anon,authenticated;
grant execute on function public.alojario_rename_player(text,text),
  public.alojario_unequip_accessory(text),public.alojario_save_checked_progress(text,jsonb),
  public.alojario_pending_games(),public.alojario_discard_progress(text,timestamptz)
  to authenticated;
commit;
