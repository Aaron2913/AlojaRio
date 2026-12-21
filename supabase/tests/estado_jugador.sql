-- Ejecutado dentro de la transacción de contratos.sql.
savepoint prueba_estado;
set local role anon;
select prueba.rechazar('select public.alojario_player_state()','42501');
select prueba.rechazar($q$select public.alojario_save_exploration('viaje_pasado',0,1)$q$,'42501');
reset role;
set local role authenticated;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select prueba.verificar(public.alojario_player_state() is null,'cuenta sin perfil');
select public.alojario_register_player('Sol','Coli');
select prueba.verificar(public.alojario_player_state() @>
  '{"activities":[],"inventory":[],"exploration":{},"display_name":"Sol"}','perfil nuevo');
select prueba.rechazar($q$select public.alojario_save_exploration('reto_album',0,2)$q$);
select prueba.rechazar($q$select public.alojario_save_exploration('reto_album',4,1)$q$);
select prueba.rechazar($q$select public.alojario_save_exploration('historia_falsa',0,1)$q$);
select prueba.rechazar($q$select public.alojario_save_exploration('viaje_pasado',1,1)$q$);
select prueba.rechazar($q$select public.alojario_save_exploration('trivia_nivel_1',0,1)$q$);
select prueba.verificar(public.alojario_save_exploration('reto_album',2,1)='[2]','primer hallazgo');
select prueba.verificar(public.alojario_save_exploration('reto_album',0,1)='[0,2]','unión');
select prueba.verificar(public.alojario_save_exploration('reto_album',2,1)='[0,2]','repetición');
select prueba.verificar(public.alojario_save_exploration('historia_jipiro',0,1)='[0]','historia');
select prueba.verificar(public.alojario_save_exploration('viaje_pasado',0,1)='[0]','viaje');
select prueba.verificar(public.alojario_save_exploration('viaje_pasado',1,1)='[0,1]','avance secuencial');
select prueba.verificar(public.alojario_player_state() @>
  '{"exploration":{"reto_album":{"pasos":[0,2]},"historia_jipiro":{"pasos":[0]},"viaje_pasado":{"pasos":[0,1]}},"drop_balance":0}',
  'restauración sin premios prematuros');
select prueba.verificar(public.alojario_complete_activity('trivia_nivel_1',3)->>'reward'='10','primer pago');
select prueba.verificar(public.alojario_complete_activity('trivia_nivel_1',5)->>'reward'='0','mejora sin pago');
select prueba.verificar(public.alojario_complete_activity('trivia_nivel_1',2)->>'reward'='0','otra partida sin pago');
select prueba.verificar(public.alojario_complete_activity('reto_album')->>'reward'='30','premio de álbum');
select prueba.rechazar($q$select public.alojario_save_exploration('reto_album',1,1)$q$);
select prueba.verificar(public.alojario_complete_activity('reto_recoge')->>'reward'='30','premio de recogida');
select prueba.verificar(public.alojario_purchase_at_price('sombrero',65)='comprado','compra registrada');
reset role;
update alojario_private.accessories set price=70 where id='sombrero';
set local role authenticated;
select prueba.verificar(public.alojario_player_state() @>
  '{"activities":[{"activity_id":"trivia_nivel_1","best_score":5,"reward_amount":10}],
    "drop_balance":5,"league_points":70,"stars":3,
    "inventory":[{"accessory_id":"sombrero","price_paid":65}]}'
  and not (public.alojario_player_state()->'exploration' ? 'reto_album'),'lectura coherente y precio original');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
select public.alojario_register_player('Mar','Tuga');
select prueba.verificar(public.alojario_player_state() @>
  '{"activities":[],"inventory":[],"exploration":{},"display_name":"Mar","drop_balance":0}','aislamiento de la segunda sesión');
rollback to prueba_estado;
\echo OK estado por jugador, pasos de mapa, récords y precios históricos
