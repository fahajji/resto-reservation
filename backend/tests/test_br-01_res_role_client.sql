set search_path to public;

-- ============================================================================
-- CAS POSITIF : L'utilisateur possède bien le rôle 'client'
-- Succès attendu, aucune exception ne doit être levée.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_restaurant_id int;
    begin
        raise notice 'TEST BR-01: Insertion valide (L''utilisateur est un client)';

        -- 1. On récupère un utilisateur qui a le rôle 'client'
        select id into v_client_id from users where role = 'client' limit 1;

        -- 2. On récupère un restaurant existant pour l'associer
        select id into v_restaurant_id from restaurants limit 1;

        -- 3. On insère une réservation valide
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_restaurant_id, v_client_id, '2026-07-01 19:30:00'::timestamp, 2, 'pending');

        -- 💡 RECOMMANDATION TECHNIQUE : Force la vérification immédiate des triggers différés
        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : L'utilisateur n'est pas un client (ex: il est 'manager')
-- Échec attendu avec l'exception levée par notre trigger.
-- ============================================================================
begin;
do
$test$
    declare
        v_manager_id int;
        v_restaurant_id int;
    begin
        raise notice 'TEST BR-01: Insertion invalide (L''utilisateur est manager)';

        -- 1. On récupère un utilisateur qui a le rôle 'manager'
        select id into v_manager_id from users where role = 'manager' limit 1;
        select id into v_restaurant_id from restaurants limit 1;

        -- 2. On vérifie que should_fail intercepte bien l'exception
        perform should_fail(format($$
            insert into reservations (restaurant, client, datetime, number_of_guests, status)
            values (%L, %L, '2026-07-01 19:30:00'::timestamp, 2, 'pending');
        $$, v_restaurant_id, v_manager_id));

    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 2 : L'utilisateur (client) n'existe pas du tout en base de données
-- Échec attendu (Vérification de la sécurité contre le comportement NULL / erreur 2F005)
-- ============================================================================
begin;
do
$test$
    declare
        v_restaurant_id int;
    begin
        raise notice 'TEST BR-01: Insertion invalide (ID de client inexistant)';

        select id into v_restaurant_id from restaurants limit 1;

        -- On passe un ID fictif (-9999) qui n'existe pas dans la table users
        perform should_fail(format($$
            insert into reservations (restaurant, client, datetime, number_of_guests, status)
            values (%L, -9999, '2026-07-01 19:30:00'::timestamp, 2, 'pending');
        $$, v_restaurant_id));

    end
$test$;
rollback;