create or replace function check_reservation_status()
    returns trigger as $$
declare
    v_current_time timestamp;
begin
    select simulated_time into v_current_time
    from system_time limit 1;

    if v_current_time is null then
        v_current_time := current_timestamp;
    end if;

    if tg_op = 'INSERT' then
        if new.status != 'pending' then
            raise exception 'Une nouvelle réservation doit avoir le status en attente.';
        end if;
        return new;
    end if;

    if tg_op = 'UPDATE' then
        if old.status in ('cancelled', 'completed') then
            raise exception 'Impossible de modifier une réservation terminée ou annulée.';
        end if;

        if old.status = 'confirmed' and new.status = 'pending' then
            if old.datetime <= v_current_time then
                raise exception 'Une réservation confirmée ne peut repasser en attente que si elle est dans le futur.';
            end if;

        elsif not (
            (old.status = 'pending' and new.status in ('confirmed', 'cancelled')) or
            (old.status = 'confirmed' and new.status in ('completed', 'cancelled')) or
            (old.status = new.status) -- Statut inchangé (modification d'un autre champ ex: téléphone)
            ) then
            raise exception 'changement de statut non autorisée.';
        end if;
    end if;

    return new;
end;
$$ language plpgsql security definer;

create trigger trigger_status_on_insert
    before insert on reservations
    for each row
execute function check_reservation_status();

create trigger trigger_status_on_update
    before update on reservations
    for each row
execute function check_reservation_status();