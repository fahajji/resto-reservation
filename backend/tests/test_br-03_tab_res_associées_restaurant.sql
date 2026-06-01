set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Assigner des tables qui appartiennent AU MÊME restaurant
-- Succès attendu, aucune exception ne doit être levée.
-- ============================================================================
begin;
do
$test$
    declare
        v_res_id int := 1;
        v_resto_id int;
        v_table_id int;
    begin
        raise notice 'TEST BR-03 : Assigner une table du même restaurant (Valide)';

        -- 1. On récupère le restaurant de la réservation cible
        select restaurant into v_resto_id from reservations where id = v_res_id;

        -- 2. On récupère une table qui appartient à ce même restaurant
        select id into v_table_id from tables where restaurant = v_resto_id limit 1;

        -- 3. On nettoie les anciennes assignations pour repartir à blanc
        delete from reservation_tables where reservation = v_res_id;

        -- 4. L'insertion doit passer sans problème
        insert into reservation_tables (reservation, "table") values (v_res_id, v_table_id);

    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Assigner une table qui appartient à UN AUTRE restaurant
-- Échec attendu, le trigger de la BR-03 doit bloquer l'opération.
-- ============================================================================
begin;
do
$test$
    declare
        v_res_id int := 1;
        v_resto_id int;
        v_wrong_table_id int;
    begin
        raise notice 'TEST BR-03 : Assigner une table d''un autre restaurant (Invalide)';

        -- 1. On récupère le restaurant de la réservation cible
        select restaurant into v_resto_id from reservations where id = v_res_id;

        -- 2. On trouve une table qui appartient à n'importe quel AUTRE restaurant
        select id into v_wrong_table_id from tables where restaurant != v_resto_id limit 1;

        -- 3. On nettoie les anciennes assignations
        delete from reservation_tables where reservation = v_res_id;

        -- 4. On vérifie que should_fail intercepte bien la violation de la BR-03
        perform should_fail(format($$
            insert into reservation_tables (reservation, "table") values (%L, %L);
        $$, v_res_id, v_wrong_table_id));

    end
$test$;
rollback;