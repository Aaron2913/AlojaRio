-- Ejecutar después de 202612100004. No se reescriben los historiales ni los saldos.
begin;

create schema if not exists alojario_private;
revoke all on schema alojario_private from public, anon, authenticated;

-- Un registro por actividad. NULL en reward indica un identificador que solo
-- permite conservar partidas antiguas y no se puede cobrar directamente.
create or replace view alojario_private.catalog as
with juegos(juego, base, anterior) as (
  values
    ('limpia_rio', 5, 'limpiar_rio'), ('mito_verdad', 5, 'mito_verdad'),
    ('memoria', 5, 'memoria_parejas'), ('crucigrama', 5, 'crucigrama'),
    ('clasifica', 5, 'clasifica_residuos'), ('trivia', 5, null),
    ('trivia_clasica', 5, null), ('sopa_letras', 10, 'sopa_letras'),
    ('sauces_norte', 15, null)
), niveles as (
  select juego || '_nivel_' || n as id, juego, n as nivel,
    base + n * 5 as reward, true as guardar,
    case when n = 1 then anterior end as alias_anterior,
    array(select juego || '_nivel_' || k from generate_series(1,n-1) k) as requisitos,
    case when juego = 'trivia' then (array[5,6,7,8,10])[n] end as max_puntos,
    case when juego = 'sopa_letras' then
      case n
        when 1 then array['AGUA','LOJA','RÍO']
        when 2 then array['GOTI','TUGA','COLI','AGUA']
        when 3 then array['ZAMORA','RÍO','FAUNA','FLORA','LIMPIO']
        when 4 then array['MALACATOS','RECICLAR','RESIDUOS','CUIDAR','BOSQUE']
        when 5 then array['BIODIVERSO','CONTAMINAR','NATURALEZA','CONSERVAR','ECOSISTEMA','VIDA']
      end
    end as palabras
  from juegos cross join generate_series(1,5) n
), otras(id, reward) as (
  values ('trivia_agua',30), ('reto_descubre',30), ('reto_recoge',30),
         ('reto_album',30), ('reto_ayuda',0), ('mision_zona_sur',40), ('viaje_pasado',0)
  union all
  select 'historia_' || barrio, 0 from unnest(array[
    'capuli_ii','capuli_i','tebaida','supermaxi','el_leon','puerta_ciudad',
    'mayorista','jipiro','la_paz','amable_maria','comil','sauces_i','sauces_ii'
  ]) barrio
)
select * from niveles
union all
select id,null,null,reward,false,null,
  case when id='mision_zona_sur'
    then array['reto_descubre','reto_recoge','reto_album','reto_ayuda']
    else array[]::text[] end,
  case when id='trivia_agua' then 5 end, null
from otras
union all
select clave, juego, null, null, true, null, array[]::text[], null, null
from juegos cross join lateral unnest(
  case when juego='memoria' then array['memoria','memoria_parejas'] else array[juego] end
) clave;

revoke all on alojario_private.catalog from public, anon, authenticated;

-- Las dos RPC adquieren primero el mismo bloqueo que la tienda.
create or replace function alojario_private.verificar_requisitos(
  p_usuario uuid, p_requisitos text[]
) returns void language plpgsql security invoker set search_path = '' as $$
begin
  perform 1 from public.player_profiles where user_id = p_usuario for update;
  if not found then raise exception 'Crea un perfil primero'; end if;
  if exists (
    select 1 from unnest(p_requisitos) req
    where not exists (
      select 1 from public.player_activities a
      where a.user_id=p_usuario and a.activity_id=req
    )
  ) then raise exception 'Completa primero las actividades anteriores'; end if;
end;
$$;

create or replace function public.alojario_save_game_progress(p_game_id text, p_progress jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid_actual uuid := auth.uid();
  regla alojario_private.catalog%rowtype;
  anterior jsonb;
  estado jsonb := p_progress;
  encontradas text[];
begin
  if uid_actual is null then raise exception 'Debes iniciar sesión'; end if;
  select * into regla from alojario_private.catalog
    where id=p_game_id and guardar;
  if not found then raise exception 'Juego no permitido'; end if;
  if p_progress is null or jsonb_typeof(p_progress) <> 'object'
     or octet_length(p_progress::text) > 4096 then
    raise exception 'Estado del juego inválido';
  end if;
  if (p_progress ? 'nivel' and (
        jsonb_typeof(p_progress->'nivel') <> 'number'
        or p_progress->>'nivel' !~ '^[1-5]$'
        or (regla.nivel is not null and p_progress->'nivel' <> to_jsonb(regla.nivel))))
     or (p_progress ? 'completado' and jsonb_typeof(p_progress->'completado') <> 'boolean')
     or p_progress ?| array['user_id','reward','reward_amount','drop_balance','stars','league_points'] then
    raise exception 'Campos de progreso inválidos';
  end if;
  if regla.nivel is null and p_progress ? 'nivel' then
    select requisitos into regla.requisitos from alojario_private.catalog
      where juego=regla.juego and nivel=(p_progress->>'nivel')::int;
  end if;
  perform alojario_private.verificar_requisitos(uid_actual, regla.requisitos);

  if regla.juego = 'sopa_letras' then
    if jsonb_typeof(p_progress->'encontradas') is distinct from 'array'
       or (p_progress - array['nivel','encontradas','completado']) <> '{}'::jsonb then
      raise exception 'Tablero de sopa inválido';
    end if;
    if exists (
      select 1 from jsonb_array_elements(p_progress->'encontradas') palabra
      where jsonb_typeof(palabra) <> 'string' or char_length(palabra #>> '{}') not between 1 and 32
    ) then raise exception 'Palabra inválida'; end if;
    select array(select distinct jsonb_array_elements_text(p_progress->'encontradas'))
      into encontradas;
    if cardinality(encontradas) <> jsonb_array_length(p_progress->'encontradas')
       or (regla.palabras is not null and not (encontradas <@ regla.palabras)) then
      raise exception 'Palabra repetida o ajena al tablero';
    end if;
    if regla.nivel is not null then
      if not (p_progress ?& array['nivel','completado'])
         or (p_progress->>'completado')::boolean <> (encontradas @> regla.palabras) then
        raise exception 'El estado no corresponde a las palabras encontradas';
      end if;
      -- Una sincronización tardía nunca borra palabras ni reabre el tablero.
      select progress into anterior from public.player_game_progress
        where user_id=uid_actual and game_id=p_game_id;
      select array(select w from unnest(regla.palabras) w
        where w=any(encontradas) or (anterior->'encontradas') @> jsonb_build_array(w))
        into encontradas;
      estado := jsonb_build_object('nivel',regla.nivel,'encontradas',encontradas,
        'completado',encontradas @> regla.palabras);
    end if;
  end if;
  insert into public.player_game_progress(user_id,game_id,progress)
    values(uid_actual,p_game_id,estado)
    on conflict(user_id,game_id) do update
    set progress=excluded.progress, updated_at=now();
end;
$$;

create or replace function public.alojario_complete_activity(
  p_activity_id text, p_score int default null
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  uid_actual uuid := auth.uid();
  regla alojario_private.catalog%rowtype;
  nueva boolean := false;
  importe int := 0;
  saldo int;
begin
  if uid_actual is null then raise exception 'Debes iniciar sesión'; end if;
  select * into regla from alojario_private.catalog
    where reward is not null and (id=p_activity_id or alias_anterior=p_activity_id);
  if not found then raise exception 'Actividad no permitida'; end if;
  if (regla.max_puntos is null and p_score is not null)
     or (regla.max_puntos is not null and (p_score is null
         or p_score < case when regla.juego='trivia' then 2 else 0 end
         or p_score > regla.max_puntos)) then
    raise exception 'Puntuación inválida';
  end if;

  perform alojario_private.verificar_requisitos(uid_actual, regla.requisitos);
  if not exists (select 1 from public.player_activities
                 where user_id=uid_actual and activity_id=regla.id) then
    if regla.palabras is not null and not exists (
      select 1 from public.player_game_progress
      where user_id=uid_actual and game_id=regla.id
        and progress @> jsonb_build_object('nivel',regla.nivel,'completado',true,
                                          'encontradas',regla.palabras)
    ) then raise exception 'Termina y guarda la sopa antes de cobrar'; end if;

    -- Un alias ya premiado desbloquea el camino canónico sin pagar por segunda vez.
    if not exists (
      select 1 from public.player_activities
      where user_id=uid_actual and activity_id=regla.alias_anterior and reward_amount>0
    ) then importe := regla.reward; end if;

    insert into public.player_activities(user_id,activity_id,reward_amount)
      values(uid_actual,regla.id,importe)
      on conflict(user_id,activity_id) do nothing;
    nueva := found;
    if not nueva then importe := 0; end if;
  end if;
  -- Una repetición de trivia clásica sí puede mejorar la puntuación.
  update public.player_profiles set
    last_score=case when regla.id='trivia_agua' then p_score else last_score end,
    best_score=case when regla.id='trivia_agua' then greatest(best_score,p_score) else best_score end,
    mission_completed=mission_completed or regla.id='limpia_rio_nivel_1',
    drop_balance=drop_balance+importe, league_points=league_points+importe,
    stars=stars+(importe>0)::int, updated_at=now()
  where user_id=uid_actual returning drop_balance into saldo;

  return jsonb_build_object('newly_completed',nueva, 'awarded',importe>0,
                            'reward',importe, 'balance',saldo);
end;
$$;

-- No se compensan automáticamente registros antiguos creados sin validación.
-- Un administrador debe revisar el candidato y autorizar cada abono.
create or replace view alojario_private.sauces_pendientes as
select a.user_id, a.activity_id, a.completed_at, c.reward,
  not exists (
    select 1 from unnest(c.requisitos) req
    where not exists (select 1 from public.player_activities p
                      where p.user_id=a.user_id and p.activity_id=req)
  ) as secuencia_completa
from public.player_activities a join alojario_private.catalog c on c.id=a.activity_id
where c.juego='sauces_norte' and c.reward>0 and a.reward_amount=0;

create or replace function alojario_private.compensar_sauces(p_usuario uuid,p_actividad text)
returns int language plpgsql security invoker set search_path = '' as $$
declare importe int;
begin
  perform 1 from public.player_profiles where user_id=p_usuario for update;
  update public.player_activities a set reward_amount=p.reward
  from alojario_private.sauces_pendientes p
  where a.user_id=p_usuario and a.activity_id=p_actividad and a.reward_amount=0
    and p.user_id=a.user_id and p.activity_id=a.activity_id and p.secuencia_completa
  returning p.reward into importe;
  if not found then return 0; end if;
  update public.player_profiles set
    drop_balance=drop_balance+importe, league_points=league_points+importe,
    stars=stars+1, updated_at=now() where user_id=p_usuario;
  return importe;
end;
$$;

revoke all on alojario_private.sauces_pendientes from public, anon, authenticated;
revoke all on function alojario_private.verificar_requisitos(uuid,text[]),
  alojario_private.compensar_sauces(uuid,text),
  public.alojario_complete_activity_legacy(text,int) from public, anon, authenticated;

-- La migración 202612040002 ya serializa las compras con el mismo bloqueo.
-- Las cuatro políticas originales permiten solo SELECT con auth.uid() = user_id.
alter table public.player_profiles enable row level security;
alter table public.player_activities enable row level security;
alter table public.player_inventory enable row level security;
alter table public.player_game_progress enable row level security;
revoke all on public.player_profiles, public.player_activities,
  public.player_inventory, public.player_game_progress from public, anon, authenticated;
grant select on public.player_profiles, public.player_activities,
  public.player_inventory, public.player_game_progress to authenticated;

revoke all on function public.alojario_register_player(text,text),
  public.alojario_update_mascot(text), public.alojario_purchase_accessory(text),
  public.alojario_equip_accessory(text), public.alojario_complete_activity(text,int),
  public.alojario_save_game_progress(text,jsonb) from public, anon, authenticated;
grant execute on function public.alojario_register_player(text,text),
  public.alojario_update_mascot(text), public.alojario_purchase_accessory(text),
  public.alojario_equip_accessory(text), public.alojario_complete_activity(text,int),
  public.alojario_save_game_progress(text,jsonb) to authenticated;

commit;
