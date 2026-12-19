-- Habilita progreso independiente para cada nivel de sopa sin borrar datos.

create or replace function public.alojario_save_game_progress(p_game_id text, p_progress jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_game_id not in ('sopa_letras','sopa_letras_nivel_1','sopa_letras_nivel_2',
    'sopa_letras_nivel_3','sopa_letras_nivel_4','sopa_letras_nivel_5',
    'memoria_parejas','crucigrama','mito_verdad','trivia') then
    raise exception 'Juego no permitido';
  end if;
  if p_progress is null or jsonb_typeof(p_progress) <> 'object' or
    octet_length(p_progress::text) > 4096 then
    raise exception 'Estado del juego inválido';
  end if;
  if not exists (select 1 from public.player_profiles where user_id=v_uid) then
    raise exception 'Debes crear un perfil primero';
  end if;

  insert into public.player_game_progress(user_id,game_id,progress)
    values(v_uid,p_game_id,p_progress)
  on conflict(user_id,game_id) do update set
    progress = case
      when public.player_game_progress.game_id like 'sopa_letras_nivel_%' then
        jsonb_set(
          jsonb_set(excluded.progress, '{encontradas}',
            (select coalesce(jsonb_agg(distinct palabra), '[]'::jsonb)
             from jsonb_array_elements(
               coalesce(public.player_game_progress.progress->'encontradas','[]'::jsonb) ||
               coalesce(excluded.progress->'encontradas','[]'::jsonb)
             ) palabra)),
          '{completado}',
          to_jsonb(
            coalesce((public.player_game_progress.progress->>'completado')::boolean,false) or
            coalesce((excluded.progress->>'completado')::boolean,false)
          )
        )
      else excluded.progress
    end,
    updated_at=now();
end;
$$;

revoke all on function public.alojario_save_game_progress(text,jsonb) from public, anon;
grant execute on function public.alojario_save_game_progress(text,jsonb) to authenticated;

create or replace function public.alojario_complete_activity(p_activity_id text, p_score int default null)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_amount int := 0;
  v_rows int;
  v_balance int;
  v_is_new boolean := false;
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_activity_id is null or char_length(p_activity_id) not between 1 and 64
     or p_activity_id !~ '^[a-z0-9_]+$' then
    raise exception 'Identificador de actividad inválido';
  end if;
  if p_score is not null and (p_activity_id <> 'trivia_agua' or p_score < 0 or p_score > 5) then
    raise exception 'Puntuación inválida';
  end if;

  v_amount := case p_activity_id
    when 'limpiar_rio' then 30 when 'trivia_agua' then 30
    when 'mito_verdad' then 40 when 'memoria_parejas' then 25
    when 'sopa_letras' then 20 when 'sopa_letras_nivel_1' then 15
    when 'sopa_letras_nivel_2' then 20 when 'sopa_letras_nivel_3' then 25
    when 'sopa_letras_nivel_4' then 30 when 'sopa_letras_nivel_5' then 35
    when 'crucigrama' then 30 when 'clasifica_residuos' then 40
    when 'trivia_nivel_1' then 30 when 'trivia_nivel_2' then 30
    when 'trivia_nivel_3' then 30 when 'trivia_nivel_4' then 30
    when 'reto_descubre' then 30 when 'reto_recoge' then 30
    when 'reto_album' then 30 when 'mision_zona_sur' then 40
    else 0
  end;

  perform 1 from public.player_profiles where user_id=v_uid for update;
  if not found then raise exception 'Crea un perfil primero'; end if;
  if p_score is not null then
    update public.player_profiles set last_score=p_score,
      best_score=greatest(best_score,p_score),updated_at=now() where user_id=v_uid;
  end if;
  if p_activity_id = 'limpiar_rio' then
    update public.player_profiles set mission_completed=true,updated_at=now()
      where user_id=v_uid;
  end if;

  insert into public.player_activities(user_id,activity_id,reward_amount)
    values(v_uid,p_activity_id,v_amount) on conflict(user_id,activity_id) do nothing;
  get diagnostics v_rows = row_count;
  v_is_new := v_rows = 1;
  if v_is_new and v_amount > 0 then
    update public.player_profiles set drop_balance=drop_balance+v_amount,
      league_points=league_points+v_amount,stars=stars+1,updated_at=now()
      where user_id=v_uid;
  end if;
  select drop_balance into v_balance from public.player_profiles where user_id=v_uid;
  return jsonb_build_object('newly_completed',v_is_new,
    'awarded',v_is_new and v_amount > 0,
    'reward',case when v_is_new then v_amount else 0 end,'balance',v_balance);
end;
$$;

revoke all on function public.alojario_complete_activity(text,int) from public, anon;
grant execute on function public.alojario_complete_activity(text,int) to authenticated;
