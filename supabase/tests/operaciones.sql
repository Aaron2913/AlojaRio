savepoint fase5;
set local role anon;
select prueba.rechazar('select public.alojario_pending_games()','42501');
reset role;
set local role authenticated;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select public.alojario_register_player('Sol','Goti');
select prueba.verificar(public.alojario_rename_player('Sol',' Mar '),'renombrar');
select prueba.verificar(not public.alojario_rename_player('Sol','Otro'),'apodo obsoleto');
select prueba.rechazar($q$select public.alojario_rename_player('Mar','   ')$q$);
select prueba.verificar(public.alojario_player_state() @> '{"display_name":"Mar","mascot":"Goti"}','apodo confirmado');
select prueba.verificar(public.alojario_save_checked_progress('trivia_clasica',
  '{"version":1,"nivel":1,"respuestas":[1]}'),'crear partida');
select prueba.verificar(public.alojario_save_checked_progress('sopa_letras_nivel_1',
  '{"nivel":1,"encontradas":["AGUA"],"completado":false}'),'crear sopa');
select prueba.verificar(public.alojario_save_checked_progress('sopa_letras_nivel_1',
  '{"nivel":1,"encontradas":["LOJA","RÍO"],"completado":false}'),'confirmar unión');
select prueba.verificar(not(public.alojario_pending_games() ? 'sopa_letras_nivel_1'),'proteger sopa terminada');
do $$
declare
  marca timestamptz := (public.alojario_pending_games()->>'trivia_clasica')::timestamptz;
begin
  perform prueba.verificar(marca is not null,'lista propia');
  perform public.alojario_save_checked_progress('trivia_clasica','{"version":1,"nivel":1,"respuestas":[1,0]}');
  perform prueba.verificar(not public.alojario_discard_progress('trivia_clasica',marca),'partida modificada');
  marca := (public.alojario_pending_games()->>'trivia_clasica')::timestamptz;
  perform set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000002',true);
  perform public.alojario_register_player('Ana','Coli');
  perform prueba.verificar(public.alojario_pending_games()='{}','sin partidas de otra cuenta');
  perform prueba.verificar(not public.alojario_discard_progress('trivia_clasica',marca),'rechazar descarte ajeno');
  perform set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000001',true);
  perform prueba.verificar(public.alojario_discard_progress('trivia_clasica',marca),'descarte propio');
  perform prueba.verificar(not public.alojario_discard_progress('trivia_clasica',marca),'repetición sin efecto');
  perform public.alojario_save_exploration('reto_album',1,1);
  marca := (public.alojario_pending_games()->>'reto_album')::timestamptz;
  perform prueba.verificar(public.alojario_discard_progress('reto_album',marca),'descarte del mapa');
  perform prueba.verificar(public.alojario_player_state()->'exploration'='{}','mapa vacío');
  perform public.alojario_save_exploration('reto_album',1,1);
  marca := (public.alojario_pending_games()->>'reto_album')::timestamptz;
  perform public.alojario_complete_activity('reto_album');
  perform prueba.verificar(not public.alojario_discard_progress('reto_album',marca),'actividad acreditada');
  perform prueba.verificar(public.alojario_pending_games()='{}','ocultar partidas terminadas');
end;
$$;
select prueba.rechazar('delete from public.player_game_progress','42501');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000003';
select prueba.verificar(public.alojario_unequip_accessory('sombrero'),'quitar sombrero');
select prueba.verificar(not public.alojario_unequip_accessory('sombrero'),'no repetir cambio');
select prueba.verificar(public.alojario_player_state() @>
  '{"equipped_accessory":null,"equipped_back":"mochila","drop_balance":85,"league_points":300,"stars":7}',
  'preservar mochila y saldo');
select prueba.verificar(public.alojario_equip_accessory('sombrero'),'reequipar sin pagar');
select prueba.verificar(public.alojario_unequip_accessory('mochila'),'quitar mochila');
select prueba.verificar(public.alojario_player_state() @>
  '{"equipped_accessory":"sombrero","equipped_back":null,"drop_balance":85}',
  'preservar sombrero');
rollback to fase5;
\echo OK edición, equipo, guardado confirmado y descarte aislado de partidas
