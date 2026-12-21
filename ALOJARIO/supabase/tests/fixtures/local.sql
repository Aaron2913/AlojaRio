-- Solo para el clúster vacío creado por probar-local.ps1.
\set ON_ERROR_STOP on
create role anon nologin;
create role authenticated nologin;
-- Metadatos ficticios. Solo el clúster temporal necesita estas tablas.
create schema storage;
create table storage.buckets(id text primary key,name text,public boolean,
  file_size_limit bigint,allowed_mime_types text[]);
create table storage.objects(id uuid primary key default gen_random_uuid(),
  bucket_id text references storage.buckets,name text,metadata jsonb,unique(bucket_id,name));
insert into storage.buckets values
  ('alojario-barrios','alojario-barrios',false,1048576,array['image/jpeg']),
  ('otro','otro',false,null,null);
alter table storage.objects enable row level security;
alter table storage.buckets enable row level security;
grant usage on schema storage to anon,authenticated;
grant select,insert,update,delete on storage.objects,storage.buckets to anon,authenticated;
create schema auth;
create table auth.users (id uuid primary key);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid
$$;
grant usage on schema auth to anon,authenticated;
insert into auth.users values
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-000000000003');

-- Solo en la instancia efímera. Los tres jugadores tienen sesiones distintas.
create table auth.sessions(id uuid primary key,user_id uuid not null references auth.users on delete cascade);
insert into auth.sessions select ('1'||substr(id::text,2))::uuid,id from auth.users;
create function auth.jwt() returns jsonb language sql stable as $$
  select jsonb_build_object('session_id',coalesce(nullif(current_setting('prueba.session_id',true),''),
    '1'||substr(auth.uid()::text,2)))
$$;
-- Simula permisos iniciales de funciones en Supabase.
alter default privileges in schema public grant execute on functions to anon, authenticated;
