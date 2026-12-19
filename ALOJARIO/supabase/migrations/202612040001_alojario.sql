-- ALOJARIO: esquema privado para pruebas con Supabase Auth anónimo.
-- Ejecutar en SQL Editor de un proyecto propio ANTES de abrir Flutter.
-- No se guardan emails, teléfonos, contraseñas ni ubicación del niño.

create table if not exists public.player_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 24),
  mascot text not null check (mascot in ('Goti', 'Tuga', 'Coli')),
  last_score int not null default -1 check (last_score between -1 and 5),
  best_score int not null default -1 check (best_score between -1 and 5),
  mission_completed boolean not null default false,
  drop_balance int not null default 0 check (drop_balance >= 0),
  league_points int not null default 0 check (league_points >= 0),
  stars int not null default 0 check (stars >= 0),
  equipped_accessory text check (equipped_accessory in ('sombrero','gorro','corona','mochila')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.player_activities (
  user_id uuid not null references public.player_profiles(user_id) on delete cascade,
  activity_id text not null check (char_length(activity_id) between 1 and 64),
  reward_amount int not null default 0 check (reward_amount between 0 and 100),
  completed_at timestamptz not null default now(),
  primary key (user_id, activity_id)
);

create table if not exists public.player_inventory (
  user_id uuid not null references public.player_profiles(user_id) on delete cascade,
  accessory_id text not null check (accessory_id in ('sombrero', 'gorro', 'corona', 'mochila')),
  purchased_at timestamptz not null default now(),
  primary key(user_id, accessory_id)
);

-- Datos de progreso de un reto que requiera guardar un estado estructurado.
-- No es necesario enviar la sopa incompleta: el avance del juego está en memoria;
-- los retos completados sí quedan persistidos en player_activities.
create table if not exists public.player_game_progress (
  user_id uuid not null references public.player_profiles(user_id) on delete cascade,
  game_id text not null check (char_length(game_id) between 1 and 64),
  progress jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, game_id)
);

alter table public.player_profiles enable row level security;
alter table public.player_activities enable row level security;
alter table public.player_inventory enable row level security;
alter table public.player_game_progress enable row level security;

-- Se permite exclusivamente lectura de los propios datos, identificados por auth.uid().
-- La escritura se hace por funciones RPC con validaciones y transacciones SQL.
drop policy if exists player_profiles_read_own on public.player_profiles;
create policy player_profiles_read_own on public.player_profiles for select to authenticated
  using ((select auth.uid()) = user_id);
drop policy if exists player_activities_read_own on public.player_activities;
create policy player_activities_read_own on public.player_activities for select to authenticated
  using ((select auth.uid()) = user_id);
drop policy if exists player_inventory_read_own on public.player_inventory;
create policy player_inventory_read_own on public.player_inventory for select to authenticated
  using ((select auth.uid()) = user_id);
drop policy if exists player_game_progress_read_own on public.player_game_progress;
create policy player_game_progress_read_own on public.player_game_progress for select to authenticated
  using ((select auth.uid()) = user_id);

revoke all on public.player_profiles, public.player_activities,
  public.player_inventory, public.player_game_progress from anon, authenticated;
grant select on public.player_profiles, public.player_activities,
  public.player_inventory, public.player_game_progress to authenticated;

create or replace function public.alojario_register_player(p_name text, p_mascot text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_name is null or char_length(btrim(p_name)) not between 1 and 24 then
    raise exception 'Nombre o apodo inválido';
  end if;
  if p_mascot not in ('Goti', 'Tuga', 'Coli') then
    raise exception 'Compañero inválido';
  end if;
  insert into public.player_profiles(user_id, display_name, mascot)
    values (v_uid, btrim(p_name), p_mascot)
    on conflict (user_id) do update
      set display_name=excluded.display_name, mascot=excluded.mascot, updated_at=now();
end;
$$;

create or replace function public.alojario_complete_activity(p_activity_id text, p_score int default null)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_amount int := 0;
  v_rows int;
  v_balance int;
  v_is_new boolean := false;
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_activity_id is null or char_length(p_activity_id) not between 1 and 64
     or p_activity_id !~ '^[a-z0-9_]+$' then
    raise exception 'Identificador de actividad inválido';
  end if;
  if p_score is not null and (p_activity_id <> 'trivia_agua' or p_score < 0 or p_score > 5) then
    raise exception 'Puntuación inválida';
  end if;

  -- El importe es DECIDIDO EN EL SERVIDOR, no por el cliente Flutter.
  v_amount := case p_activity_id
    when 'limpiar_rio' then 30
    when 'trivia_agua' then 30
    when 'mito_verdad' then 40
    when 'memoria_parejas' then 25
    when 'sopa_letras' then 20
    when 'sopa_letras_nivel_1' then 15
    when 'sopa_letras_nivel_2' then 20
    when 'sopa_letras_nivel_3' then 25
    when 'sopa_letras_nivel_4' then 30
    when 'sopa_letras_nivel_5' then 35
    when 'crucigrama' then 30
    when 'clasifica_residuos' then 40
    when 'trivia_nivel_1' then 30
    when 'trivia_nivel_2' then 30
    when 'trivia_nivel_3' then 30
    when 'trivia_nivel_4' then 30
    when 'reto_descubre' then 30
    when 'reto_recoge' then 30
    when 'reto_album' then 30
    when 'mision_zona_sur' then 40
    else 0
  end;

  -- Bloquea este perfil durante la operación para evitar doble recompensa.
  perform 1 from public.player_profiles where user_id=v_uid for update;
  if not found then raise exception 'Crea un perfil primero'; end if;

  if p_score is not null then
    update public.player_profiles set last_score=p_score,
      best_score=greatest(best_score,p_score), updated_at=now()
      where user_id=v_uid;
  end if;
  if p_activity_id = 'limpiar_rio' then
    update public.player_profiles set mission_completed=true, updated_at=now()
      where user_id=v_uid;
  end if;

  insert into public.player_activities(user_id, activity_id, reward_amount)
    values(v_uid, p_activity_id, v_amount)
    on conflict (user_id, activity_id) do nothing;
  get diagnostics v_rows = row_count;
  v_is_new := v_rows = 1;

  if v_is_new and v_amount > 0 then
    update public.player_profiles set
      drop_balance=drop_balance+v_amount,
      league_points=league_points+v_amount,
      stars=stars+1,
      updated_at=now() where user_id=v_uid;
  end if;

  select drop_balance into v_balance from public.player_profiles where user_id=v_uid;
  return jsonb_build_object(
    'newly_completed',v_is_new,
    'awarded',v_is_new and v_amount > 0,
    'reward',case when v_is_new then v_amount else 0 end,
    'balance',v_balance
  );
end;
$$;

create or replace function public.alojario_purchase_accessory(p_accessory_id text)
returns text language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
  v_price int;
  v_balance int;
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  v_price := case p_accessory_id
    when 'sombrero' then 65 when 'gorro' then 80
    when 'corona' then 90 when 'mochila' then 120
    else null end;
  if v_price is null then return 'invalido'; end if;

  select drop_balance into v_balance from public.player_profiles
    where user_id=v_uid for update;
  if not found then return 'invalido'; end if;
  if exists (select 1 from public.player_inventory
    where user_id=v_uid and accessory_id=p_accessory_id) then
    return 'ya_comprado';
  end if;
  if v_balance < v_price then return 'saldo_insuficiente'; end if;

  insert into public.player_inventory(user_id, accessory_id)
    values(v_uid,p_accessory_id);
  update public.player_profiles set drop_balance=drop_balance-v_price,
    equipped_accessory=p_accessory_id,updated_at=now() where user_id=v_uid;
  return 'comprado';
end;
$$;

create or replace function public.alojario_equip_accessory(p_accessory_id text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if not exists (select 1 from public.player_inventory
    where user_id=v_uid and accessory_id=p_accessory_id) then
    return false;
  end if;
  update public.player_profiles set equipped_accessory=p_accessory_id,
    updated_at=now() where user_id=v_uid;
  return found;
end;
$$;

-- PostgreSQL concede EXECUTE a PUBLIC de forma predeterminada: se revoca.
revoke all on function public.alojario_register_player(text,text) from public, anon;
revoke all on function public.alojario_complete_activity(text,int) from public, anon;
revoke all on function public.alojario_purchase_accessory(text) from public, anon;
revoke all on function public.alojario_equip_accessory(text) from public, anon;
grant execute on function public.alojario_register_player(text,text) to authenticated;
grant execute on function public.alojario_complete_activity(text,int) to authenticated;
grant execute on function public.alojario_purchase_accessory(text) to authenticated;
grant execute on function public.alojario_equip_accessory(text) to authenticated;


-- Estado opcional de juegos: las palabras ya encontradas sobreviven al cierre.
create or replace function public.alojario_save_game_progress(p_game_id text, p_progress jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid := (select auth.uid());
begin
  if v_uid is null then raise exception 'Debes iniciar sesión'; end if;
  if p_game_id not in ('sopa_letras','sopa_letras_nivel_1','sopa_letras_nivel_2',
    'sopa_letras_nivel_3','sopa_letras_nivel_4','sopa_letras_nivel_5',
    'memoria_parejas','crucigrama','mito_verdad','trivia') then
    raise exception 'Juego no permitido';
  end if;
  if p_progress is null or jsonb_typeof(p_progress) <> 'object' or
    octet_length(p_progress::text) > 2048 then
    raise exception 'Estado del juego inválido';
  end if;
  if not exists (select 1 from public.player_profiles where user_id=v_uid) then
    raise exception 'Debes crear un perfil primero';
  end if;
  insert into public.player_game_progress(user_id,game_id,progress)
    values(v_uid,p_game_id,p_progress)
  on conflict(user_id,game_id) do update
    set progress=excluded.progress,updated_at=now();
end;
$$;
revoke all on function public.alojario_save_game_progress(text,jsonb) from public, anon;
grant execute on function public.alojario_save_game_progress(text,jsonb) to authenticated;
