create or replace function check_no_table_for_pending_or_cancelled()
returns trigger as $$
declare
    v_status varchar;
begin
    select status into v_status
    from reservations
    where id = new.reservation;

    if v_status in ('pending', 'cancelled') then
        raise exception 'une réservation avec le statut % ne peut pas être associée à une table.', v_status;
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_no_table_for_invalid_status
    before insert or update on reservation_tables
    for each row
execute function check_no_table_for_pending_or_cancelled();