-- Estado anterior a la séptima migración.
insert into public.player_profiles(user_id,display_name,mascot,drop_balance,league_points,stars,
                                   equipped_accessory,equipped_back,mission_completed,best_score,last_score)
values ('00000000-0000-0000-0000-000000000003','Colina','Coli',85,300,7,'sombrero','mochila',true,5,3);
insert into public.player_inventory(user_id,accessory_id)
select user_id,id from public.player_profiles cross join unnest(array['sombrero','mochila']) id;
insert into public.player_activities(user_id,activity_id,reward_amount)
select user_id,id,importe from public.player_profiles cross join (values
 ('limpiar_rio',30),('sauces_norte_nivel_1',20),('sauces_norte_nivel_2',0),
 ('sauces_norte_nivel_4',0),('historia_antigua',0),('trivia_agua',30)) r(id,importe);
insert into public.player_game_progress(user_id,game_id,progress)
select user_id,'sopa_letras_nivel_1','{"nivel":1,"encontradas":["AGUA"],"completado":false}'::jsonb
from public.player_profiles;
create schema prueba;
create table prueba.perfiles as table public.player_profiles;
create table prueba.actividades as table public.player_activities;
create table prueba.inventario as table public.player_inventory;
create table prueba.partidas as table public.player_game_progress;
