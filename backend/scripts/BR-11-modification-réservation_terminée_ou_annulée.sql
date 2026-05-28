create or replace function check_modification_reservation() -- 💡 Correction orthographe
    returns trigger as $$
begin
    if tg_op = 'UPDATE' then
        if old.status in ('cancelled', 'completed') then
            raise exception 'Impossible de modifier une réservation terminée ou annulée.';
        end if;
    end if;

    return new;
end;
$$ language plpgsql;

drop trigger if exists trigger_check_mdification_reservation on reservations;
drop trigger if exists trg_check_immutable_reservation on reservations;

create trigger trigger_check_modification_reservation
    before update on reservations
    for each row
execute function check_modification_reservation();