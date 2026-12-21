-- Fase 7. Preparar el bucket por la API o el panel de Storage antes de aplicar.
begin;
do $$
begin
  if not exists(select 1 from storage.buckets where id='alojario-barrios'
      and name=id and public is false and file_size_limit=1048576
      and allowed_mime_types=array['image/jpeg'])
    or exists(select 1 from pg_class where oid in ('storage.objects'::regclass,
      'storage.buckets'::regclass) and not relrowsecurity) then
    raise exception 'Revisar alojario-barrios privado, solo JPEG, 1 MiB y RLS de Storage';
  end if;
end;
$$;

-- Referencias independientes del progreso y de la revisión de las historias.
create table alojario_private.fotos_barrios (
  barrio text primary key check (barrio ~ '^[a-z0-9_]+$'),
  ruta text unique not null check (ruta ~ ('^'||barrio||'-[a-f0-9]{64}[.]jpg$')),
  objeto uuid unique not null
);

create view alojario_private.barrios_actuales as
  select b->>'id' as barrio from
    (select content from alojario_private.education
     where published_at<=now() order by revision desc limit 1) e,
    lateral jsonb_array_elements(e.content->'barrios') b;

create view alojario_private.jpeg_barrios as
  select id as objeto,name as ruta from storage.objects
  where bucket_id='alojario-barrios' and metadata->>'mimetype'='image/jpeg'
    and case when metadata->>'size' ~ '^[1-9][0-9]{0,6}$'
      then (metadata->>'size')::integer<=1048576 else false end;

create view alojario_private.fotos_publicadas as
  select barrio,ruta,objeto from alojario_private.fotos_barrios
    join alojario_private.barrios_actuales using(barrio)
    join alojario_private.jpeg_barrios using(objeto,ruta);

-- Solo para administración. Una ruta nueva sustituye la referencia anterior
-- después de comprobar la carga. NULL retira la foto sin borrar el objeto.
create function alojario_private.publicar_foto(p_barrio text,p_ruta text)
returns void language plpgsql security invoker set search_path='' as $$
declare archivo uuid;
begin
  if not exists(select 1 from alojario_private.barrios_actuales where barrio=p_barrio)
    then raise exception 'Barrio no publicado'; end if;
  if p_ruta is null then
    delete from alojario_private.fotos_barrios where barrio=p_barrio;
    return;
  end if;
  select objeto into archivo from alojario_private.jpeg_barrios where ruta=p_ruta;
  if archivo is null or p_ruta !~ ('^'||p_barrio||'-[a-f0-9]{64}[.]jpg$') then
    raise exception 'Revisar archivo, barrio, nombre, tipo y tamaño';
  end if;
  insert into alojario_private.fotos_barrios values(p_barrio,p_ruta,archivo)
    on conflict (barrio) do update set ruta=excluded.ruta,objeto=excluded.objeto;
end;
$$;

-- Diagnóstico para el operador. Revisar las cargas en curso antes de retirar
-- objetos por la API. Nunca borrar filas de storage.objects con SQL.
create view alojario_private.revisar_fotos as
  select 'sin publicar' as estado,o.name as ruta from storage.objects o
    where o.bucket_id='alojario-barrios' and not exists(
      select 1 from alojario_private.fotos_publicadas f where f.objeto=o.id)
  union all
  select 'referencia inactiva',r.ruta from alojario_private.fotos_barrios r
    where not exists(select 1 from alojario_private.fotos_publicadas f where f.objeto=r.objeto);

revoke all on alojario_private.fotos_barrios,alojario_private.barrios_actuales,
  alojario_private.jpeg_barrios,alojario_private.fotos_publicadas,
  alojario_private.revisar_fotos from public,anon,authenticated;
revoke all on function alojario_private.publicar_foto(text,text) from public,anon,authenticated;

-- El propietario puede leer los metadatos de Storage sin recursión de RLS.
create function alojario_private.foto_visible(p_objeto uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select alojario_private.sesion_vigente() and exists(
    select 1 from alojario_private.fotos_publicadas where objeto=p_objeto)
$$;
revoke all on function alojario_private.foto_visible(uuid) from public,anon,authenticated;
grant execute on function alojario_private.foto_visible(uuid) to authenticated;

-- Las restricciones se suman incluso a políticas permisivas de otros módulos.
create policy alojario_leer on storage.objects for select to authenticated
  using (bucket_id='alojario-barrios');
create policy alojario_publicadas on storage.objects as restrictive for select to authenticated
  using (case when bucket_id='alojario-barrios' then alojario_private.foto_visible(id) else true end);
create policy alojario_privadas on storage.objects as restrictive for select to anon
  using (bucket_id<>'alojario-barrios');
create policy alojario_insertar on storage.objects as restrictive for insert to anon,authenticated
  with check (bucket_id<>'alojario-barrios');
create policy alojario_actualizar on storage.objects as restrictive for update to anon,authenticated
  using (bucket_id<>'alojario-barrios') with check (bucket_id<>'alojario-barrios');
create policy alojario_eliminar on storage.objects as restrictive for delete to anon,authenticated
  using (bucket_id<>'alojario-barrios');
create policy alojario_bucket_actualizar on storage.buckets as restrictive for update to anon,authenticated
  using (id<>'alojario-barrios') with check (id<>'alojario-barrios');
create policy alojario_bucket_eliminar on storage.buckets as restrictive for delete to anon,authenticated
  using (id<>'alojario-barrios');
create policy alojario_bucket_crear on storage.buckets as restrictive for insert to anon,authenticated
  with check (id<>'alojario-barrios');

create or replace function public.alojario_game_catalog()
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare datos jsonb;
begin
  perform alojario_private.sesion_vigente();
  datos := alojario_private.alojario_game_catalog();
  if jsonb_typeof(datos#>'{content,barrios}')='array' then
    datos := jsonb_set(datos,'{content,barrios}',(
      select coalesce(jsonb_agg(b||jsonb_build_object('foto',f.ruta) order by pos),'[]'::jsonb)
      from jsonb_array_elements(datos#>'{content,barrios}') with ordinality a(b,pos)
      left join alojario_private.fotos_publicadas f on f.barrio=b->>'id'));
  end if;
  return datos;
end;
$$;
commit;
