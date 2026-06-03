create or replace function check_mdification_reservation()
    returns trigger as $$
begin
    if (old.status in ('cancelled', 'completed')) then
        raise exception 'BR-11 : Impossible de modifier une réservation terminée ou annulée.';
    end if;

    return new;
end;
$$ language plpgsql;

drop trigger if exists trg_check_immutable_reservation on reservations;

create trigger trigger_check_mdification_reservation
    before update on reservations
    for each row
execute function check_mdification_reservation();