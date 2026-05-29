begin;
do $test$
begin
        raise notice 'TEST BR-12 : Assigner une table à une réservation CONFIRMÉE (cas valide)';

        -- 1. On s'assure d'avoir une réservation confirmée (ex: ID 1)
update reservations set status = 'confirmed' where id = 1;

-- 2. On lui associe une table (ex: Table 3)
insert into reservation_tables (reservation, "table") values (1, 3);

-- 🚨 OBLIGATOIRE POUR LA BR-12 : On force la vérification des triggers différés ICI !
set constraints all immediate;

end $test$;
rollback;