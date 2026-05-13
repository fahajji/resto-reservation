
create or replace function check_table_belongs_to_restaurant()
    returns trigger as $$
declare
v_restaurant_reservation int;
    v_restaurant_table int;
begin
select restaurant into v_restaurant_reservation
from reservations
where id = new.reservation;

select restaurant into v_restaurant_table
from tables
where id = new.table;

if v_restaurant_reservation != v_restaurant_table then
        raise exception 'la table % n''appartient pas au restaurant de la réservation %.', new."table", new.reservation;
end if;

return new;
end;
$$ language plpgsql;

create trigger trigger_check_table_belongs_to_restaurant
    before insert or update on reservation_tables
                         for each row
                         execute function check_table_belongs_to_restaurant();