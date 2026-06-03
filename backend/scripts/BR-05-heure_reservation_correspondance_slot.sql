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
        raise exception 'restaurant introuvable';
    end if;

    v_minute_res := extract(minute from new.datetime)::int;

    if (v_minute_res % v_slot_resto != 0) then
        raise exception 'BR-05 : l''heure de réservation ne correspond pas aux créneaux de ce restaurant.';
    end if;

    return new;
end;
$$ LANGUAGE plpgsql;

create trigger trigger_validate_reservation
    before insert or update of datetime
    on reservations
    for each row
execute function fn_check_reservation_slot_correspondence();