set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : L'heure de réservation est une heure pile (00 minutes)
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
v_client_id int;
        v_resto_id int;
begin
        raise notice 'TEST BR-05 : Réservation à une heure pile (Valide)';

select id into v_client_id from users where role = 'client' limit 1;
select id into v_resto_id from restaurants limit 1;

-- 20:00:00 -> 00 minutes est toujours un multiple valide (0 * slot_duration)
insert into reservations (restaurant, client, datetime, number_of_guests, status)
values (v_resto_id, v_client_id, '2030-01-01 20:00:00'::timestamp, 2, 'pending');

end
$test$;
rollback;


-- ============================================================================
-- CAS POSITIF 2 : L'heure respecte un multiple exact du créneau du restaurant
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
v_client_id int;
        v_resto_id int;
        v_slot_duration int;
        v_valid_time timestamp;
begin
        raise notice 'TEST BR-05 : Réservation avec des minutes multiples du créneau (Valide)';

select id into v_client_id from users where role = 'client' limit 1;
-- On prend un restaurant et on regarde sa configuration de créneau
select id, slot_duration into v_resto_id, v_slot_duration from restaurants limit 1;

-- On génère une heure valide en utilisant directement la durée du créneau comme minutes
v_valid_time := date_trunc('hour', '2030-01-01 19:00:00'::timestamp) + (v_slot_duration * interval '1 minute');

insert into reservations (restaurant, client, datetime, number_of_guests, status)
values (v_resto_id, v_client_id, v_valid_time, 2, 'pending');

end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Les minutes ne correspondent pas du tout au créneau
-- Échec attendu, le trigger doit lever l'exception BR-05.
-- ============================================================================
begin;
do
$test$
    declare
v_client_id int;
        v_resto_id int;
begin
        raise notice 'TEST BR-05 : Réservation avec des minutes non alignées (Invalide)';

select id into v_client_id from users where role = 'client' limit 1;
select id into v_resto_id from restaurants limit 1;

-- 19:13:00 -> 13 minutes n'est un multiple d'aucun créneau autorisé (10, 15, 20, 30 ou 60)
perform should_fail(format($$
            insert into reservations (restaurant, client, datetime, number_of_guests, status)
            values (%L, %L, '2030-01-01 19:13:00'::timestamp, 2, 'pending');
        $$, v_resto_id, v_client_id));

end
$test$;
rollback;