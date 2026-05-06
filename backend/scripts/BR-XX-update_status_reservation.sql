create or replace function check_reservation_update()
returns trigger as $$
declare
    v_current_time timestamp;
begin
    select simulated_time into v_current_time
    from system_time limit 1;

    if v_current_time is null then
        v_current_time := current_timestamp;
    end if;

    if (old.status in ('cancelled', 'completed')) then
        raise exception 'Impossible de modifier une réservation terminée ou annulée.';
    end if;

    if old.status = 'confirmed' and new.status = 'pending' then
        if new.datetime <= v_current_time then
            raise exception 'Une réservation confirmée ne peut repasser en attente que si elle est dans le futur.';
        end if;
    elsif not (
        (old.status = 'pending' and new.status in ('confirmed', 'cancelled')) or
        (old.status = 'confirmed' and new.status in ('completed', 'cancelled')) or
        (old.status = new.status)) then
        raise exception 'br-09: transition de statut non autorisée.';
    end if;
    return new;
end;
$$ language plpgsql;

create trigger trigger_reservation_update
    before update on reservations
    for each row
execute function check_reservation_update();
