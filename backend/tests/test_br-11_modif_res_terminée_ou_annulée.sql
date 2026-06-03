set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Transition d'état légitime depuis 'pending' vers 'cancelled'.
-- Succès attendu. (Déjà OK, on le garde intact)
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_res_id int;
    begin
        raise notice 'test br-11 : transition initiale vers l''état annulé (cas valide)';

        select id into v_client_id from users where role = 'client' limit 1;
        select id into v_resto_id from restaurants limit 1;

        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, '2030-01-01 19:30:00'::timestamp, 2, 'pending')
        returning id into v_res_id;

        update reservations set status = 'cancelled' where id = v_res_id;

        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Tenter de modifier une donnée alors que la réservation est déjà 'completed'.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_table_id int;
        v_res_id int;
    begin
        raise notice 'test br-11 : tentative de modification d''une réservation terminée (cas invalide)';

        select id into v_client_id from users where role = 'client' limit 1;
        select id into v_resto_id from restaurants limit 1;
        select id into v_table_id from tables where restaurant = v_resto_id limit 1;

        -- 1. Étape 'pending' (BR-09 OK)
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, '2030-01-01 19:30:00'::timestamp, 2, 'pending')
        returning id into v_res_id;

        -- 2. Étape Association de table (Pour éviter le blocage BR-02 de capacité)
        insert into reservation_tables (reservation, "table") values (v_res_id, v_table_id);

        -- 3. Étape 'confirmed' (Transition légitime pour BR-09)
        update reservations set status = 'confirmed' where id = v_res_id;

        -- 4. Étape 'completed' (Transition légitime depuis confirmed pour BR-09)
        update reservations set status = 'completed' where id = v_res_id;

        -- 5. La réservation est enfin archivée ! On tente l'update frauduleux pour tester la BR-11
        perform should_fail(format($$
            update reservations set number_of_guests = 4 where id = %L;
        $$, v_res_id), 'raise_exception');

    end
$test$;
rollback;