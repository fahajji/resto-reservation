create or replace function fn_check_reservation_slot_correspondence()
returns trigger as $$
declare
    v_minute_res int;
    v_slot_resto int;
begin
    select slot_duration into v_slot_resto
    from restaurants
    where id = new.restaurant;

    if v_slot_resto is null then
        raise exception 'Crénaux du restaurant (%) introuvable', new.restaurant;
    end if;

    v_minute_res := extract(minute from new.datetime)::int;

    if (v_minute_res % v_slot_resto != 0) then
        raise exception 'L''heure de réservation % ne correspond pas aux créneaux de % de ce restaurant.', new.datetime, v_slot_resto;
    end if;
    return new;
end;
$$ LANGUAGE plpgsql;

create trigger trigger_validate_reservation
    before insert or update of datetime
    on reservations
    for each row
execute function fn_check_reservation_slot_correspondence();

