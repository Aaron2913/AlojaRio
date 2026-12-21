-- Cinco niveles progresivos para los juegos. Compatible con datos existentes.

create or replace function public.alojario_complete_activity(p_activity_id text, p_score int default null)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_amount int := 0;
  v_level int;
  v_game text;
  v_rows int;
  v_balance int;
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;

  if p_activity_id ~ '^(crucigrama|memoria|mito_verdad|clasifica|limpia_rio|trivia)_nivel_[1-5]$' then
    v_level := right(p_activity_id, 1)::int;
    v_game := regexp_replace(p_activity_id, '_nivel_[1-5]$', '');
    v_amount := 5 + v_level * 5;

    perform 1 from public.player_profiles where user_id=v_uid for update;
    if not found then raise exception 'Crea un perfil primero'; end if;

    if v_level > 1 and not exists (
      select 1 from public.player_activities
      where user_id=v_uid and activity_id=v_game || '_nivel_' || (v_level-1)::text
    ) then raise exception 'Completa el nivel anterior'; end if;

    insert into public.player_activities(user_id, activity_id, reward_amount)
      values(v_uid,p_activity_id,v_amount)
      on conflict(user_id,activity_id) do nothing;
    get diagnostics v_rows=row_count;

    if v_rows=1 then
      update public.player_profiles set
        drop_balance=drop_balance+v_amount,
        league_points=league_points+v_amount,
        stars=stars+1,
        updated_at=now() where user_id=v_uid;
    end if;

    select drop_balance into v_balance from public.player_profiles where user_id=v_uid;
    return jsonb_build_object('newly_completed',v_rows=1,'awarded',v_rows=1,
      'reward',case when v_rows=1 then v_amount else 0 end,'balance',v_balance);
  end if;

  if p_activity_id ~ '^trivia_clasica_nivel_[1-5]$' then
    v_level := right(p_activity_id,1)::int;
    v_amount := 5 + v_level*5;
    perform 1 from public.player_profiles where user_id=v_uid for update;
    if not found then raise exception 'Crea un perfil primero'; end if;
    if v_level>1 and not exists (
      select 1 from public.player_activities where user_id=v_uid
      and activity_id='trivia_clasica_nivel_'||(v_level-1)::text
    ) then raise exception 'Completa el nivel anterior'; end if;
    insert into public.player_activities(user_id,activity_id,reward_amount)
      values(v_uid,p_activity_id,v_amount) on conflict do nothing;
    get diagnostics v_rows=row_count;
    if v_rows=1 then update public.player_profiles set
      drop_balance=drop_balance+v_amount,league_points=league_points+v_amount,
      stars=stars+1,updated_at=now() where user_id=v_uid;
    end if;
    select drop_balance into v_balance from public.player_profiles where user_id=v_uid;
    return jsonb_build_object('newly_completed',v_rows=1,'awarded',v_rows=1,
      'reward',case when v_rows=1 then v_amount else 0 end,'balance',v_balance);
  end if;

  return public.alojario_complete_activity_legacy(p_activity_id,p_score);
end;
$$;

revoke all on function public.alojario_complete_activity(text,int) from public, anon;
grant execute on function public.alojario_complete_activity(text,int) to authenticated;

create or replace function public.alojario_save_game_progress(p_game_id text, p_progress jsonb)
returns void language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid();
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_game_id not in ('crucigrama','memoria','mito_verdad','clasifica','limpia_rio','trivia','trivia_clasica')
     and p_game_id !~ '^(crucigrama|memoria|mito_verdad|clasifica|limpia_rio|trivia|trivia_clasica)_nivel_[1-5]$'
  then raise exception 'Juego no permitido'; end if;
  insert into public.player_game_progress(user_id,game_id,progress)
    values(v_uid,p_game_id,p_progress)
  on conflict(user_id,game_id) do update set progress=excluded.progress,updated_at=now();
end;
$$;
revoke all on function public.alojario_save_game_progress(text,jsonb) from public, anon;
grant execute on function public.alojario_save_game_progress(text,jsonb) to authenticated;
