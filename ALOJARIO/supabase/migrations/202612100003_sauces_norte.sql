-- Añade recompensas de Sauces Norte sin modificar datos existentes.
-- Conserva la función anterior como implementación para el resto de actividades.
alter function public.alojario_complete_activity(text,int)
  rename to alojario_complete_activity_legacy;

create or replace function public.alojario_complete_activity(
  p_activity_id text,
  p_score int default null
)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_level int;
  v_amount int;
  v_rows int;
  v_balance int;
begin
  if p_activity_id !~ '^sauces_norte_nivel_[1-5]$' then
    return public.alojario_complete_activity_legacy(p_activity_id,p_score);
  end if;
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_score is not null then raise exception 'Puntuación no permitida'; end if;

  v_level := right(p_activity_id,1)::int;
  v_amount := 15 + v_level * 5;
  perform 1 from public.player_profiles where user_id=v_uid for update;
  if not found then raise exception 'Crea un perfil primero'; end if;

  -- No permite saltar niveles; repetir uno sí está permitido y no vuelve a pagar.
  if v_level > 1 and not exists (
    select 1 from public.player_activities
    where user_id=v_uid and activity_id='sauces_norte_nivel_' || (v_level-1)::text
  ) then raise exception 'Completa el nivel anterior'; end if;

  insert into public.player_activities(user_id,activity_id,reward_amount)
    values(v_uid,p_activity_id,v_amount)
    on conflict(user_id,activity_id) do nothing;
  get diagnostics v_rows = row_count;

  if v_rows = 1 then
    update public.player_profiles set
      drop_balance=drop_balance+v_amount,
      league_points=league_points+v_amount,
      stars=stars+1,
      updated_at=now()
    where user_id=v_uid;
  end if;
  select drop_balance into v_balance from public.player_profiles where user_id=v_uid;
  return jsonb_build_object('newly_completed',v_rows=1,'awarded',v_rows=1,
    'reward',case when v_rows=1 then v_amount else 0 end,'balance',v_balance);
end;
$$;

revoke all on function public.alojario_complete_activity(text,int) from public, anon;
revoke all on function public.alojario_complete_activity_legacy(text,int) from public, anon;
grant execute on function public.alojario_complete_activity(text,int) to authenticated;
grant execute on function public.alojario_complete_activity_legacy(text,int) to authenticated;
