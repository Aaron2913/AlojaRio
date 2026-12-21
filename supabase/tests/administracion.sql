-- Datos y roles ficticios del clúster efímero de contratos.sql.
savepoint administracion;
reset role;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';

-- Se conserva la edición anterior y se programa la publicación siguiente.
insert into alojario_private.education(revision,content,published_at)
  select revision+1, jsonb_set(content,'{barrios,0,nombre}',to_jsonb('Barrio de prueba'::text)),
         now()+interval '1 day'
  from alojario_private.education where revision=1;
set local role authenticated;
select prueba.verificar((public.alojario_game_catalog()->>'revision')::int=1,
    'edición futura no visible');
select prueba.rechazar('update alojario_private.accessories set price=1','42501');
select prueba.rechazar('delete from alojario_private.education where false','42501');
select prueba.rechazar('update alojario_private.river_daily set challenge=''otro''','42501');
set local role anon;
select prueba.rechazar('select * from alojario_private.education','42501');
select prueba.rechazar('update alojario_private.accessories set price=1','42501');

reset role;
update alojario_private.education set published_at=now() where revision=2;
update alojario_private.accessories set price=71 where id='sombrero';
set local role authenticated;
do $$
declare actual jsonb:=public.alojario_game_catalog();
begin
  perform prueba.verificar((actual->>'revision')::int=2 and
      actual#>>'{content,barrios,0,nombre}'='Barrio de prueba' and
      (actual#>>'{accessories,0,price}')::int=71,
      'misma sesión recibe barrio y precio nuevos al consultar');
end;
$$;
rollback to administracion;
\echo OK publicación diferida, catálogo actualizado y separación de permisos
