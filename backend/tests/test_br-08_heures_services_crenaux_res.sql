set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Heures de début et de fin alignées sur les créneaux du restaurant.
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
        v_resto_id int;
        v_slot_duration int;
        v_start_time time;
        v_end_time time;
    begin
        raise notice 'test br-08 : alignement valide des heures du service sur le créneau (cas valide)';

        -- 1. On récupère un restaurant et la durée de son créneau
        select id, slot_duration into v_resto_id, v_slot_duration from restaurants limit 1;

        -- 2. Nettoyage des services existants pour ce resto le mardi (jour 2) pour isoler le test
        delete from services where restaurant = v_resto_id and day_of_week = 2;

        -- 3. On calcule des horaires de début et de fin parfaitement alignés (multiples de slot_duration)
        -- 12:00:00 (00 min est un multiple) et 12:00:00 + slot_duration minutes
        v_start_time := '12:00:00'::time;
        v_end_time := '12:00:00'::time + (v_slot_duration * interval '1 minute');

        -- 4. L'insertion doit passer sans problème
        insert into services (restaurant, day_of_week, start_time, end_time)
        values (v_resto_id, 2, v_start_time, v_end_time);

        -- FAQ 02 & 07 : Forcer la vérification immédiate des contraintes
        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Heures de début ou de fin non alignées sur les créneaux du restaurant.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
        v_resto_id int;
    begin
        raise notice 'test br-08 : heures de service non alignées sur le créneau (cas invalide)';

        select id into v_resto_id from restaurants limit 1;

        -- Nettoyage préventif pour le mardi
        delete from services where restaurant = v_resto_id and day_of_week = 2;

        -- Tentative d'insertion d'un service désaligné.
        -- 12:13:00 -> 13 minutes n'est un multiple d'aucun créneau standard (15, 30, 60, etc.)
        perform should_fail(format($$
            insert into services (restaurant, day_of_week, start_time, end_time)
            values (%L, 2, '12:13:00'::time, '15:00:00'::time);
        $$, v_resto_id), 'raise_exception');

    end
$test$;
rollback;