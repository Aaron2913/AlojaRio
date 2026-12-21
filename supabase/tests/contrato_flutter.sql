-- Solo para el clúster local. Una única fila con las respuestas de las RPC.
begin;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
insert into storage.objects(bucket_id,name,metadata)
  values ('alojario-barrios','jipiro-'||repeat('a',64)||'.jpg','{"mimetype":"image/jpeg","size":83603}');
do $$ begin perform alojario_private.publicar_foto('jipiro','jipiro-'||repeat('a',64)||'.jpg'); end; $$;
insert into public.player_profiles(user_id,display_name,mascot,drop_balance,league_points)
  values(auth.uid(),'Luz','Goti',90,90);
insert into alojario_private.river_daily(day,challenge,temperature_c,observed_at,source)
  values((now() at time zone 'America/Guayaquil')::date,'Reto local',18.5,now(),'Estación de prueba');
set local role authenticated;
do $$
begin
  perform public.alojario_purchase_at_price('sombrero',65);
  perform public.alojario_complete_activity('trivia_nivel_1',4);
  perform public.alojario_save_exploration('historia_jipiro',0,1);
end;
$$;
select jsonb_build_object('catalogo',public.alojario_game_catalog(),
  'perfil',public.alojario_player_state(),'liga',public.alojario_league());
rollback;
