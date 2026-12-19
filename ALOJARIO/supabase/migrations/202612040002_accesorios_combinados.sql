-- ALOJARIO / avance visual: permite cabeza + mochila al mismo tiempo.
-- Ejecutar UNA VEZ sobre la base Supabase YA CREADA (SQL Editor).
-- No borra perfiles, actividades, inventario, recompensas ni políticas RLS.

alter table public.player_profiles
  add column if not exists equipped_back text;

-- Validación independiente: solo mochila en la espalda.
do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'player_profiles_equipped_back_check'
      and conrelid = 'public.player_profiles'::regclass
  ) then
    alter table public.player_profiles
      add constraint player_profiles_equipped_back_check
      check (equipped_back is null or equipped_back = 'mochila');
  end if;
end;
$$;

-- Si alguien tenía la mochila como accesorio único, conserva su elección.
update public.player_profiles
set equipped_back = 'mochila', equipped_accessory = null, updated_at = now()
where equipped_accessory = 'mochila';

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
  if p_accessory_id = 'mochila' then
    update public.player_profiles set
      drop_balance=drop_balance-v_price,
      equipped_back='mochila', updated_at=now()
    where user_id=v_uid;
  else
    update public.player_profiles set
      drop_balance=drop_balance-v_price,
      equipped_accessory=p_accessory_id, updated_at=now()
    where user_id=v_uid;
  end if;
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
  if p_accessory_id = 'mochila' then
    update public.player_profiles set equipped_back='mochila',
      updated_at=now() where user_id=v_uid;
  elsif p_accessory_id in ('sombrero','gorro','corona') then
    update public.player_profiles set equipped_accessory=p_accessory_id,
      updated_at=now() where user_id=v_uid;
  else
    return false;
  end if;
  return found;
end;
$$;

revoke all on function public.alojario_purchase_accessory(text) from public, anon;
revoke all on function public.alojario_equip_accessory(text) from public, anon;
grant execute on function public.alojario_purchase_accessory(text) to authenticated;
grant execute on function public.alojario_equip_accessory(text) to authenticated;
