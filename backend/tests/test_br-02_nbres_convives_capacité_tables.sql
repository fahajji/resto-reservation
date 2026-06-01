set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Assigner des tables avec une capacité TOTALE SUFFISANTE
-- Succès attendu.
-- ============================================================================
begin;
do $test$
    declare
        v_res_id int := 1;
    begin
        raise notice 'TEST BR-02 : Capacité totale des tables suffisante (Valide)';

        -- 💡 On désactive TOUS les triggers des deux tables pour monter le scénario librement
        alter table reservations disable trigger all;
        alter table reservation_tables disable trigger all;

        -- 1. On configure proprement la réservation (dans le futur, 4 convives, confirmée)
        update reservations set status = 'confirmed', number_of_guests = 4, datetime = '2030-01-01 20:00:00'::timestamp where id = v_res_id;

        -- 2. On nettoie et on associe deux tables (capacité suffisante)
        delete from reservation_tables where reservation = v_res_id;
        insert into reservation_tables (reservation, "table") values (v_res_id, 1);
        insert into reservation_tables (reservation, "table") values (v_res_id, 2);

        -- 💡 On réactive TOUT avant l'opération finale
        alter table reservations enable trigger all;
        alter table reservation_tables enable trigger all;

        -- 3. On force un update neutre sur la colonne concernée pour réveiller le trigger immédiat du prof !
        update reservations set number_of_guests = 4 where id = v_res_id;

    end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Assigner des tables avec une capacité TOTALE INSUFFISANTE
-- Échec attendu.
-- ============================================================================
begin;
do $test$
    declare
        v_res_id int := 1;
    begin
        raise notice 'TEST BR-02 : Capacité totale des tables insuffisante (Invalide)';

        alter table reservations disable trigger all;
        alter table reservation_tables disable trigger all;

        -- 1. On configure une réservation exigeant 10 convives
        update reservations set status = 'confirmed', number_of_guests = 10, datetime = '2030-01-01 20:00:00'::timestamp where id = v_res_id;
        delete from reservation_tables where reservation = v_res_id;

        -- 2. On n'associe qu'une seule petite table (ID 1)
        insert into reservation_tables (reservation, "table") values (v_res_id, 1);

        alter table reservations enable trigger all;
        alter table reservation_tables enable trigger all;

        -- 3. On force l'update pour déclencher la BR-02 immédiatement
        perform should_fail(format($$
        update reservations set number_of_guests = 10 where id = %L;
    $$, v_res_id), 'raise_exception');

    end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 2 : Augmenter le nombre de convives au-delà de la capacité actuelle
-- Échec attendu.
-- ============================================================================
begin;
do $test$
    declare
        v_res_id int := 1;
    begin
        raise notice 'TEST BR-02 : Augmenter les convives au-delà de la capacité des tables (Invalide)';

        alter table reservations disable trigger all;
        alter table reservation_tables disable trigger all;

        -- 1. Configuration initiale légitime : 2 convives pour la table 1
        update reservations set status = 'confirmed', number_of_guests = 2, datetime = '2030-01-01 20:00:00'::timestamp where id = v_res_id;
        delete from reservation_tables where reservation = v_res_id;
        insert into reservation_tables (reservation, "table") values (v_res_id, 1);

        alter table reservations enable trigger all;
        alter table reservation_tables enable trigger all;

        -- 2. On tente de passer à 6 convives -> Le trigger immédiat doit bloquer
        perform should_fail(format($$
        update reservations set number_of_guests = 6 where id = %L;
    $$, v_res_id), 'raise_exception');

    end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 3 : Une réservation CONFIRMÉE ne peut pas avoir ZÉRO table
-- Échec attendu.
-- ============================================================================
begin;
do $test$
    declare
        v_res_id int := 1;
    begin
        raise notice 'TEST BR-02 : Réservation confirmée sans aucune table associée (Invalide)';

        alter table reservations disable trigger all;
        alter table reservation_tables disable trigger all;

        -- 1. On la passe en confirmed mais on vide TOUTES ses tables
        update reservations set status = 'confirmed', number_of_guests = 2, datetime = '2030-01-01 20:00:00'::timestamp where id = v_res_id;
        delete from reservation_tables where reservation = v_res_id;

        alter table reservations enable trigger all;
        alter table reservation_tables enable trigger all;

        -- 2. On force l'update pour déclencher la BR-02 (qui refuse le 0 table) [cite: 109]
        perform should_fail(format($$
        update reservations set number_of_guests = 2 where id = %L;
    $$, v_res_id), 'raise_exception');

    end $test$;
rollback;