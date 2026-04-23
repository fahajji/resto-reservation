create or replace function check_guests_capacity_tables()
returns trigger as $$
declare
    v_nb_guests int;
    v_total_capacity int;
    v_res_id int;
begin
    -- on détermine l'id de la réservation selon la table qui déclenche le trigger
    if tg_table_name = 'reservation_tables' then
       v_res_id := new.reservation;
    else
        v_res_id := new.id;
end if;

-- on récupère le nombre de convives prévu
select number_of_guests into v_nb_guests
from reservations
where id = v_res_id;

-- on calcule la capacité totale des tables associées
select coalesce(sum(t.capacity), 0) into v_total_capacity
from reservation_tables rt
         join tables t on rt."table" = t.id
where rt.reservation = v_res_id;

-- vérification de la règle br-02 pour les statuts confirmés ou terminés
if exists (select 1 from reservations where id = v_res_id and status in ('confirmed', 'completed')) then

       if v_total_capacity < v_nb_guests then
           raise exception 'br-02: la capacité totale des tables (%) est insuffisante pour % convives',
           v_total_capacity, v_nb_guests;
       end if;

       if v_total_capacity = 0 then
            raise exception 'br-02: une réservation confirmée doit avoir au moins une table associée';
       end if;

end if;

return new;
end;
$$ language plpgsql;

-- trigger pour surveiller l'ajout/suppression de tables
create trigger br02_capacity_link
    after insert or update or delete on reservation_tables
    for each row execute function check_guests_capacity_tables();

-- trigger pour surveiller les changements sur la réservation elle-même
create trigger br02_capacity_main
    after update of status, number_of_guests on reservations
    for each row execute function check_guests_capacity_tables();