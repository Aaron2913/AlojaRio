-- Solo lectura. Ejecutar con acceso administrativo tras la migración 9.
-- Cero filas = sin conflictos para las nuevas restricciones de la migración 10.
-- Los recuentos no revelan apodos ni identificadores.
with conflictos(regla,filas) as (
  select 'perfil_apodo_valido',count(*) from public.player_profiles
  where display_name<>btrim(display_name, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000\FEFF')
    or display_name ~ E'[\\x01-\\x1f\\x7f]'
  union all
  select 'perfil_puntajes_coherentes',count(*) from public.player_profiles
    where last_score>best_score or (last_score=-1)<>(best_score=-1)
  union all
  select 'perfil_cabeza_sin_mochila',count(*) from public.player_profiles
    where equipped_accessory='mochila'
  union all
  select 'perfil_cabeza_propia',count(*) from public.player_profiles p
    where equipped_accessory is not null and not exists (
      select 1 from public.player_inventory i where i.user_id=p.user_id and i.accessory_id=p.equipped_accessory)
  union all
  select 'perfil_espalda_propia',count(*) from public.player_profiles p
    where equipped_back is not null and not exists (
      select 1 from public.player_inventory i where i.user_id=p.user_id and i.accessory_id=p.equipped_back)
  union all
  select 'inventario_articulo',count(*) from public.player_inventory i
    where not exists (select 1 from alojario_private.accessories a where a.id=i.accessory_id)
  union all
  select 'partida_objeto_acotado',count(*) from public.player_game_progress
    where jsonb_typeof(progress)<>'object' or octet_length(progress::text)>4096
)
select regla,filas from conflictos where filas>0 order by regla;
