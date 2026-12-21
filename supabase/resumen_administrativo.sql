-- Para el editor SQL con acceso administrativo. Solo lectura, sin datos personales.
-- La edición activa sigue la misma regla de publicación que alojario_game_catalog.
with edicion as (
  select revision, content from alojario_private.education
  where published_at <= now() order by revision desc limit 1
), sectores as (
  select b->>'zonaId' as zona, count(*) as cantidad
  from edicion, lateral jsonb_array_elements(content->'barrios') b
  group by b->>'zonaId'
), compras as (
  select count(*) as articulos, count(*) filter (where price_paid is null) as sin_precio,
         coalesce(sum(price_paid),0) as gotitas_registradas
  from public.player_inventory
)
select jsonb_build_object(
  'revision_publicada', (select revision from edicion),
  'ediciones_programadas', (select count(*) from alojario_private.education where published_at > now()),
  'barrios_por_zona', coalesce((select jsonb_object_agg(zona,cantidad) from sectores),'{}'::jsonb),
  'fotos_publicadas', (select count(*) from alojario_private.fotos_publicadas),
  'reto_del_dia_publicado', exists(select 1 from alojario_private.river_daily
      where day = (now() at time zone 'America/Guayaquil')::date),
  'precios_en_gotitas', coalesce((select jsonb_object_agg(id,price) from alojario_private.accessories),'{}'::jsonb),
  'perfiles', (select count(*) from public.player_profiles),
  'actividades_registradas', (select count(*) from public.player_activities),
  'avances_guardados', (select count(*) from public.player_game_progress),
  'articulos_en_inventarios', compras.articulos,
  'articulos_sin_precio_historico', compras.sin_precio,
  'gotitas_pagadas_con_precio_conocido', compras.gotitas_registradas
) as resumen
from compras;
