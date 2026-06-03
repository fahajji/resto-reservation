set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Nouvelle réservation avec le statut 'pending' d'office
-- Succès attendu.
-- ============================================================================
begin;
do $test$
declare
v_client_id int;
    v_restaurant_id int;
begin
    raise notice 'TEST BR-09 : Insertion d''une nouvelle réservation en PENDING (Valide)';

select id into v_client_id from users where role = 'client' limit 1;
select id into v_restaurant_id from restaurants limit 1;

-- Opération légale : le statut de départ est bien 'pending'
insert into reservations (restaurant, client, datetime, number_of_guests, status)
values (v_restaurant_id, v_client_id, '2026-07-01 19:30:00'::timestamp, 2, 'pending');

end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Nouvelle réservation créée directement avec un autre statut
-- Échec attendu.
-- ============================================================================
begin;
do $test$
declare
v_client_id int;
    v_restaurant_id int;
begin
    raise notice 'TEST BR-09 : Insertion directe en CONFIRMED (Invalide)';

select id into v_client_id from users where role = 'client' limit 1;
select id into v_restaurant_id from restaurants limit 1;

-- Doit échouer car une nouvelle réservation DOIT être 'pending'
perform should_fail(format($$
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (%L, %L, '2026-07-01 19:30:00'::timestamp, 2, 'confirmed');
    $$, v_restaurant_id, v_client_id), 'raise_exception');

end $test$;
rollback;


-- ============================================================================
-- CAS POSITIF 2 : Transition légale 'confirmed' -> 'pending' dans le futur
-- Succès attendu.
-- ============================================================================
begin;
do $test$
begin
    raise notice 'TEST BR-09 : Transition CONFIRMED -> PENDING dans le futur (Valide)';

    -- On force la date très loin dans le futur (2030) et le statut à 'confirmed'
update reservations set status = 'confirmed', datetime = '2030-01-01 20:00:00'::timestamp where id = 1;

-- Opération légale car la réservation est dans le futur par rapport au temps simulé
update reservations set status = 'pending' where id = 1;

end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 2 : Transition 'confirmed' -> 'pending' dans le passé
-- Échec attendu.
-- ============================================================================
begin;
do $test$
begin
    raise notice 'TEST BR-09 : Transition CONFIRMED -> PENDING dans le passé (Invalide)';

    -- On force la date dans le passé (2020) et le statut à 'confirmed'
update reservations set status = 'confirmed', datetime = '2020-01-01 20:00:00'::timestamp where id = 1;

-- Doit échouer car on ne peut pas modifier ou repasser en attente un événement passé
perform should_fail($$
        update reservations set status = 'pending' where id = 1;
    $$, 'raise_exception');

end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 3 : Transition interdite 'confirmed' -> 'pending' (Générique)
-- ou toute modification depuis un statut final 'completed'
-- ============================================================================
begin;
do $test$
begin
    raise notice 'TEST BR-09 : Modification ou transition depuis le statut COMPLETED (Invalide)';

    -- On simule une réservation terminée
update reservations set status = 'confirmed' where id = 1;
update reservations set status = 'completed' where id = 1;

-- Doit échouer car le cycle de vie est verrouillé une fois 'completed'
perform should_fail($$
        update reservations set status = 'confirmed' where id = 1;
    $$, 'raise_exception');

end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 4 : Transition interdite depuis le statut CANCELLED
-- Échec attendu.
-- ============================================================================
begin;
do $test$
begin
    raise notice 'TEST BR-09 : Modification ou transition depuis le statut CANCELLED (Invalide)';

    -- On simule une réservation annulée
update reservations set status = 'cancelled' where id = 1;

-- Doit échouer car le cycle de vie est verrouillé une fois 'cancelled'
perform should_fail($$
        update reservations set status = 'pending' where id = 1;
    $$, 'raise_exception');

end $test$;
rollback;