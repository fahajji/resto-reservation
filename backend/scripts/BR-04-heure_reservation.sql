create or replace function fn_check_time_reservation()
returns trigger as $$
declare
    v_day_week int;
    v_res_time time;
    v_service_exist boolean;

begin

    if new.status = 'cancelled' then
        return new;
    end if;

    v_day_week := extract(isodow from new.datetime);
    v_res_time := new.datetime::time;

    select exists(
    select 1
    from services
    where restaurant = new.restaurant
    and day_of_week = v_day_week
    and v_res_time >= start_time
    and v_res_time <= end_time)
    into v_service_exist;

    if not v_service_exist then
        raise exception 'Il n existe pas de réservation pour ce service',
        v_res_time, v_service_exist, new.restaurant;
    end if;
return new;
end
$$ LANGUAGE plpgsql;

create trigger trg_br03_check_time_res
before insert or update on reservations
for each row execute function fn_check_time_reservation();