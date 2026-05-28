create or replace function check_table_association_rules()
    returns trigger as $$
declare
    v_status varchar;
begin
    select status into v_status from reservations where id = new.reservation;

    if v_status = 'pending' then
        raise exception 'une réservation avec le statut en attente ne peut pas être associée à une table.';
    elsif v_status = 'cancelled' then
        raise exception 'une réservation avec le statut annulé ne peut pas être associée à une table.';
    end if;

    return new;
end;
$$ language plpgsql;

drop trigger if exists trigger_reservation_status_update on reservations;
drop trigger if exists trigger_table_association_rules on reservation_tables;

create trigger trigger_table_association_rules
    before insert or update on reservation_tables
    for each row
execute function check_table_association_rules();