create or replace function check_table_association_rules()
    returns trigger
    set search_path from current as $$
declare
    v_status varchar;
    v_res_id int;
begin
    if tg_table_name = 'reservation_tables' then
        v_res_id := new.reservation;
    else
        v_res_id := new.id;
    end if;

    select status into v_status from reservations where id = v_res_id;

    if v_status = 'pending' then
        raise exception 'une réservation avec le statut en attente ne peut pas être associée à une table.';
    elsif v_status = 'cancelled' then
        raise exception 'une réservation avec le statut annulé ne peut pas être associée à une table.';
    end if;

    return null;
end;
$$ language plpgsql security definer;

drop trigger if exists trigger_table_association_rules on reservation_tables;

create constraint trigger trigger_tables_integrity
    after insert or update
    on reservation_tables
    deferrable initially deferred
    for each row
execute procedure check_table_association_rules();

create constraint trigger trigger_reservations_integrity
    after update of status
    on reservations
    deferrable initially deferred
    for each row
execute procedure check_table_association_rules()();