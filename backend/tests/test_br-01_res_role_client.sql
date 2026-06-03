set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : l'utilisateur possède bien le rôle 'client'
-- succès attendu, aucune exception ne doit être levée.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_restaurant_id int;
    begin
        raise notice 'test br-01: insertion valide (l''utilisateur est un client)';

        -- 1. on récupère un utilisateur qui a le rôle 'client'
        select id into v_client_id from users where role = 'client' limit 1;

        -- 2. on récupère un restaurant existant pour l'associer
        select id into v_restaurant_id from restaurants limit 1;

        -- 3. on insère une réservation valide
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_restaurant_id, v_client_id, '2026-07-01 19:30:00'::timestamp, 2, 'pending');

        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : l'utilisateur n'est pas un client (ex: il est 'manager')
-- échec attendu avec l'exception levée par notre trigger de réservation.
-- ============================================================================
begin;
do
$test$
    declare
        v_manager_id int;
        v_restaurant_id int;
    begin
        raise notice 'test br-01: insertion invalide (l''utilisateur est manager)';

        -- 1. on récupère un utilisateur qui a le rôle 'manager'
        select id into v_manager_id from users where role = 'manager' limit 1;
        select id into v_restaurant_id from restaurants limit 1;

        -- 2. on vérifie que should_fail intercepte bien l'exception
        perform should_fail(format($$
            insert into reservations (restaurant, client, datetime, number_of_guests, status)
            values (%L, %L, '2026-07-01 19:30:00'::timestamp, 2, 'pending');
        $$, v_restaurant_id, v_manager_id));

    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 2 : modification interdite du rôle d'un client actif
-- échec attendu avec l'exception levée par notre trigger sur la table users.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
    begin
        raise notice 'test br-01: modification invalide (changement de rôle d''un client actif)';

        -- 1. on récupère l'id d'un client qui a déjà une réservation dans le seed
        select client into v_client_id from reservations where client is not null limit 1;

        -- 2. on tente de changer son rôle en 'manager' -> le trigger after update sur users doit bloquer
        perform should_fail(format($$
            update users set role = 'manager' where id = %L;
        $$, v_client_id));

    end
$test$;
rollback;