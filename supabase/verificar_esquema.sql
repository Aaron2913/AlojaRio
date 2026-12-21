-- Diagnóstico de solo lectura después de la migración 13. Ejecutar como
-- administrador en una copia de pruebas. Un error identifica el primer desajuste.
do $auditoria$
declare
  r record;
  t regclass;
  f regprocedure;
  columnas text[];
  clave text[];
begin
  if exists(select 1 from pg_roles where rolname in ('anon','authenticated')
    and (rolsuper or rolcreaterole or rolbypassrls)) then
    raise exception 'Los roles cliente tienen privilegios administrativos';
  end if;
  if exists(select 1 from (values ('anon'),('authenticated')) as roles(nombre)
      cross join (values ('auth.users'),('auth.sessions')) as tablas(nombre)
      where has_any_column_privilege(roles.nombre,tablas.nombre,'SELECT,INSERT,UPDATE,REFERENCES')
         or has_table_privilege(roles.nombre,tablas.nombre,'DELETE,TRUNCATE,TRIGGER')) then
    raise exception 'Revisar permisos del cliente sobre las tablas de Auth';
  end if;
  for r in select * from (values
    ('public.player_profiles','user_id',
     'user_id:uuid display_name:text mascot:text last_score:int4 best_score:int4 mission_completed:bool drop_balance:int4 league_points:int4 stars:int4 equipped_accessory:text? created_at:timestamptz updated_at:timestamptz equipped_back:text?'),
    ('public.player_activities','user_id,activity_id',
     'user_id:uuid activity_id:text reward_amount:int4 completed_at:timestamptz best_score:int4?'),
    ('public.player_inventory','user_id,accessory_id',
     'user_id:uuid accessory_id:text purchased_at:timestamptz price_paid:int4?'),
    ('public.player_game_progress','user_id,game_id',
     'user_id:uuid game_id:text progress:jsonb updated_at:timestamptz'),
    ('alojario_private.education','revision','revision:int4 content:jsonb published_at:timestamptz'),
    ('alojario_private.fotos_barrios','barrio','barrio:text ruta:text objeto:uuid'),
    ('alojario_private.accessories','id','id:text name:text price:int4 position:int2'),
    ('alojario_private.river_daily','day','day:date challenge:text? temperature_c:numeric? observed_at:timestamptz? source:text?')
  ) as tablas(nombre,pk,campos) loop
    t := r.nombre::regclass;
    select array_agg(a.attname||':'||tipo.typname||case when a.attnotnull then '' else '?' end order by a.attnum)
      into columnas from pg_attribute a join pg_type tipo on a.atttypid=tipo.oid
      where a.attrelid=t and a.attnum>0 and not a.attisdropped;
    if not (columnas @> string_to_array(r.campos,' ')) then
      raise exception 'Revisar columnas, tipos y nulabilidad de %: %',t,columnas;
    end if;
    select array_agg(a.attname::text order by k.i) into clave
      from pg_constraint c cross join lateral unnest(c.conkey) with ordinality k(n,i)
      join pg_attribute a on a.attrelid=t and a.attnum=k.n where c.conrelid=t and c.contype='p';
    if clave is distinct from string_to_array(r.pk,',')
       or exists(select 1 from pg_constraint where conrelid=t and not convalidated)
       or exists(select 1 from pg_index where indrelid=t and not indisvalid)
       then raise exception 'Revisar clave, restricciones o índices de %',t; end if;
    if r.nombre like 'public.%' then
      if not (select relrowsecurity from pg_class where oid=t)
         or (select count(*) from pg_policy where polrelid=t)<>1
         or not exists(select 1 from pg_policy where polrelid=t and polcmd='r'
            and polroles=array['authenticated'::regrole::oid]
            and pg_get_expr(polqual,polrelid) like '%auth.uid()%user_id%'
            and pg_get_expr(polqual,polrelid) like '%sesion_vigente()%')
         or not has_table_privilege('authenticated',t,'SELECT')
         or has_any_column_privilege('authenticated',t,'INSERT,UPDATE,REFERENCES')
         or has_any_column_privilege('anon',t,'SELECT,INSERT,UPDATE,REFERENCES')
         or has_table_privilege('authenticated',t,'INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
         or has_table_privilege('anon',t,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
         then raise exception 'Revisar RLS y permisos de %',t; end if;
    end if;
  end loop;
  if (select count(*) from pg_constraint where contype='f' and connamespace='public'::regnamespace
       and conrelid in ('public.player_profiles'::regclass,'public.player_inventory'::regclass,
                       'public.player_activities'::regclass,'public.player_game_progress'::regclass)
       and confdeltype='c' and confrelid in ('auth.users'::regclass,'public.player_profiles'::regclass))<>4
     or (select count(*) from pg_constraint where contype='f' and connamespace='public'::regnamespace
       and conname in ('perfil_cabeza_propia','perfil_espalda_propia','inventario_articulo'))<>3
     or not exists(select 1 from pg_constraint where conrelid='alojario_private.accessories'::regclass
       and contype='u' and conkey=array[(select attnum from pg_attribute
         where attrelid='alojario_private.accessories'::regclass and attname='position')])
     or to_regclass('public.player_profiles_league_positive') is null
     or to_regclass('public.player_inventory_accessory') is null
     then raise exception 'Revisar relaciones, posición de artículos e índices'; end if;
  if (select count(*) from pg_trigger where not tgisinternal and tgenabled in ('O','A') and
       ((tgrelid='public.player_inventory'::regclass and tgfoid='alojario_private.record_purchase_price()'::regprocedure)
         or (tgrelid='public.player_game_progress'::regclass and tgfoid in
           ('alojario_private.validar_partida()'::regprocedure,'alojario_private.actualizar_fecha_partida()'::regprocedure))))<>3
     then raise exception 'Revisar disparadores de inventario y partidas'; end if;
  if has_schema_privilege('anon','alojario_private','usage')
     or has_schema_privilege('authenticated','alojario_private','usage')
     or exists(select 1 from pg_proc where pronamespace='alojario_private'::regnamespace
       and ((oid not in ('alojario_private.sesion_vigente()'::regprocedure,
          'alojario_private.foto_visible(uuid)'::regprocedure) and has_function_privilege('authenticated',oid,'EXECUTE'))
           or has_function_privilege('anon',oid,'EXECUTE')))
     or not has_function_privilege('authenticated','alojario_private.sesion_vigente()','EXECUTE')
     or to_regclass('alojario_private.catalog') is null
     or to_regclass('alojario_private.partidas_pendientes') is null
     or to_regclass('alojario_private.sauces_pendientes') is null
     then raise exception 'Revisar vistas o permisos internos'; end if;
  if not exists(select 1 from storage.buckets where id='alojario-barrios'
        and name=id and public is false and file_size_limit=1048576
        and allowed_mime_types=array['image/jpeg'])
     or exists(select 1 from pg_class where oid in ('storage.objects'::regclass,
        'storage.buckets'::regclass) and not relrowsecurity)
     or not has_function_privilege('authenticated','alojario_private.foto_visible(uuid)','EXECUTE')
     or not has_table_privilege('authenticated','storage.objects','SELECT')
     or not exists(select 1 from pg_policy where polrelid='storage.objects'::regclass
        and polname='alojario_leer' and polpermissive and polcmd='r'
        and polroles=array['authenticated'::regrole::oid])
     or (select count(*) from pg_policy where polrelid='storage.objects'::regclass
        and not polpermissive and polname in ('alojario_privadas','alojario_publicadas',
        'alojario_insertar','alojario_actualizar','alojario_eliminar'))<>5
     or (select count(*) from pg_policy where polrelid='storage.buckets'::regclass
        and not polpermissive and polname in ('alojario_bucket_crear',
        'alojario_bucket_actualizar','alojario_bucket_eliminar'))<>3
     then raise exception 'Revisar bucket, políticas y permisos de las fotos'; end if;
  for r in select * from (values
    ('register_player(text,text)','p_name,p_mascot','void'),
    ('rename_player(text,text)','p_previous,p_name','boolean'),
    ('unequip_accessory(text)','p_accessory_id','boolean'),
    ('pending_games()',null,'jsonb'),
    ('discard_progress(text,timestamptz)','p_game_id,p_updated_at','boolean'),
    ('save_checked_progress(text,jsonb)','p_game_id,p_progress','boolean'),
    ('update_mascot(text)','p_mascot','void'),
    ('equip_accessory(text)','p_accessory_id','boolean'),
    ('purchase_accessory(text)','p_accessory_id','text'),
    ('purchase_at_price(text,integer)','p_accessory_id,p_price','text'),
    ('complete_activity(text,integer)','p_activity_id,p_score','jsonb'),
    ('save_game_progress(text,jsonb)','p_game_id,p_progress','void'),
    ('save_exploration(text,integer,integer)','p_activity_id,p_step,p_revision','jsonb'),
    ('player_state()',null,'jsonb'),('league()',null,'jsonb'),('game_catalog()',null,'jsonb')
  ) as rpc(firma,parametros,resultado) loop
    f := ('public.alojario_'||r.firma)::regprocedure;
    if not exists(select 1 from pg_proc where oid=f and prorettype=r.resultado::regtype
        and proargnames is not distinct from string_to_array(r.parametros,',')
        and proconfig @> array['search_path=""'] and prosecdef=(r.firma<>'player_state()'))
       or not has_function_privilege('authenticated',f,'EXECUTE')
       or has_function_privilege('anon',f,'EXECUTE')
       then raise exception 'Revisar firma o permisos de %',f; end if;
  end loop;
  if exists (select 1 from pg_proc where pronamespace='public'::regnamespace and proname like 'alojario\_%'
      and has_function_privilege('anon',oid,'EXECUTE'))
     or (select count(*) from pg_proc where pronamespace='public'::regnamespace and proname like 'alojario\_%'
      and has_function_privilege('authenticated',oid,'EXECUTE'))<>16
     or has_function_privilege('authenticated','public.alojario_complete_activity_legacy(text,int)','EXECUTE')
     then raise exception 'Revisar funciones públicas autorizadas'; end if;
end;
$auditoria$;
select 'OK esquema, restricciones, índices, vistas, disparadores, políticas y firmas de RPC' as resultado;
