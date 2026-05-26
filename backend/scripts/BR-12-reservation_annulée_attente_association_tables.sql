create or replace function check_reservation_status_change()
    returns trigger as $$
begin
    if new.status::text in ('pending', 'cancelled') then
        if exists (
            select 1 from reservation_tables where reservation = new.id
        ) then
            if new.status::text = 'pending' then
                raise exception 'une réservation avec le statut en attente ne peut pas être associée à une table.';
            else
                raise exception 'une réservation avec le statut cancelled ne peut pas être associée à une table.';
            end if;
        end if;
    end if;
    return new;
end;
$$ language plpgsql;

create trigger trigger_reservation_status_update
    after update of status on reservations
    for each row
execute function check_reservation_status_change();