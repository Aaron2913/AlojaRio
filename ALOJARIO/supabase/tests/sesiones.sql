-- Solo en el clúster temporal, con Auth simulado.
savepoint autenticacion;
set local role authenticated;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000003';
select prueba.verificar(public.alojario_player_state()->>'display_name'='Colina','sesión válida');
select prueba.rechazar('select * from auth.sessions','42501');
select prueba.rechazar('select * from auth.users','42501');
select prueba.rechazar('select * from alojario_private.partidas_pendientes','42501');
select prueba.rechazar('update public.player_profiles set league_points=1','42501');
select prueba.rechazar('insert into public.player_inventory(user_id,accessory_id) values(auth.uid(),''gorro'')','42501');
select prueba.verificar((select not rolsuper and not rolcreaterole and not rolbypassrls
  from pg_roles where rolname=current_user),'el rol del jugador no administra roles ni omite RLS');
select prueba.rechazar('select public.alojario_register_player(''Sol'',''Goti'',''admin'')','42883');
select prueba.verificar(not exists(select 1 from information_schema.columns where
  table_schema='public' and table_name='player_profiles' and column_name in ('role','is_admin','permissions')),
  'sin campos de privilegios en el perfil');
set local prueba.session_id='10000000-0000-0000-0000-000000000002';
select prueba.rechazar('select public.alojario_player_state()','PT401');
select prueba.rechazar('select public.alojario_league()','PT401');
select prueba.rechazar('select public.alojario_rename_player(''Colina'',''Sol'')','PT401');
set local prueba.session_id='ausente';
select prueba.rechazar('select public.alojario_game_catalog()','PT401');
reset role;
-- Revocación en Auth con el identificador anterior aún presente.
delete from auth.sessions where user_id=auth.uid();
set local prueba.session_id='10000000-0000-0000-0000-000000000003';
set local role authenticated;
do $$
declare sentencia text;
begin
  foreach sentencia in array array[
    'select * from public.player_profiles','select * from public.player_activities',
    'select * from public.player_inventory','select * from public.player_game_progress',
    'select public.alojario_player_state()','select public.alojario_game_catalog()',
    'select public.alojario_league()','select public.alojario_pending_games()',
    'select public.alojario_register_player(''Sol'',''Goti'')',
    'select public.alojario_update_mascot(''Goti'')',
    'select public.alojario_rename_player(''Colina'',''Sol'')',
    'select public.alojario_purchase_accessory(''gorro'')',
    'select public.alojario_purchase_at_price(''gorro'',80)',
    'select public.alojario_equip_accessory(''sombrero'')',
    'select public.alojario_unequip_accessory(''mochila'')',
    'select public.alojario_complete_activity(''reto_album'')',
    'select public.alojario_save_game_progress(''memoria'',''{}'')',
    'select public.alojario_save_checked_progress(''memoria'',''{}'')',
    'select public.alojario_save_exploration(''reto_album'',0,1)',
    'select public.alojario_discard_progress(''reto_album'',now())'
  ] loop
    perform prueba.rechazar(sentencia,'PT401');
  end loop;
end;
$$;
reset role;
select prueba.verificar(not exists(table prueba.perfiles except table public.player_profiles),
  'sin cambios después de revocar');
rollback to autenticacion;
\echo OK sesión válida, cuenta distinta, permisos y revocación en cuatro tablas y dieciséis RPC
