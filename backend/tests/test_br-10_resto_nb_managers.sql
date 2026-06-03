set search_path to public;

-- ============================================================================
-- CAS POSITIF 1 : Créer un restaurant et lui assigner un manager dans la même transaction.
-- Succès attendu.
-- ============================================================================
begin;
do
$test$
    declare
v_manager_id int;
        v_new_resto_id int;
begin
        raise notice 'test br-10 : création d''un restaurant avec un manager (cas valide)';

        -- 1. On récupère un utilisateur ayant le rôle manager dans le seed
select id into v_manager_id from users where role = 'manager' limit 1;

-- 2. On insère un nouveau restaurant (Règle BR-10 sur le point d'être vérifiée)
insert into restaurants (name, address, city, phone, slot_duration)
values ('test resto br10', 'rue royale 1', 'bruxelles', '020000000', 30)
    returning id into v_new_resto_id;

-- 3. On lui associe directement son manager
insert into restaurant_managers (restaurant, manager)
values (v_new_resto_id, v_manager_id);

-- 💡 FAQ 02 & 07 : Forcer la vérification immédiate pour valider le succès du bloc
set constraints all immediate;
end
$test$;
rollback;


-- ============================================================================
-- CAS NÉGATIF 1 : Tenter de supprimer le seul et unique manager d'un restaurant.
-- Échec attendu intercepté par should_fail.
-- ============================================================================
begin;
do
$test$
    declare
v_resto_id int;
begin
        raise notice 'test br-10 : supprimer le dernier manager d''un restaurant (cas invalide)';

        -- 1. On isole un restaurant existant
select id into v_resto_id from restaurants limit 1;

-- 2. On tente de vider ses managers.
-- Comme le trigger de la BR-10 doit s'exécuter de manière différée (ou que la fonction should_fail
-- force le 'set constraints all immediate'), l'erreur doit être levée.
perform should_fail(format($$
            delete from restaurant_managers where restaurant = %L;
        $$, v_resto_id), 'raise_exception');

end
$test$;
rollback;