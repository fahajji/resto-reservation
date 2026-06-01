create or replace function check_table_belongs_to_restaurant()
returns trigger as $$
declare
    v_res_id int;
    v_tbl_restaurant_id int;

begin
    select restaurant into v_res_id
    from reservations
    where id = new.reservation;

    select restaurant into v_tbl_restaurant_id
    from tables
    where id = new."table";

    if v_res_id <> v_tbl_restaurant_id then
       raise exception 'BR-03 : La table % appartient au restaurant %, mais la réservation % concerne le restaurant %',
       new.table, v_tbl_restaurant_id, new.reservation,  v_res_id;
    end if;

return new;
end
$$ language plpgsql;

create trigger trg_br03_check_restaurant_match
before insert or update on reservation_tables
for each row execute function check_table_belongs_to_restaurant();