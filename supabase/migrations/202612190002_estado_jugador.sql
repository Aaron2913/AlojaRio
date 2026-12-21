-- Fase 3. Extiende las tablas existentes sin reconstruir precios ni marcas antiguas.
begin;

alter table public.player_activities add column best_score integer,
  add constraint player_activities_score_check check (
    best_score is null or (
      activity_id ~ '^trivia_nivel_[1-5]$' and best_score between 2 and
      (array[5,6,7,8,10])[right(activity_id,1)::integer]
    )
  );
alter table public.player_inventory add column price_paid integer
  check (price_paid is null or price_paid > 0);

-- La compra ya bloquea el artículo y el saldo. La captura se revierte junto
-- con la compra si la actualización posterior del saldo falla.
create function alojario_private.record_purchase_price() returns trigger
language plpgsql security invoker set search_path = '' as $$
begin
  select price into strict new.price_paid from alojario_private.accessories
    where id=new.accessory_id for share;
  return new;
end;
$$;
revoke all on function alojario_private.record_purchase_price() from public,anon,authenticated;
create trigger record_purchase_price before insert on public.player_inventory
  for each row execute function alojario_private.record_purchase_price();

-- Se reutiliza la validación y el pago único de la migración 7. La operación
-- pública conserva la firma, la respuesta y la misma transacción.
alter function public.alojario_complete_activity(text,integer) set schema alojario_private;
revoke all on function alojario_private.alojario_complete_activity(text,integer)
  from public,anon,authenticated;
create function public.alojario_complete_activity(p_activity_id text,p_score integer default null)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare resultado jsonb;
begin
  resultado := alojario_private.alojario_complete_activity(p_activity_id,p_score);
  if p_activity_id ~ '^trivia_nivel_[1-5]$' then
    update public.player_activities set best_score=greatest(best_score,p_score)
      where user_id=auth.uid() and activity_id=p_activity_id
        and (best_score is null or best_score < p_score);
  end if;
  return resultado;
end;
$$;

-- Un paso por solicitud y unión bajo bloqueo del perfil. Los pasos de las
-- historias identifican escenas leídas. La última se confirma al finalizar.
create function public.alojario_save_exploration(p_activity_id text,p_step int,p_revision int)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  uid_actual uuid := auth.uid();
  edicion alojario_private.education%rowtype;
  limite int;
  lineal boolean := false;
  estado jsonb;
  pasos jsonb;
begin
  if uid_actual is null then raise exception 'Debes iniciar sesión'; end if;
  perform alojario_private.verificar_requisitos(uid_actual,array[]::text[]);
  select * into edicion from alojario_private.education
    where published_at<=now() order by revision desc limit 1;
  if not found or edicion.revision is distinct from p_revision then
    raise exception 'Actualiza el catálogo antes de continuar';
  end if;
  if p_activity_id in ('reto_descubre','reto_recoge','reto_album') then
    limite := jsonb_array_length(edicion.content->substr(p_activity_id,6));
  elsif p_activity_id='viaje_pasado' then
    lineal := true;
    limite := jsonb_array_length(edicion.content->'viaje')-1;
  elsif p_activity_id ~ '^historia_[a-z0-9_]+$' then
    lineal := true;
    select jsonb_array_length(b->'escenas')-1 into limite
      from jsonb_array_elements(edicion.content->'barrios') b
      where 'historia_' || (b->>'id')=p_activity_id;
  end if;
  if limite is null or p_step is null or p_step < 0 or p_step >= limite or not exists (
    select 1 from alojario_private.catalog where id=p_activity_id and reward is not null
  ) then raise exception 'Paso de exploración inválido'; end if;
  if exists(select 1 from public.player_activities
            where user_id=uid_actual and activity_id=p_activity_id) then
    raise exception 'Actividad completada, actualiza el perfil';
  end if;
  select progress into estado from public.player_game_progress
    where user_id=uid_actual and game_id=p_activity_id;
  if found and (estado->'version' is distinct from '1'::jsonb
     or jsonb_typeof(estado->'pasos') is distinct from 'array'
     or (estado->>'edicion')::int > p_revision) then
    raise exception 'Avance de otra versión';
  end if;
  if lineal and p_step>0 and not coalesce((estado->'pasos') @> jsonb_build_array(p_step-1),false)
    then raise exception 'Faltan escenas anteriores'; end if;
  select jsonb_agg(distinct n order by n) into pasos
    from jsonb_array_elements(coalesce(estado->'pasos','[]'::jsonb) || jsonb_build_array(p_step)) n;
  estado := jsonb_build_object('version',1,'edicion',p_revision,'pasos',pasos);
  if octet_length(estado::text)>4096 then raise exception 'Avance demasiado grande'; end if;
  insert into public.player_game_progress(user_id,game_id,progress)
    values(uid_actual,p_activity_id,estado)
    on conflict (user_id,game_id) do update
      set progress=excluded.progress,updated_at=now();
  return pasos;
end;
$$;

-- Una sola lectura bajo RLS. El cliente no elige al usuario ni recibe datos
-- de otras cuentas. Las partidas grandes se siguen leyendo al entrar al juego.
create function public.alojario_player_state()
returns jsonb language sql stable security invoker set search_path = '' as $$
  select jsonb_build_object(
    'display_name',p.display_name,'mascot',p.mascot,
    'last_score',p.last_score,'best_score',p.best_score,
    'mission_completed',p.mission_completed,'drop_balance',p.drop_balance,
    'league_points',p.league_points,'stars',p.stars,
    'equipped_accessory',p.equipped_accessory,'equipped_back',p.equipped_back,
    'activities',coalesce((select jsonb_agg(jsonb_build_object(
        'activity_id',a.activity_id,'reward_amount',a.reward_amount,'best_score',a.best_score)
        order by a.completed_at,a.activity_id)
      from public.player_activities a where a.user_id=p.user_id),'[]'::jsonb),
    'inventory',coalesce((select jsonb_agg(jsonb_build_object(
        'accessory_id',i.accessory_id,'price_paid',i.price_paid)
        order by i.purchased_at,i.accessory_id)
      from public.player_inventory i where i.user_id=p.user_id),'[]'::jsonb),
    'exploration',coalesce((select jsonb_object_agg(g.game_id,g.progress)
      from public.player_game_progress g
      where g.user_id=p.user_id and (g.game_id in ('reto_descubre','reto_recoge','reto_album','viaje_pasado')
        or g.game_id ~ '^historia_[a-z0-9_]+$')
        and not exists(select 1 from public.player_activities a
          where a.user_id=g.user_id and a.activity_id=g.game_id)),'{}'::jsonb)
  ) from public.player_profiles p where p.user_id=(select auth.uid());
$$;

revoke all on function public.alojario_player_state(),public.alojario_save_exploration(text,int,int),
  public.alojario_complete_activity(text,int) from public,anon,authenticated;
grant execute on function public.alojario_player_state(),public.alojario_save_exploration(text,int,int),
  public.alojario_complete_activity(text,int) to authenticated;
commit;
