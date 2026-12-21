-- Pruebas locales. No se usa el proyecto remoto de Supabase.
\set ON_ERROR_STOP on
begin;
create function prueba.verificar(ok boolean, caso text) returns void
language plpgsql as $$
begin
  if ok is not true then raise exception 'Falló: %', caso; end if;
end;
$$;
create function prueba.rechazar(sentencia text, codigo text default 'P0001')
returns void language plpgsql security invoker as $$
begin
  begin
    execute sentencia;
  exception when others then
    if sqlstate=codigo then return; end if;
    raise;
  end;
  raise exception 'Se aceptó una operación no permitida: %',sentencia;
end;
$$;
grant usage on schema prueba to authenticated,anon;
grant execute on all functions in schema prueba to authenticated,anon;

do $$
declare t text; f regprocedure;
begin
  perform prueba.verificar(not exists(table prueba.perfiles except table public.player_profiles)
    and not exists(table prueba.actividades except select user_id,activity_id,reward_amount,completed_at from public.player_activities)
    and not exists(table prueba.inventario except select user_id,accessory_id,purchased_at from public.player_inventory)
    and not exists(select 1 from public.player_inventory where price_paid is not null)
    and not exists(select 1 from public.player_activities where best_score is not null)
    and not exists(table prueba.partidas except table public.player_game_progress),
    'preservar las filas completas del perfil histórico');
  perform prueba.verificar((select count(*)=65 and count(distinct id)=65
    from alojario_private.catalog where reward is not null),'claves únicas del catálogo');
  foreach t in array array['player_profiles','player_activities','player_inventory','player_game_progress'] loop
    perform prueba.verificar((select relrowsecurity from pg_class where oid=('public.'||t)::regclass)
      and has_table_privilege('authenticated',t,'select')
      and not has_table_privilege('anon',t,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE')
      and not has_table_privilege('authenticated',t,'INSERT,UPDATE,DELETE,TRUNCATE'),
      'permisos de '||t);
  end loop;
  for f in select oid::regprocedure from pg_proc where pronamespace='public'::regnamespace
      and proname like 'alojario_%' loop
    perform prueba.verificar(not has_function_privilege('anon',f,'EXECUTE') and
      (has_function_privilege('authenticated',f,'EXECUTE')=(f::text not like '%_legacy(%')),
      'permisos '||f::text);
  end loop;
  perform prueba.verificar(not has_schema_privilege('authenticated','alojario_private','USAGE')
    and not has_function_privilege('authenticated','alojario_private.compensar_sauces(uuid,text)','EXECUTE')
    and not has_function_privilege('authenticated','alojario_private.verificar_requisitos(uuid,text[])','EXECUTE'),
    'funciones internas');
end;
$$;
\echo OK datos anteriores, catálogo y permisos
\ir sesiones.sql
\ir fotos.sql
\ir administracion.sql
\ir integridad.sql
\ir operaciones.sql
\ir estado_jugador.sql
set local role anon;
select prueba.rechazar($q$select public.alojario_complete_activity('reto_album')$q$,'42501');
select prueba.rechazar('select * from public.player_profiles','42501');
reset role;
set local role authenticated;
select prueba.rechazar($q$select public.alojario_complete_activity('reto_album')$q$);
select prueba.rechazar($q$select public.alojario_register_player('Sol','Tuga')$q$);
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select prueba.rechazar($q$select public.alojario_complete_activity_legacy('trivia_nivel_4')$q$,'42501');
select prueba.rechazar($q$select public.alojario_complete_activity('reto_album')$q$);
select prueba.rechazar($q$select public.alojario_register_player('   ','Tuga')$q$);
select prueba.rechazar($q$select public.alojario_register_player('Luz','Otra')$q$);
select public.alojario_register_player('Luz','Goti');
select prueba.rechazar($q$select public.alojario_update_mascot('Otra')$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('historia_falsa')$q$);
select prueba.rechazar($q$select public.alojario_complete_activity(null)$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('sauces_norte_nivel_6')$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('mision_zona_sur')$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('trivia_agua')$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('trivia_agua',6)$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('trivia_nivel_1',1)$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('trivia_nivel_1',6)$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('trivia_nivel_1')$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('limpia_rio_nivel_1',2)$q$);
select prueba.rechazar($q$select public.alojario_complete_activity('sopa_letras_nivel_1')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('falso','{}')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria',null)$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria','[]')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria',jsonb_build_object('x',repeat('x',4096)))$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria','{"nivel":3}')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria','{"drop_balance":400}')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria_nivel_1','{"nivel":2}')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('sopa_letras_nivel_2','{"nivel":2,"encontradas":[],"completado":false}')$q$);
do $$
declare malo jsonb;
begin
  foreach malo in array array[
    '{}','{"encontradas":null}','{"nivel":1,"encontradas":["LOJA","LOJA"],"completado":false}',
    '{"nivel":1,"encontradas":[8],"completado":false}',
    '{"nivel":1,"encontradas":["FALSA"],"completado":false}',
    '{"nivel":1,"encontradas":["LOJA"],"completado":true}',
    '{"nivel":1,"encontradas":["LOJA"],"completado":"false"}'
  ]::jsonb[] loop
    perform prueba.rechazar(format('select public.alojario_save_game_progress(''sopa_letras_nivel_1'',%L)',malo));
  end loop;
  perform prueba.verificar(not exists(table public.player_activities)
    and not exists(table public.player_game_progress),'rechazos sin escrituras');
end;
$$;
\echo OK autenticación, identificadores, puntajes y JSON
select public.alojario_save_game_progress('memoria_parejas','{"nivel":1}');
select public.alojario_save_game_progress('sopa_letras','{"encontradas":["AGUA"]}');
select public.alojario_save_game_progress('sopa_letras_nivel_1','{"nivel":1,"encontradas":["LOJA"],"completado":false}');
select public.alojario_save_game_progress('sopa_letras_nivel_1','{"nivel":1,"encontradas":["AGUA","RÍO"],"completado":false}');
select public.alojario_save_game_progress('sopa_letras_nivel_1','{"nivel":1,"encontradas":[],"completado":false}');
select prueba.verificar((select progress='{"nivel":1,"encontradas":["AGUA","LOJA","RÍO"],"completado":true}'::jsonb
  from public.player_game_progress where game_id='sopa_letras_nivel_1'),'unión y guardado tardío');
do $$
declare juego text; n int; clave text; pago int; resp jsonb; palabras jsonb;
begin
  foreach juego in array array['limpia_rio','trivia','trivia_clasica','sauces_norte',
      'sopa_letras','memoria','mito_verdad','clasifica','crucigrama'] loop
    perform prueba.rechazar(format('select public.alojario_complete_activity(%L,%L)',
      juego||'_nivel_2',case when juego='trivia' then 2 end));
    for n in 1..5 loop
      clave := juego||'_nivel_'||n;
      if juego='sopa_letras' and n>1 then
        palabras := case n
          when 2 then '["GOTI","TUGA","COLI","AGUA"]'::jsonb
          when 3 then '["ZAMORA","RÍO","FAUNA","FLORA","LIMPIO"]'::jsonb
          when 4 then '["MALACATOS","RECICLAR","RESIDUOS","CUIDAR","BOSQUE"]'::jsonb
          when 5 then '["BIODIVERSO","CONTAMINAR","NATURALEZA","CONSERVAR","ECOSISTEMA","VIDA"]'::jsonb end;
        perform public.alojario_save_game_progress(clave,
          jsonb_build_object('nivel',n,'encontradas',palabras,'completado',true));
      end if;
      pago := 5*n + case juego when 'sopa_letras' then 10 when 'sauces_norte' then 15 else 5 end;
      resp := public.alojario_complete_activity(clave,case when juego='trivia' then 2 end);
      perform prueba.verificar(resp @> jsonb_build_object('newly_completed',true,'awarded',true,'reward',pago),
                                'importe '||clave);
      resp := public.alojario_complete_activity(clave,case when juego='trivia' then 2 end);
      perform prueba.verificar(resp @> '{"newly_completed":false,"awarded":false,"reward":0}', 'repetición '||clave);
    end loop;
  end loop;
  perform prueba.verificar((select mission_completed and drop_balance=975 and league_points=975
     and stars=45 and best_score=-1 from public.player_profiles),'acumulados');
  perform prueba.verificar((public.alojario_complete_activity('limpiar_rio')->>'reward')::int=0,'alias');
  perform public.alojario_complete_activity('trivia_agua',5);
  perform public.alojario_complete_activity('trivia_agua',1);
  perform prueba.verificar((select best_score=5 and last_score=1 and drop_balance=1005 from public.player_profiles),
      'mejor resultado y premio único');
  perform public.alojario_complete_activity('reto_descubre');
  perform public.alojario_complete_activity('reto_recoge');
  perform public.alojario_complete_activity('reto_album');
  perform prueba.rechazar($q$select public.alojario_complete_activity('mision_zona_sur')$q$);
  perform public.alojario_complete_activity('reto_ayuda');
  perform public.alojario_complete_activity('mision_zona_sur');
  perform public.alojario_complete_activity('mision_zona_sur');
  perform public.alojario_complete_activity('viaje_pasado');
  perform public.alojario_complete_activity('historia_sauces_ii');
  perform prueba.verificar((select drop_balance=1135 and stars=50 from public.player_profiles),'misión de cuatro retos');
end;
$$;
\echo OK 45 niveles, repeticiones, sopa, trivia y La Tebaida
select prueba.verificar(public.alojario_purchase_accessory('nada')='invalido','accesorio desconocido');
select prueba.verificar(not public.alojario_equip_accessory('mochila'),'equipar sin comprar');
select prueba.verificar(public.alojario_purchase_accessory('sombrero')='comprado','comprar sombrero');
select prueba.verificar(public.alojario_purchase_accessory('mochila')='comprado','comprar mochila');
select prueba.verificar(public.alojario_purchase_accessory('mochila')='ya_comprado','no volver a debitar');
select public.alojario_update_mascot('Tuga');
select prueba.verificar((select equipped_accessory='sombrero' and equipped_back='mochila' and
    drop_balance=950 and league_points=1135 and mascot='Tuga' from public.player_profiles),'inventario y mascota');
select prueba.rechazar('update public.player_profiles set drop_balance=20','42501');
select prueba.rechazar('delete from public.player_inventory','42501');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
select prueba.verificar(not exists(table public.player_profiles) and not exists(table public.player_activities)
  and not exists(table public.player_game_progress) and not exists(table public.player_inventory),'aislamiento de B');
select public.alojario_register_player('Río','Coli');
select prueba.verificar(public.alojario_purchase_accessory('mochila')='saldo_insuficiente','saldo no compartido');
select prueba.rechazar($q$select public.alojario_complete_activity('memoria_nivel_2')$q$);
select prueba.rechazar($q$select public.alojario_save_game_progress('memoria_nivel_1','{"nivel":1}')$q$);
select public.alojario_save_game_progress('memoria_nivel_1',
  '{"version":1,"nivel":1,"orden":["RÍO","AGUA","PEZ","ALETAS","ÁRBOL","RAÍCES","BASURA","TACHO"],"parejas":[0],"intentos":1}');
select public.alojario_complete_activity('memoria_nivel_1');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select prueba.verificar((select count(*)=1 and bool_and(drop_balance=950) from public.player_profiles)
  and not exists(select 1 from public.player_activities where user_id<>auth.uid())
  and not exists(select 1 from public.player_game_progress where user_id<>auth.uid())
  and not exists(select 1 from public.player_inventory where user_id<>auth.uid()),'aislamiento de A');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000003';
select prueba.verificar((public.alojario_complete_activity('limpia_rio_nivel_1')->>'reward')::int=0,
  'un premio clásico no se duplica');
select prueba.rechazar($q$select public.alojario_complete_activity('sauces_norte_nivel_5')$q$);
reset role;
\echo OK aislamiento entre dos jugadores, inventario y perfiles clásicos
do $$
declare u uuid := '00000000-0000-0000-0000-000000000003';
begin
  perform prueba.verificar((select count(*)=2 and count(*) filter (where secuencia_completa)=1
    from alojario_private.sauces_pendientes),'detección de pagos dudosos');
  perform prueba.verificar(alojario_private.compensar_sauces(u,'sauces_norte_nivel_4')=0,'sin secuencia');
  perform prueba.verificar(alojario_private.compensar_sauces(u,'sauces_norte_nivel_2')=25,'abono válido');
  perform prueba.verificar(alojario_private.compensar_sauces(u,'sauces_norte_nivel_2')=0,'abono repetido');
  perform prueba.verificar((select drop_balance=110 and league_points=325 and stars=8
      from public.player_profiles where user_id=u),'ajuste único');
end;
$$;
-- Fallo forzado entre la inserción del logro o accesorio y la actualización del saldo.
create function prueba.fallar() returns trigger language plpgsql as $$
begin raise exception using errcode='P0002', message='Fallo controlado'; end;
$$;
create trigger probar_transaccion before update on public.player_profiles
  for each row execute function prueba.fallar();
set local role authenticated;
select prueba.rechazar($q$select public.alojario_complete_activity('historia_jipiro')$q$,'P0002');
select prueba.rechazar($q$select public.alojario_purchase_accessory('gorro')$q$,'P0002');
select prueba.verificar(not exists(select 1 from public.player_activities where activity_id='historia_jipiro')
  and not exists(select 1 from public.player_inventory where accessory_id='gorro'),'reversión atómica');
rollback;
\echo OK compensación controlada y reversión de pagos y compras
