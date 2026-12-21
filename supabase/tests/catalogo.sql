-- Solo en el clúster temporal de probar-local.ps1.
\set ON_ERROR_STOP on
begin;
insert into public.player_profiles(user_id,display_name,mascot,drop_balance)
  values ('00000000-0000-0000-0000-000000000001','Sol','Goti',90),
         ('00000000-0000-0000-0000-000000000002','Mar','Tuga',0);
update public.player_profiles set league_points=0;
set local role authenticated;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
do $$
declare c jsonb := public.alojario_game_catalog();
begin
  if public.alojario_league() is distinct from '{"points":0,"rank":null,"podium":[]}'::jsonb
    then raise exception 'Liga vacía'; end if;
  if c->'today' is distinct from 'null'::jsonb
    or jsonb_array_length(c->'accessories') is distinct from 4
    or (c#>>'{accessories,0,price}')::int is distinct from 65
    or jsonb_array_length(c#>'{content,barrios}') is distinct from 13
    or jsonb_array_length(c#>'{content,sopa}') is distinct from 5
    or (c#>>'{rewards,sopa_letras_nivel_1}')::int is distinct from 15
    then raise exception 'Catálogo incompleto'; end if;
  if exists(select 1 from jsonb_array_elements(c#>'{content,barrios}') b
      where not ((c->'rewards') ? ('historia_' || (b->>'id'))))
    then raise exception 'Barrio sin actividad'; end if;
end;
$$;
reset role;
insert into alojario_private.river_daily(day,challenge,observed_at,temperature_c,source)
  values((now() at time zone 'America/Guayaquil')::date,'Reto de prueba',now(),18.5,'Prueba local');
update alojario_private.accessories set price=73 where id='sombrero';
update public.player_profiles set league_points=case when user_id=auth.uid() then 20 else 40 end;
set local role authenticated;
do $$
begin
  if public.alojario_game_catalog()#>>'{today,weather,temperature}' is distinct from '18.5'
    or public.alojario_game_catalog()#>>'{today,challenge}' is distinct from 'Reto de prueba'
    then raise exception 'Publicación local del día'; end if;
  if public.alojario_league() is distinct from '{"points":20,"rank":2,"podium":[40,20]}'::jsonb
    then raise exception 'Clasificación o anonimato incorrectos'; end if;
  if public.alojario_purchase_at_price('sombrero',65) is distinct from 'precio_cambiado'
    or (select drop_balance from public.player_profiles)<>90 or exists(table public.player_inventory)
    then raise exception 'Cobro no confirmado'; end if;
  if (public.alojario_game_catalog()#>>'{accessories,0,price}')::int is distinct from 73
    then raise exception 'Precio obsoleto'; end if;
  if public.alojario_purchase_at_price('sombrero',73) is distinct from 'comprado'
    then raise exception 'Precio confirmado rechazado'; end if;
  if (select drop_balance from public.player_profiles)<>17 or
    public.alojario_purchase_accessory('sombrero') is distinct from 'ya_comprado'
    then raise exception 'Saldo o repetición incorrecta'; end if;
end;
$$;
reset role;
update alojario_private.education set published_at=now()+interval '1 day';
set local role authenticated;
do $$
begin
  if public.alojario_game_catalog()->'content' is distinct from 'null'::jsonb
    then raise exception 'Contenido aún no publicado'; end if;
end;
$$;
rollback;
\echo OK edición educativa, liga vacía, empates, privacidad y cambio de precio
