-- ============================================================================
-- CAS POSITIF 1 : Assigner une table à une réservation CONFIRMÉE (Succès attendu)
-- ============================================================================

begin;
do $test$
begin
    raise notice 'TEST BR-12 : Assigner une table à une réservation CONFIRMÉE (cas valide)';

    -- 1. On s'assure d'avoir une réservation confirmée (ex: ID 1)
    update reservations set status = 'confirmed' where id = 1;

    -- 2. On lui associe une table (ex: Table 3)
    insert into reservation_tables (reservation, "table") values (1, 3);

    -- OBLIGATOIRE POUR LA BR-12 : On force la vérification des triggers différés ICI !
    set constraints all immediate;

end $test$;
rollback;


set search_path to public;

-- ============================================================================
-- CAS NÉGATIF 1 : Assigner une table à une réservation en statut 'pending'
-- Échec attendu : raise_exception
-- ============================================================================
begin;
do $test$
    begin
        raise notice 'TEST BR-12 : Assigner une table à une réservation EN ATTENTE (Invalide)';

        -- 💡 FIX BR-09 COMPLET : On la configure en 'confirmed' ET dans le futur
        -- pour que la BR-09 nous donne le droit de la repasser ensuite en 'pending'.
        update reservations set status = 'confirmed', datetime = '2030-01-01 20:00:00'::timestamp where id = 1;

        -- 1. Maintenant, la BR-09 accepte ce changement car c'est dans le futur !
        update reservations set status = 'pending' where id = 1;

        -- 2. On vérifie que la BR-12 bloque bien l'ajout de la table
        perform should_fail($$
        insert into reservation_tables (reservation, "table") values (1, 3);
    $$, 'raise_exception');

    end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 2 : Assigner une table à une réservation en statut 'cancelled'
-- Échec attendu : raise_exception
-- ============================================================================
begin;
do $test$
    begin
        raise notice 'TEST BR-12 : Assigner une table à une réservation ANNULÉE (Invalide)';

        -- 💡 FIX BR-09 COMPLET : Même logique pour pouvoir la passer en 'cancelled' sans encombre
        update reservations set status = 'confirmed', datetime = '2030-01-01 20:00:00'::timestamp where id = 1;

        -- 1. On la passe en 'cancelled' (transition confirmed -> cancelled autorisée par BR-09)
        update reservations set status = 'cancelled' where id = 1;

        -- 2. On vérifie que la BR-12 bloque l'ajout de la table
        perform should_fail($$
        insert into reservation_tables (reservation, "table") values (1, 3);
    $$, 'raise_exception');

    end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 3 : Modifier le statut d'une réservation liée vers 'pending'
-- Si une table est déjà associée (car confirmée), on ne doit pas pouvoir repasser
-- la réservation en 'pending' sans détacher la table d'abord.
-- ============================================================================
begin;
do $test$
    begin
        raise notice 'TEST BR-12 : Passer en PENDING une réservation qui a déjà une table (Invalide)';

        -- 1. On prépare le terrain : réservation confirmée avec une table
        update reservations set status = 'confirmed' where id = 1;
        insert into reservation_tables (reservation, "table") values (1, 3);

        -- 2. On tente de la repasser en 'pending' (le trigger sur reservations doit bloquer)
        perform should_fail($$
        update reservations set status = 'pending' where id = 1;
    $$, 'raise_exception');

    end $test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 4 : Modifier le statut d'une réservation liée vers 'cancelled'
-- Même logique : impossible d'annuler sans libérer/supprimer l'affectation de la table.
-- ============================================================================
begin;
do $test$
    begin
        raise notice 'TEST BR-12 : Passer en CANCELLED une réservation qui a déjà une table (Invalide)';

        -- 1. On prépare le terrain
        update reservations set status = 'confirmed' where id = 1;
        insert into reservation_tables (reservation, "table") values (1, 3);

        -- 2. On tente de l'annuler
        perform should_fail($$
        update reservations set status = 'cancelled' where id = 1;
    $$, 'raise_exception');

    end $test$;
rollback;