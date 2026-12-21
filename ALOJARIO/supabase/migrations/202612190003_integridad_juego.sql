-- Fase 4. Ejecutar una vez después de 202612190002. Revisar antes los
-- recuentos de supabase/revisar_antes_de_10.sql en una copia de pruebas.
-- Si el historial no cumple una restricción, se revierte la migración entera.
begin;

-- trim de Dart incluye espacios Unicode. El apodo no puede contener controles.
create function alojario_private.apodo_limpio(nombre text) returns text
language sql immutable strict parallel safe set search_path = '' as $$
  select btrim(nombre, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000\FEFF')
$$;

alter table public.player_profiles
  add constraint perfil_apodo_valido check (
    display_name=alojario_private.apodo_limpio(display_name)
    and display_name !~ E'[\\x01-\\x1f\\x7f]'),
  add constraint perfil_puntajes_coherentes check (
    last_score <= best_score and (last_score=-1)=(best_score=-1)),
  add constraint perfil_cabeza_sin_mochila check (equipped_accessory <> 'mochila'),
  add constraint perfil_cabeza_propia foreign key (user_id,equipped_accessory)
    references public.player_inventory(user_id,accessory_id) deferrable initially immediate,
  add constraint perfil_espalda_propia foreign key (user_id,equipped_back)
    references public.player_inventory(user_id,accessory_id) deferrable initially immediate;

-- La clave primaria del perfil comienza por user_id y cubre ambas búsquedas.
-- El catálogo tiene cuatro artículos. El inventario se busca también por artículo.
alter table public.player_inventory add constraint inventario_articulo
  foreign key (accessory_id) references alojario_private.accessories(id);
create index player_inventory_accessory on public.player_inventory(accessory_id);
alter table public.player_game_progress add constraint partida_objeto_acotado
  check (jsonb_typeof(progress)='object' and octet_length(progress::text)<=4096);

create or replace function public.alojario_register_player(p_name text, p_mascot text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  u uuid := auth.uid();
  nombre text := alojario_private.apodo_limpio(p_name);
begin
  if u is null then raise exception 'Debes iniciar sesión'; end if;
  if nombre is null or char_length(nombre) not between 1 and 24
     or nombre ~ E'[\\x01-\\x1f\\x7f]' then raise exception 'Nombre o apodo inválido'; end if;
  if p_mascot is null or p_mascot not in ('Goti','Tuga','Coli') then
    raise exception 'Compañero inválido';
  end if;
  insert into public.player_profiles(user_id,display_name,mascot)
    values(u,nombre,p_mascot)
    on conflict (user_id) do update
      set display_name=excluded.display_name,mascot=excluded.mascot,updated_at=now();
end;
$$;

-- JSONB distingue 1.0 de 1 al convertir a texto. Dart exige int para los índices.
create function alojario_private.indice_valido(valor jsonb, limite integer)
returns boolean language sql immutable parallel safe set search_path = '' as $$
  select case when jsonb_typeof(valor)='number' and valor::text ~ '^[0-9]{1,10}$'
    then (valor::text)::bigint < limite else false end
$$;

-- Los identificadores y posiciones de una colección deben ser únicos.
create function alojario_private.subconjunto_unico(lista jsonb, opciones jsonb)
returns boolean language sql immutable parallel safe set search_path = '' as $$
  select case when jsonb_typeof(lista)='array' and jsonb_typeof(opciones)='array' then
    (select count(*)=count(distinct v::text) and not exists (
      select 1 from jsonb_array_elements(lista) x
      where not exists (select 1 from jsonb_array_elements(opciones) y where y::text=x::text)
    ) from jsonb_array_elements(lista) v)
    else false end
$$;

-- Solo se ejecuta sobre la fila que se guardaría, una vez resuelto el UPSERT.
-- Los pasos del mapa se validan en alojario_save_exploration y la sopa en la RPC
-- de partidas. El cliente histórico sin versión no puede degradar una partida v1.
create function alojario_private.validar_partida() returns trigger
language plpgsql security invoker set search_path = '' as $$
declare
  p jsonb := new.progress;
  contenido jsonb;
  opciones jsonb;
  preguntas jsonb;
  juego text;
  n int;
  meta int;
  valido boolean := false;
begin
  if new.game_id in ('reto_album','reto_recoge','reto_descubre','viaje_pasado')
     or new.game_id ~ '^historia_[a-z0-9_]+$' then return new; end if;
  if not (p ?| array['version','edicion']) then
    -- Los juegos de PartidaConAvance siempre leen "version". La sopa y
    -- las claves antiguas sin nivel tienen sus propios formatos.
    if new.game_id='trivia_clasica'
       or new.game_id ~ '^(limpia_rio|mito_verdad|memoria|crucigrama|clasifica|trivia|sauces_norte)_nivel_[1-5]$'
       or (tg_op='UPDATE' and old.progress ? 'version') then
      raise exception 'La partida necesita una versión';
    end if;
    return new;
  end if;
  if (p->'version')::text is distinct from '1'
     or (p->'nivel')::text is null or (p->'nivel')::text !~ '^[1-5]$'
     or (p ? 'edicion' and (p->'edicion')::text !~ '^[1-9][0-9]{0,9}$') then
    raise exception 'Versión o nivel inválido';
  end if;
  n := (p->>'nivel')::int;
  select content into contenido from alojario_private.education
    where revision=coalesce(p->>'edicion','1')::bigint and published_at<=now();
  if not found then raise exception 'Edición sin publicar'; end if;
  if tg_op='UPDATE' and old.progress ? 'version' then
    if (old.progress->'version')::text is distinct from '1'
       or (old.progress ? 'edicion' and (old.progress->'edicion')::text !~ '^[1-9][0-9]{0,9}$')
       or coalesce((old.progress->>'edicion')::bigint,1)>coalesce((p->>'edicion')::bigint,1)
      then raise exception 'Existe una partida de otra versión o edición'; end if;
  end if;
  select c.juego into juego from alojario_private.catalog c
    where c.id=new.game_id and c.guardar and (c.nivel=n or c.nivel is null);
  case juego
    when 'trivia','trivia_clasica' then
      preguntas := case when juego='trivia' then contenido->'trivia'->(n-1) else contenido->'clasica' end;
      valido := jsonb_typeof(p->'respuestas')='array'
        and (new.game_id<>'trivia_clasica' or n=1)
        and jsonb_array_length(p->'respuestas')<=jsonb_array_length(preguntas)
        and not exists (
          select 1 from jsonb_array_elements(p->'respuestas') with ordinality t(v,i)
          where not alojario_private.indice_valido(v,jsonb_array_length(preguntas->(i::int-1)->1))
        );
    when 'clasifica' then
      valido := alojario_private.indice_valido(p->'clasificados',(array[6,8,10,12,15])[n]+1);
    when 'mito_verdad' then
      valido := alojario_private.indice_valido(p->'pregunta',jsonb_array_length(contenido->'mito'->(n-1)));
    when 'crucigrama' then
      select jsonb_agg(v->0) into opciones from jsonb_array_elements(contenido->'crucigrama'->(n-1)) v;
      valido := alojario_private.subconjunto_unico(p->'palabras',opciones);
    when 'limpia_rio' then
      select jsonb_agg(id) into opciones from (
        select v->0 as id from jsonb_array_elements(contenido->'limpieza') with ordinality t(v,i)
        where v->2='true'::jsonb order by i limit (array[6,8,12,15,18])[n]
      ) tablero;
      valido := alojario_private.subconjunto_unico(p->'recogidos',opciones);
    when 'memoria' then
      meta := 2+2*n;
      select jsonb_agg(v->0) into opciones from jsonb_array_elements(contenido->'memoria')
        with ordinality t(v,i) where i<=meta*2;
      valido := alojario_private.subconjunto_unico(p->'orden',opciones)
        and jsonb_array_length(p->'orden')=meta*2
        and alojario_private.subconjunto_unico(p->'parejas',to_jsonb(array(select generate_series(0,meta-1))))
        and alojario_private.indice_valido(p->'intentos',2147483647)
        and (p->>'intentos')::int>=jsonb_array_length(p->'parejas');
    when 'sauces_norte' then
      meta := coalesce(jsonb_array_length(contenido->('estacion'||n)),0);
      valido := alojario_private.indice_valido(p->'indice',jsonb_array_length(contenido->'sauces'->(n-1)->'preguntas'))
        and jsonb_typeof(p->'explorando')='boolean'
        and alojario_private.subconjunto_unico(p->'hallazgos',to_jsonb(array(select generate_series(0,meta-1))))
        and (p->'explorando'='true'::jsonb or jsonb_array_length(p->'hallazgos')=meta);
    else valido := false;
  end case;
  if valido is not true then raise exception 'Partida incompatible con el juego o nivel'; end if;
  return new;
end;
$$;

create trigger validar_partida after insert or update of game_id,progress
  on public.player_game_progress for each row execute function alojario_private.validar_partida();
revoke all on function alojario_private.apodo_limpio(text),
  alojario_private.indice_valido(jsonb,int),alojario_private.subconjunto_unico(jsonb,jsonb),
  alojario_private.validar_partida() from public,anon,authenticated;
revoke all on function public.alojario_register_player(text,text) from public,anon;
grant execute on function public.alojario_register_player(text,text) to authenticated;
commit;
