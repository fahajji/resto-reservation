set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Créer une réservation dans le futur sur un créneau de service valide.
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_day_of_week int;
        v_service_time time;
        v_future_date timestamp;
    begin
        raise notice 'test br-14 : réservation dans le futur sur un service valide (cas valide)';

        select id into v_client_id from users where role = 'client' limit 1;

        -- 1. On récupère un service existant pour garantir que l'heure est acceptée par la BR-04
        select restaurant, day_of_week, start_time
        into v_resto_id, v_day_of_week, v_service_time
        from services
        limit 1;

        -- 2. On calcule une date en SEPTEMBRE 2030 qui correspond au bon jour de la semaine (ISO DOW)
        v_future_date := date_trunc('week', '2030-09-01'::timestamp) + ((v_day_of_week - 1) * interval '1 day');
        v_future_date := (date(v_future_date) + v_service_time)::timestamp;

        -- 3. L'insertion dans le futur doit réussir
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, v_future_date, 2, 'pending');

        -- Forcer l'exécution des triggers différés
        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Tenter de créer une réservation dans le passé.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_day_of_week int;
        v_service_time time;
        v_past_date timestamp;
    begin
        raise notice 'test br-14 : tentative de réservation dans le passé (cas invalide)';

        select id into v_client_id from users where role = 'client' limit 1;

        -- 1. On récupère le même service pour être tranquille avec la BR-04
        select restaurant, day_of_week, start_time
        into v_resto_id, v_day_of_week, v_service_time
        from services
        limit 1;

        -- 2. On calcule une date en SEPTEMBRE 2020 (bien dans le passé !) qui correspond au bon jour de la semaine
        v_past_date := date_trunc('week', '2020-09-01'::timestamp) + ((v_day_of_week - 1) * interval '1 day');
        v_past_date := (date(v_past_date) + v_service_time)::timestamp;

        -- 3. La tentative d'insertion dans le passé doit lever l'exception BR-14
        perform should_fail(format($$
            insert into reservations (restaurant, client, datetime, number_of_guests, status)
            values (%L, %L, %L::timestamp, 2, 'pending');
        $$, v_resto_id, v_client_id, v_past_date), 'raise_exception');
    end
$test$;
rollback;