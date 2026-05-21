create or replace function check_no_table_for_pending_or_cancelled()
    returns trigger as $$
declare
    v_status text;
begin
    select status::text into v_status
    from reservations
    where id = new.reservation;

    if v_status = 'pending' then
        raise exception 'une réservation avec le statut en attente ne peut pas être associée à une table.';
    end if;

    if v_status = 'cancelled' then
        raise exception 'une réservation avec le statut cancelled ne peut pas être associée à une table.';
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_no_table_for_invalid_status
    before insert or update on reservation_tables
    for each row
execute function check_no_table_for_pending_or_cancelled();