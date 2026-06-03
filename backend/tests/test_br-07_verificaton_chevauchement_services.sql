set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Ajouter deux services le même jour qui ne se chevauchent pas.
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
        v_resto_id int;
    begin
        raise notice 'test br-07 : ajouter des services sans chevauchement (cas valide)';

        -- 1. Récupération d'un restaurant existant
        select id into v_resto_id from restaurants limit 1;

        -- 2. Nettoyage des services existants pour ce resto le lundi (jour 1) afin de maîtriser le test
        delete from services where restaurant = v_resto_id and day_of_week = 1;

        -- 3. Insertion du service du midi (12:00 -> 14:30)
        insert into services (restaurant, day_of_week, start_time, end_time)
        values (v_resto_id, 1, '12:00:00'::time, '14:30:00'::time);

        -- 4. Insertion du service du soir (18:30 -> 22:30) - Aucun chevauchement
        insert into services (restaurant, day_of_week, start_time, end_time)
        values (v_resto_id, 1, '18:30:00'::time, '22:30:00'::time);

        -- Forcer la vérification immédiate des contraintes/triggers
        set constraints all immediate;
    end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Tenter d'insérer un service qui chevauche un service existant.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
        v_resto_id int;
    begin
        raise notice 'test br-07 : ajouter un service avec chevauchement (cas invalide)';

        select id into v_resto_id from restaurants limit 1;

        -- 1. Nettoyage et configuration d'un service de référence le lundi (12:00 -> 14:30)
        delete from services where restaurant = v_resto_id and day_of_week = 1;
        insert into services (restaurant, day_of_week, start_time, end_time)
        values (v_resto_id, 1, '12:00:00'::time, '14:30:00'::time);

        -- 2. Tentative d'insertion d'un service conflictuel (14:00 -> 16:00)
        -- Il chevauche la demi-heure de fin (14:00 à 14:30) du premier service.
        perform should_fail(format($$
            insert into services (restaurant, day_of_week, start_time, end_time)
            values (%L, 1, '14:00:00'::time, '16:00:00'::time);
        $$, v_resto_id), 'raise_exception');

    end
$test$;
rollback;