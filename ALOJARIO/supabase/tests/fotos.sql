-- Solo en la instancia efímera con metadatos de Storage simulados.
savepoint fotos;
reset role;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
insert into storage.objects(bucket_id,name,metadata)
  select 'alojario-barrios','jipiro-'||repeat(letra,64)||'.jpg',
    jsonb_build_object('size',tam,'mimetype',tipo)
  from (values ('a',1048576,'image/jpeg'),('b',1234,'image/jpeg'),
    ('c',1048577,'image/jpeg'),('d',1,'image/png'),('e',0,'image/jpeg')) datos(letra,tam,tipo);
insert into storage.objects(bucket_id,name) values('otro','archivo');
select prueba.verificar(not exists(select 1 from jsonb_array_elements(
  public.alojario_game_catalog()#>'{content,barrios}') b where b->>'foto' is not null),
  'sin publicar no aparecen rutas de la demo');
select prueba.rechazar($q$select alojario_private.publicar_foto('otro',null)$q$);
select prueba.rechazar($q$select alojario_private.publicar_foto('tebaida','jipiro-'||repeat('a',64)||'.jpg')$q$);
select prueba.rechazar($q$select alojario_private.publicar_foto('jipiro','jipiro-'||repeat($q$
  ||quote_literal(letra)||$q$,64)||'.jpg')$q$) from unnest(array['c','d','e','f']) letra;
select alojario_private.publicar_foto('jipiro','jipiro-'||repeat('a',64)||'.jpg');
set local role authenticated;
select prueba.verificar((select count(*)=1 and bool_and(name like 'jipiro-a%') from storage.objects),
  'solo foto publicada con sesión válida');
select prueba.verificar((select b->>'foto'='jipiro-'||repeat('a',64)||'.jpg'
  from jsonb_array_elements(public.alojario_game_catalog()#>'{content,barrios}') b
  where b->>'id'='jipiro'),'ruta registrada en el catálogo');
select prueba.rechazar($q$select alojario_private.publicar_foto('jipiro',null)$q$,'42501');
set local prueba.session_id='revocada';
select prueba.rechazar('select * from storage.objects','PT401');
reset prueba.session_id;
reset role;

-- Una política permisiva ajena al juego no debe abrir este bucket.
create policy otro_modulo on storage.objects for all to authenticated,anon using(true) with check(true);
create policy otros_buckets on storage.buckets for all to authenticated,anon using(true) with check(true);
set local role anon;
select prueba.verificar((select count(*)=1 and bool_and(bucket_id='otro') from storage.objects),
  'sin sesión solo rigen permisos de otros buckets');
select prueba.rechazar($q$insert into storage.objects(bucket_id,name) values('alojario-barrios','x')$q$,'42501');
set local role authenticated;
select prueba.verificar((select count(*)=1 from storage.objects where bucket_id='alojario-barrios'),
  'otras políticas no exponen archivos sin publicar');
select prueba.rechazar($q$insert into storage.objects(bucket_id,name) values('alojario-barrios','x')$q$,'42501');
select prueba.rechazar($q$update storage.objects set bucket_id='alojario-barrios' where bucket_id='otro'$q$,'42501');
update storage.objects set name='x' where bucket_id='alojario-barrios';
delete from storage.objects where bucket_id='alojario-barrios';
update storage.buckets set public=true where id='alojario-barrios';
reset role;
select prueba.verificar((select count(*)=5 and bool_and(name<>'x') from storage.objects where bucket_id='alojario-barrios')
  and (select public is false from storage.buckets where id='alojario-barrios'),'jugador sin escritura');
select alojario_private.publicar_foto('jipiro','jipiro-'||repeat('b',64)||'.jpg');
set local role authenticated;
select prueba.verificar((select count(*)=1 and bool_and(name like 'jipiro-b%') from storage.objects
  where bucket_id='alojario-barrios'),'la referencia reemplazada deja de ser visible');
reset role;
select prueba.verificar((select count(*)=4 from alojario_private.revisar_fotos
  where estado='sin publicar'),'cargas sin publicar y versiones anteriores');
-- Simular una eliminación externa y la aparición de otro objeto con el mismo nombre.
delete from storage.objects where name like 'jipiro-b%';
insert into storage.objects(bucket_id,name,metadata)
  values('alojario-barrios','jipiro-'||repeat('b',64)||'.jpg','{"size":1234,"mimetype":"image/jpeg"}');
select prueba.verificar(not exists(table alojario_private.fotos_publicadas)
  and exists(select 1 from alojario_private.revisar_fotos where estado='referencia inactiva'),
  'no publicar otro objeto automáticamente');
select alojario_private.publicar_foto('jipiro',null);
select prueba.verificar(not exists(table alojario_private.fotos_barrios),'retirar sin borrar el archivo');
rollback to fotos;
\echo OK fotos de barrios, publicación, cambio, restricciones, sesión y referencias inactivas
