create or replace function check_reservation_in_service()
    returns trigger as $$
declare
v_service_exists boolean;
    v_day_of_week int;
begin
    v_day_of_week := extract(isodow from new.datetime)::int;

select exists (
    select 1
    from services
    where restaurant = new.restaurant
      and day_of_week = v_day_of_week
      and new.datetime::time >= start_time
        and new.datetime::time < end_time
) into v_service_exists;

if not v_service_exists then
        raise exception 'la réservation du % à % ne correspond à aucun service du restaurant.', new.datetime::date, new.datetime::time;
end if;

return new;
end;
$$ language plpgsql;

create trigger trigger_check_reservation_in_service
    before insert or update of datetime, restaurant
                     on reservations
                         for each row
                         execute function check_reservation_in_service();