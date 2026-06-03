set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Un même client réserve sur deux services différents le même jour.
-- Succès attendu (en se basant sur les vrais services existants du seed).
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_day_of_week int;
        v_time_service_a time;
        v_time_service_b time;
        v_target_date timestamp;
    begin
        raise notice 'test br-13 : un client réserve sur deux services différents (cas valide)';

        select id into v_client_id from users where role = 'client' limit 1;

        -- 1. On trouve un restaurant qui a au moins deux services le même jour de la semaine
        select s1.restaurant, s1.day_of_week, s1.start_time, s2.start_time
        into v_resto_id, v_day_of_week, v_time_service_a, v_time_service_b
        from services s1
                 join services s2 on s1.restaurant = s2.restaurant
            and s1.day_of_week = s2.day_of_week
            and s1.id != s2.id
        limit 1;

        -- 💡 Si aucun resto n'a 2 services le même jour, on en prend un seul et on nettoie pour en ajouter deux
        if v_resto_id is null then
            select id into v_resto_id from restaurants limit 1;
            v_day_of_week := 1; -- Lundi
            delete from services where restaurant = v_resto_id and day_of_week = v_day_of_week;

            insert into services (restaurant, day_of_week, start_time, end_time) values (v_resto_id, v_day_of_week, '12:00:00', '14:00:00');
            insert into services (restaurant, day_of_week, start_time, end_time) values (v_resto_id, v_day_of_week, '19:00:00', '22:00:00');

            v_time_service_a := '12:00:00'::time;
            v_time_service_b := '19:00:00'::time;
        end if;

        -- 2. On calcule une date future (ex: Septembre 2030) qui correspond exactement à ce jour de la semaine
        -- extraction du bon jour (ISO DOW : 1 = Lundi, 7 = Dimanche)
        v_target_date := date_trunc('week', '2030-09-01'::timestamp) + ((v_day_of_week - 1) * interval '1 day');

        -- 3. Première réservation sur le service A
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, (date(v_target_date) + v_time_service_a)::timestamp, 2, 'pending');

        -- 4. Deuxième réservation sur le service B (Même jour, mais service différent -> OK !)
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, (date(v_target_date) + v_time_service_b)::timestamp, 2, 'pending');

        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Un même client tente de créer deux réservations pour le même service le même jour.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
        v_client_id int;
        v_resto_id int;
        v_day_of_week int;
        v_time_service time;
        v_target_date timestamp;
    begin
        raise notice 'test br-13 : un client tente deux réservations sur le même service (cas invalide)';

        select id into v_client_id from users where role = 'client' limit 1;

        -- 1. On récupère n'importe quel service existant pour avoir une heure valide (BR-04 OK)
        select restaurant, day_of_week, start_time
        into v_resto_id, v_day_of_week, v_time_service
        from services
        limit 1;

        -- On génère le jour de la semaine correspondant en 2030
        v_target_date := date_trunc('week', '2030-09-01'::timestamp) + ((v_day_of_week - 1) * interval '1 day');

        -- 2. Première réservation légitime au début du service
        insert into reservations (restaurant, client, datetime, number_of_guests, status)
        values (v_resto_id, v_client_id, (date(v_target_date) + v_time_service)::timestamp, 2, 'pending');

        -- 3. Tentative de resquiller avec une deuxième réservation 30 minutes plus tard (Même service !)
        perform should_fail(format($$
            insert into reservations (restaurant, client, datetime, number_of_guests, status)
            values (%L, %L, (%L::date + %L::time + interval '30 minutes')::timestamp, 4, 'pending');
        $$, v_resto_id, v_client_id, date(v_target_date), v_time_service), 'raise_exception');

    end
$test$;
rollback;