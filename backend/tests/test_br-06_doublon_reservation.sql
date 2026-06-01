set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : :Assigner la même table mais sur deux dates/services différents.
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_table_id int;
        v_res_a int;
        v_res_b int;
    begin
        raise notice 'test br-06 : assigner la même table sur des créneaux différents (cas valide)';

        select id into v_client_id from users where role = 'client' limit 1;
        select id into v_resto_id from restaurants limit 1;
        select id into v_table_id from tables where restaurant = v_resto_id limit 1;

        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, '2030-01-01 12:00:00'::timestamp, 2, 'pending') returning id into v_res_a;

        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, '2030-01-02 12:00:00'::timestamp, 2, 'pending') returning id into v_res_b;

        insert into reservation_tables (reservation, "table") values (v_res_a, v_table_id);
        insert into reservation_tables (reservation, "table") values (v_res_b, v_table_id);

        update reservations set status = 'confirmed' where id = v_res_a;
        update reservations set status = 'confirmed' where id = v_res_b;

        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Assigner la même table sur le même service le même jour.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_a int;
        v_client_b int;
        v_resto_id int;
        v_table_id int;
        v_res_a int;
        v_res_b int;
    begin
        raise notice 'test br-06 : assigner la même table sur le même service (cas invalide)';

        select id into v_client_a from users where role = 'client' order by id asc limit 1;
        select id into v_client_b from users where role = 'client' order by id desc limit 1;

        select id into v_resto_id from restaurants limit 1;
        select id into v_table_id from tables where restaurant = v_resto_id limit 1;

        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_a, '2030-05-01 19:30:00'::timestamp, 2, 'pending') returning id into v_res_a;

        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_b, '2030-05-01 19:30:00'::timestamp, 2, 'pending') returning id into v_res_b;

        insert into reservation_tables (reservation, "table") values (v_res_a, v_table_id);
        update reservations set status = 'confirmed' where id = v_res_a;

        perform should_fail(format($$
            insert into reservation_tables (reservation, "table") values (%L, %L);
        $$, v_res_b, v_table_id), 'raise_exception');

    end
$test$;
rollback;