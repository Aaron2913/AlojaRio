-- Se incluye dentro de contratos.sql. Los fallos esperados no alteran las filas.
savepoint fase4;
set local role authenticated;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select prueba.rechazar($q$select public.alojario_register_player(E'Luz\nSol','Goti')$q$);
select prueba.rechazar($q$select public.alojario_register_player(U&'\00a0\3000','Coli')$q$);
select prueba.rechazar($q$select public.alojario_register_player('Luz',null)$q$);
select public.alojario_register_player(U&'\00a0Luz\3000','Goti');
select prueba.verificar(public.alojario_player_state()->>'display_name'='Luz','espacios Unicode');
reset role;
select prueba.rechazar($q$update public.player_profiles set equipped_accessory='sombrero' where user_id=auth.uid()$q$,'23503');
select prueba.rechazar($q$update public.player_profiles set equipped_back='mochila' where user_id=auth.uid()$q$,'23503');
select prueba.rechazar($q$update public.player_profiles set equipped_accessory='mochila' where user_id=auth.uid()$q$,'23514');
select prueba.rechazar($q$update public.player_profiles set best_score=3,last_score=4 where user_id=auth.uid()$q$,'23514');
select prueba.rechazar($q$update public.player_profiles set best_score=0 where user_id=auth.uid()$q$,'23514');
select prueba.rechazar($q$insert into public.player_game_progress(user_id,game_id,progress) values(auth.uid(),'memoria','[]')$q$,'23514');
select prueba.rechazar($q$update public.player_inventory set price_paid=-1$q$,'23514');
select prueba.rechazar($q$update public.player_activities set reward_amount=101$q$,'23514');
-- Se mantiene el día de Loja aunque la sesión esté al otro lado del mundo.
set local timezone='Pacific/Auckland';
insert into alojario_private.river_daily(day,temperature_c,observed_at,source)
  values ('2026-01-01',18.5,'2026-01-02 04:59+00','local');
select prueba.rechazar($q$update alojario_private.river_daily set observed_at='2026-01-02 05:00+00'$q$,'23514');
insert into alojario_private.education select 2,content,now()+interval '1 day'
  from alojario_private.education where revision=1;
set local role authenticated;
do $$
declare
  partida record;
  v1 jsonb := '{"version":1,"nivel":1,"edicion":1}';
  invalido jsonb;
begin
  for partida in select * from (values
    ('trivia_clasica','{"respuestas":[1,0]}','{"respuestas":[-1]}'),
    ('trivia_nivel_1','{"respuestas":[0,2]}','{"respuestas":[0,3]}'),
    ('crucigrama_nivel_1','{"palabras":["RIO"]}','{"palabras":["FALSA"]}'),
    ('limpia_rio_nivel_1','{"recogidos":["botella"]}','{"recogidos":["flor"]}'),
    ('clasifica_nivel_1','{"clasificados":6}','{"clasificados":7}'),
    ('mito_verdad_nivel_1','{"pregunta":1}','{"pregunta":1.5}'),
    ('sauces_norte_nivel_1','{"explorando":true,"indice":0,"hallazgos":[0]}',
      '{"explorando":false,"indice":0,"hallazgos":[0]}'),
    ('memoria_nivel_1','{"orden":["RÍO","AGUA","PEZ","ALETAS","ÁRBOL","RAÍCES","BASURA","TACHO"],"parejas":[0],"intentos":1}',
      '{"orden":["RÍO","RÍO","PEZ","ALETAS","ÁRBOL","RAÍCES","BASURA","TACHO"],"parejas":[],"intentos":1}')
  ) as ejemplos(id,buena,mala) loop
    perform public.alojario_save_game_progress(partida.id,v1 || partida.buena::jsonb);
    foreach invalido in array array[
      v1 || partida.mala::jsonb,
      v1 || partida.buena::jsonb || '{"edicion":2}'::jsonb,
      v1 || partida.buena::jsonb || '{"version":"1"}'::jsonb,
      '{"nivel":1}'::jsonb
    ] loop
      perform prueba.rechazar(format('select public.alojario_save_game_progress(%L,%L)',partida.id,invalido));
    end loop;
    perform prueba.verificar((select progress=(v1 || partida.buena::jsonb)
       from public.player_game_progress where game_id=partida.id),'preservar '||partida.id);
  end loop;
end;
$$;
reset role;
-- Una baja de Auth en esta instancia efímera debe seguir propagándose con las FK de equipo.
delete from auth.users where id='00000000-0000-0000-0000-000000000003';
select prueba.verificar(not exists(select 1 from public.player_inventory)
  and not exists(select 1 from public.player_activities)
  and not exists(select 1 from public.player_game_progress where user_id<>auth.uid())
  and (select count(*)=1 from public.player_profiles),'cascada histórica aislada');
rollback to fase4;
\echo OK relaciones, estados, fechas de Loja y validación de partidas versionadas
